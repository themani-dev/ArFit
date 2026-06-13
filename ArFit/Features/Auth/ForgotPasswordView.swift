import SwiftUI

struct ForgotPasswordView: View {
    let onBack:       () -> Void
    let onOTPNeeded:  (String) -> Void   // email → navigate to OTP

    @EnvironmentObject private var auth: AuthManager
    @State private var email = ""

    var body: some View {
        ZStack {
            AuthBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 64)

                    // Logo above card
                    VStack(spacing: 10) {
                        Image("ArFitLogo")
                            .resizable().scaledToFit()
                            .frame(width: 90, height: 90)
                            .clipShape(RoundedRectangle(cornerRadius: 22))
                            .shadow(color: Color.black.opacity(0.5), radius: 16, y: 6)
                        Text("ArFit")
                            .font(.system(size: 28, weight: .bold)).foregroundColor(.white)
                        Text("YOUR FITNESS AI")
                            .font(.system(size: 10, weight: .semibold)).kerning(3)
                            .foregroundColor(Color.white.opacity(0.4))
                    }
                    .padding(.bottom, 32)

                    GlassCard {
                        VStack(spacing: 0) {
                            VStack(spacing: 6) {
                                Text("FORGOT PASSWORD")
                                    .font(.system(size: 12, weight: .semibold))
                                    .kerning(2.5)
                                    .foregroundColor(Color.white.opacity(0.6))
                                Text("We'll send a verification code to your email")
                                    .font(.system(size: 12, weight: .light))
                                    .foregroundColor(Color.white.opacity(0.35))
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 28)
                            .padding(.bottom, 28)

                            UnderlineField(
                                icon: "envelope",
                                placeholder: "Email ID",
                                text: $email,
                                keyboard: .emailAddress,
                                contentType: .emailAddress
                            )
                            .padding(.horizontal, 28)

                            if let msg = auth.errorMessage {
                                AuthErrorBanner(message: msg)
                                    .padding(.horizontal, 28)
                                    .padding(.top, 14)
                            }

                            AuthPrimaryButton(
                                title: "Send Code",
                                isLoading: auth.isLoading,
                                disabled: email.isEmpty
                            ) {
                                onOTPNeeded(email)
                            }
                            .padding(.horizontal, 28)
                            .padding(.top, 24)
                            .padding(.bottom, 28)
                        }
                    }
                    .padding(.horizontal, 28)

                    Button(action: onBack) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 11, weight: .semibold))
                            Text("Back to Sign In")
                                .font(.system(size: 12, weight: .light))
                        }
                        .foregroundColor(Color.white.opacity(0.35))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 24)

                    Spacer().frame(height: 48)
                }
            }
        }
    }
}
