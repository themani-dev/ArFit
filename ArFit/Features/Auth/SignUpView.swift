import SwiftUI

struct SignUpView: View {
    let onSignIn:     () -> Void
    let onOTPNeeded:  (String, String, String) -> Void  // name, email, password

    @EnvironmentObject private var auth: AuthManager
    @State private var name            = ""
    @State private var email           = ""
    @State private var password        = ""
    @State private var confirmPassword = ""

    private var passwordMismatch: Bool {
        !confirmPassword.isEmpty && confirmPassword != password
    }
    private var canSubmit: Bool {
        !name.isEmpty && !email.isEmpty && password.count >= 6 && confirmPassword == password
    }

    var body: some View {
        ZStack {
            AuthBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 72)

                    GlassCard {
                        VStack(spacing: 0) {
                            // Avatar
                            AuthAvatar()
                                .padding(.top, 36)
                                .padding(.bottom, 28)

                            // Heading inside card
                            VStack(spacing: 4) {
                                Text("CREATE ACCOUNT")
                                    .font(.system(size: 13, weight: .semibold))
                                    .kerning(2.5)
                                    .foregroundColor(Color.white.opacity(0.6))
                                Text("Start your fitness journey")
                                    .font(.system(size: 12, weight: .light))
                                    .foregroundColor(Color.white.opacity(0.3))
                            }
                            .padding(.bottom, 28)

                            // Fields
                            VStack(spacing: 28) {
                                UnderlineField(
                                    icon: "person",
                                    placeholder: "Full Name",
                                    text: $name,
                                    contentType: .name
                                )

                                UnderlineField(
                                    icon: "envelope",
                                    placeholder: "Email ID",
                                    text: $email,
                                    keyboard: .emailAddress,
                                    contentType: .emailAddress
                                )

                                UnderlineSecureField(
                                    icon: "lock",
                                    placeholder: "Password",
                                    text: $password
                                )

                                UnderlineSecureField(
                                    icon: "lock.rotation",
                                    placeholder: "Confirm Password",
                                    text: $confirmPassword
                                )

                                if passwordMismatch {
                                    HStack {
                                        Text("Passwords don't match")
                                            .font(.system(size: 11, weight: .light))
                                            .foregroundColor(Color.white.opacity(0.4))
                                        Spacer()
                                    }
                                    .padding(.top, -14)
                                }
                            }
                            .padding(.horizontal, 32)

                            if let msg = auth.errorMessage {
                                AuthErrorBanner(message: msg)
                                    .padding(.horizontal, 32)
                                    .padding(.top, 16)
                            }

                            AuthPrimaryButton(
                                title: "Continue",
                                isLoading: auth.isLoading,
                                disabled: !canSubmit
                            ) {
                                onOTPNeeded(name, email, password)
                            }
                            .padding(.horizontal, 32)
                            .padding(.top, 28)

                            AuthDivider()
                                .padding(.horizontal, 32)
                                .padding(.vertical, 20)

                            AuthGoogleButton(isLoading: auth.isLoading) {
                                Task { await auth.signInWithGoogle() }
                            }
                            .padding(.horizontal, 32)

                            Spacer().frame(height: 32)
                        }
                    }
                    .padding(.horizontal, 28)

                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .font(.system(size: 12, weight: .light))
                            .foregroundColor(Color.white.opacity(0.3))
                        Button(action: onSignIn) {
                            Text("Sign In")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color.white.opacity(0.6))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 24)

                    Spacer().frame(height: 48)
                }
            }
        }
    }
}
