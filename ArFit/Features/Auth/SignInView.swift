import SwiftUI

struct SignInView: View {
    let onSignUp:          () -> Void
    let onForgotPassword:  () -> Void

    @EnvironmentObject private var auth: AuthManager
    @State private var email    = ""
    @State private var password = ""

    var body: some View {
        ZStack {
            AuthBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 64)

                    // ── Logo above card ──────────────────────────────────
                    VStack(spacing: 10) {
                        Image("ArFitLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 90, height: 90)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                            .shadow(color: Color.black.opacity(0.5), radius: 16, y: 6)

                        Text("ArFit")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.white)

                        Text("YOUR FITNESS AI")
                            .font(.system(size: 10, weight: .semibold))
                            .kerning(3)
                            .foregroundColor(Color.white.opacity(0.4))
                    }
                    .padding(.bottom, 32)

                    // ── Glass card — login fields only ────────────────────
                    GlassCard {
                        VStack(spacing: 0) {
                            VStack(spacing: 28) {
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
                            }
                            .padding(.horizontal, 28)
                            .padding(.top, 28)

                            // Remember me + Forgot
                            HStack {
                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.square.fill")
                                        .font(.system(size: 13))
                                        .foregroundColor(Color.arPrimary.opacity(0.7))
                                    Text("Remember me")
                                        .font(.system(size: 12, weight: .light))
                                        .foregroundColor(Color.white.opacity(0.55))
                                }
                                Spacer()
                                Button(action: onForgotPassword) {
                                    Text("Forgot Password?")
                                        .font(.system(size: 12, weight: .light))
                                        .italic()
                                        .foregroundColor(Color.arPrimary.opacity(0.8))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 28)
                            .padding(.top, 18)

                            // Error
                            if let msg = auth.errorMessage {
                                AuthErrorBanner(message: msg)
                                    .padding(.horizontal, 28)
                                    .padding(.top, 14)
                            }

                            // Login button
                            AuthPrimaryButton(
                                title: "Login",
                                isLoading: auth.isLoading,
                                disabled: email.isEmpty || password.isEmpty
                            ) {
                                Task { await auth.signIn(email: email, password: password) }
                            }
                            .padding(.horizontal, 28)
                            .padding(.top, 24)
                            .padding(.bottom, 28)
                        }
                    }
                    .padding(.horizontal, 28)

                    // ── Social icon buttons row ───────────────────────────
                    VStack(spacing: 14) {
                        HStack(spacing: 6) {
                            Rectangle().fill(Color.white.opacity(0.08)).frame(height: 0.5)
                            Text("or sign in with")
                                .font(.system(size: 10, weight: .light))
                                .kerning(0.5)
                                .foregroundColor(Color.white.opacity(0.3))
                                .fixedSize()
                            Rectangle().fill(Color.white.opacity(0.08)).frame(height: 0.5)
                        }
                        .padding(.horizontal, 28)

                        HStack(spacing: 16) {
                            // Google
                            SocialIconButton(action: { Task { await auth.signInWithGoogle() } }) {
                                Text("G")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(Color(hex: "4285F4"))
                            }

                            // Apple (placeholder — add Sign in with Apple later)
                            SocialIconButton(action: {}) {
                                Image(systemName: "apple.logo")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color.white.opacity(0.7))
                            }

                            // Coming soon slot
                            SocialIconButton(action: {}, dimmed: true) {
                                Image(systemName: "ellipsis")
                                    .font(.system(size: 14, weight: .light))
                                    .foregroundColor(Color.white.opacity(0.25))
                            }
                        }
                    }
                    .padding(.top, 24)

                    // ── Sign up link ──────────────────────────────────────
                    HStack(spacing: 4) {
                        Text("Don't have an account?")
                            .font(.system(size: 12, weight: .light))
                            .foregroundColor(Color.white.opacity(0.45))
                        Button(action: onSignUp) {
                            Text("Sign Up")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Color.arPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 28)

                    Spacer().frame(height: 48)
                }
            }
        }
    }
}

// MARK: - Social icon button

struct SocialIconButton<Icon: View>: View {
    let action: () -> Void
    var dimmed: Bool = false
    let icon:   () -> Icon

    init(action: @escaping () -> Void, dimmed: Bool = false, @ViewBuilder icon: @escaping () -> Icon) {
        self.action = action
        self.dimmed = dimmed
        self.icon   = icon
    }

    var body: some View {
        Button(action: action) {
            icon()
                .frame(width: 48, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(dimmed ? 0.02 : 0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(dimmed ? 0.05 : 0.12), lineWidth: 0.5)
                        )
                )
        }
        .buttonStyle(.plain)
        .opacity(dimmed ? 0.5 : 1)
    }
}
