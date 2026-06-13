import SwiftUI

struct NewPasswordView: View {
    let email:  String
    let code:   String
    let onBack: () -> Void
    let onDone: () -> Void

    @EnvironmentObject private var auth: AuthManager
    @State private var password        = ""
    @State private var confirmPassword = ""
    @State private var done            = false

    private var mismatch: Bool { !confirmPassword.isEmpty && confirmPassword != password }
    private var canSubmit: Bool { password.count >= 6 && confirmPassword == password }

    var body: some View {
        ZStack {
            AuthBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 64)

                    // Back
                    HStack {
                        Button(action: onBack) {
                            HStack(spacing: 6) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Back")
                            }
                            .foregroundColor(Color.arPrimary)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 40)

                    if done {
                        // ── Success state ───────────────────────────
                        VStack(spacing: 24) {
                            ZStack {
                                Circle()
                                    .fill(Color.arSuccess.opacity(0.1))
                                    .frame(width: 88, height: 88)
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 44))
                                    .foregroundColor(Color.arSuccess.opacity(0.8))
                            }

                            VStack(spacing: 8) {
                                Text("Password Updated")
                                    .font(.system(size: 22, weight: .bold))
                                    .foregroundColor(.white)
                                Text("You can now sign in with your new password.")
                                    .font(.system(size: 13, weight: .light))
                                    .foregroundColor(Color.white.opacity(0.45))
                                    .multilineTextAlignment(.center)
                            }

                            AuthPrimaryButton(title: "Sign In", isLoading: false, disabled: false, action: onDone)
                                .padding(.top, 8)
                        }
                        .padding(.horizontal, 28)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    } else {
                        // ── Form ────────────────────────────────────
                        // Icon
                        ZStack {
                            RoundedRectangle(cornerRadius: 22)
                                .fill(Color.white.opacity(0.06))
                                .overlay(RoundedRectangle(cornerRadius: 22)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1))
                                .frame(width: 76, height: 76)
                            Image(systemName: "lock.rotation")
                                .font(.system(size: 30, weight: .light))
                                .foregroundColor(Color.arPrimary.opacity(0.8))
                        }
                        .padding(.bottom, 24)

                        VStack(spacing: 8) {
                            Text("New Password")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            Text("Choose a strong password for your account")
                                .font(.system(size: 13, weight: .light))
                                .foregroundColor(Color.white.opacity(0.45))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.bottom, 40)

                        GlassCard {
                            VStack(spacing: 28) {
                                UnderlineSecureField(
                                    icon: "lock",
                                    placeholder: "New password",
                                    text: $password
                                )

                                UnderlineSecureField(
                                    icon: "lock.fill",
                                    placeholder: "Confirm new password",
                                    text: $confirmPassword
                                )

                                if mismatch {
                                    HStack {
                                        Text("Passwords don't match")
                                            .font(.system(size: 11, weight: .light))
                                            .foregroundColor(Color(hex: "ff6b6b"))
                                        Spacer()
                                    }
                                    .padding(.top, -16)
                                }
                            }
                            .padding(.horizontal, 28)
                            .padding(.vertical, 28)
                        }
                        .padding(.horizontal, 28)

                        if let msg = auth.errorMessage {
                            AuthErrorBanner(message: msg)
                                .padding(.horizontal, 28)
                                .padding(.top, 14)
                        }

                        AuthPrimaryButton(
                            title: "Update Password",
                            isLoading: auth.isLoading,
                            disabled: !canSubmit
                        ) {
                            Task {
                                let ok = await auth.updatePassword(email: email, code: code, newPassword: password)
                                if ok { withAnimation { done = true } }
                            }
                        }
                        .padding(.horizontal, 28)
                        .padding(.top, 24)
                    }

                    Spacer().frame(height: 48)
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: done)
        }
    }
}
