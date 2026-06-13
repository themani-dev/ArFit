import FirebaseAuth
import FirebaseCore
import GoogleSignIn
import SwiftUI

@MainActor
final class AuthManager: ObservableObject {
    @Published private(set) var user: FirebaseAuth.User?
    @Published var isLoading        = false
    @Published var needsOnboarding  = false
    @Published var needsDisplayName = false   // true after OAuth sign-in before preferred name is set
    @Published var errorMessage:    String?
    @Published var profile:         UserProfileData?

    var isSignedIn:  Bool   { user != nil }
    var displayName: String { user?.displayName ?? user?.email ?? "User" }

    private var stateHandle: AuthStateDidChangeListenerHandle?

    init() {
        stateHandle = Auth.auth().addStateDidChangeListener { [weak self] _, firebaseUser in
            guard let self = self else { return }
            DispatchQueue.main.async {
                let wasSignedOut = self.user == nil
                self.user = firebaseUser
                // Cold app start: Firebase restored a persisted session — fetch profile to determine routing
                if firebaseUser != nil && wasSignedOut && self.profile == nil {
                    Task { await self.fetchProfile() }
                }
            }
        }
    }

    deinit {
        if let h = stateHandle { Auth.auth().removeStateDidChangeListener(h) }
    }

    // MARK: - OTP

    func sendOTP(to email: String, purpose: String = "signup") async -> Bool {
        isLoading = true
        errorMessage = nil
        do {
            struct Body: Encodable { let email: String; let purpose: String }
            struct Response: Decodable { let sent: Bool }
            let _: Response = try await APIClient.shared.post(
                "/auth/otp/send",
                body: Body(email: email, purpose: purpose)
            )
            isLoading = false
            return true
        } catch {
            errorMessage = friendlyAPIError(error)
            isLoading = false
            return false
        }
    }

    func verifyOTP(email: String, code: String, purpose: String = "signup") async -> OTPResult {
        isLoading = true
        do {
            struct Body: Encodable { let email: String; let code: String; let purpose: String }
            struct Response: Decodable { let valid: Bool }
            let resp: Response = try await APIClient.shared.post(
                "/auth/otp/verify",
                body: Body(email: email, code: code, purpose: purpose)
            )
            isLoading = false
            return resp.valid ? .valid : .invalid
        } catch {
            isLoading = false
            return .invalid
        }
    }

    enum OTPResult { case valid, invalid }

    // MARK: - Signup

    func createAccount(name: String, email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let req = result.user.createProfileChangeRequest()
            req.displayName = name
            try await req.commitChanges()
            needsOnboarding = true   // Firestore doc not created yet — show onboarding
        } catch {
            errorMessage = friendlyMessage(error)
        }
        isLoading = false
    }

    // MARK: - Sign In

    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            try await Auth.auth().signIn(withEmail: email, password: password)
            await fetchProfile()
        } catch {
            errorMessage = friendlyMessage(error)
        }
        isLoading = false
    }

    func fetchProfile() async {
        do {
            profile = try await APIClient.shared.authGet("/users/me")
            needsOnboarding = profile?.onboarding_complete == false
        } catch APIError.http(404, _) {
            profile = nil
            needsOnboarding = true
        } catch { }
    }

    // MARK: - Password Reset (called after OTP verified — backend updates Firebase password)

    func updatePassword(email: String, code: String, newPassword: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        do {
            struct Body: Encodable { let email: String; let code: String; let new_password: String }
            struct Response: Decodable { let success: Bool }
            let _: Response = try await APIClient.shared.post(
                "/auth/reset-password",
                body: Body(email: email, code: code, new_password: newPassword)
            )
            isLoading = false
            return true
        } catch {
            errorMessage = friendlyAPIError(error)
            isLoading = false
            return false
        }
    }

    // MARK: - Google Sign-In

    func signInWithGoogle() async {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else { return }
        isLoading = true
        errorMessage = nil
        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
            guard let idToken = result.user.idToken?.tokenString else {
                errorMessage = "Google sign-in failed. Try again."
                isLoading = false
                return
            }
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString
            )
            try await Auth.auth().signIn(with: credential)
            await fetchProfile()
            // New OAuth user: ask for a preferred name before onboarding
            if needsOnboarding { needsDisplayName = true }
        } catch {
            errorMessage = friendlyMessage(error)
        }
        isLoading = false
    }

    // MARK: - Preferred name (OAuth users only)

    func setPreferredName(_ name: String) async {
        isLoading = true
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty, let fbUser = Auth.auth().currentUser {
            let req = fbUser.createProfileChangeRequest()
            req.displayName = trimmed
            try? await req.commitChanges()
        }
        needsDisplayName = false   // ContentView routes to OnboardingView next
        isLoading = false
    }

    // MARK: - Sign Out

    func signOut() {
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
            user = nil
            profile = nil
            needsOnboarding  = false
            needsDisplayName = false
        } catch {
            errorMessage = friendlyMessage(error)
        }
    }

    func completeOnboarding(with profileData: UserProfileData? = nil) {
        if let p = profileData { profile = p }
        needsOnboarding = false
    }

    // MARK: - Profile Update

    struct ProfileUpdateBody: Encodable {
        struct BodyMetrics: Encodable {
            let age:       Int?
            let gender:    String?
            let weight_kg: Double?
            let height_cm: Double?
        }
        let display_name:      String?
        let body:              BodyMetrics?
        let activity_level:    String?
        let food_preferences:  [String]?
    }

    @discardableResult
    func updateProfile(
        name:          String,
        age:           Int?,
        gender:        String?,
        weightKg:      Double?,
        heightCm:      Double?,
        activityLevel: String?,
        foodPrefs:     [String]
    ) async -> Bool {
        isLoading = true
        errorMessage = nil
        do {
            let body = ProfileUpdateBody(
                display_name:     name.isEmpty ? nil : name,
                body:             ProfileUpdateBody.BodyMetrics(
                    age:       age,
                    gender:    gender,
                    weight_kg: weightKg,
                    height_cm: heightCm
                ),
                activity_level:   activityLevel,
                food_preferences: foodPrefs.isEmpty ? nil : foodPrefs
            )
            let updated: UserProfileData = try await APIClient.shared.authPatch("/users/me", body: body)
            profile = updated
            isLoading = false
            return true
        } catch {
            errorMessage = friendlyAPIError(error)
            isLoading = false
            return false
        }
    }

    // MARK: - Delete Account

    func deleteAccount() async {
        isLoading = true
        errorMessage = nil
        // Step 1 — delete backend data (Firestore user doc + any other DBs the backend owns)
        do {
            try await APIClient.shared.authDelete("/users/me")
        } catch {
            errorMessage = friendlyAPIError(error)
            isLoading = false
            return
        }
        // Step 2 — delete Firebase Auth user (requires recent sign-in; surfaces reauthentication error if stale)
        do {
            try await Auth.auth().currentUser?.delete()
        } catch {
            // If this fails, backend data is already gone — still clear local session
            errorMessage = friendlyMessage(error)
        }
        // Step 3 — clear local session
        signOut()
    }

    // MARK: - Profile Photo Upload (GCS via backend: arfit/UserProfiles/{uid}/image)

    func uploadProfilePhoto(_ imageData: Data) async {
        struct AvatarResponse: Decodable { let avatar_url: String }
        do {
            let _: AvatarResponse = try await APIClient.shared.uploadImageData("/users/me/avatar", imageData: imageData)
            // Re-fetch profile so avatar_url propagates to all views
            await fetchProfile()
        } catch {
            errorMessage = friendlyAPIError(error)
        }
    }

    // MARK: - Error helpers

    private func friendlyMessage(_ error: Error) -> String {
        let code = AuthErrorCode(rawValue: (error as NSError).code)
        switch code {
        case .emailAlreadyInUse: return "That email is already registered. Try signing in."
        case .invalidEmail:      return "Please enter a valid email address."
        case .weakPassword:      return "Password must be at least 6 characters."
        case .wrongPassword:     return "Incorrect password. Try again."
        case .userNotFound:      return "No account found with that email."
        case .networkError:      return "Network error. Check your connection."
        case .tooManyRequests:   return "Too many attempts. Please wait and try again."
        case .userDisabled:      return "This account has been disabled."
        default:                 return error.localizedDescription
        }
    }

    private func friendlyAPIError(_ error: Error) -> String {
        if case APIError.http(let code, let msg) = error {
            if code == 429 { return "Too many attempts. Please wait 15 minutes." }
            if code == 400 { return msg ?? "Invalid or expired code." }
            if code == 404 { return "No account found with that email." }
            return msg ?? "Something went wrong. Try again."
        }
        if case APIError.noUser = error { return "Session expired. Please sign in again." }
        return "Network error. Check your connection."
    }
}
