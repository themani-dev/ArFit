import SwiftUI

enum AuthRoute: Hashable {
    case signIn
    case signUp
    case forgotPassword
    case otpSignup(email: String, name: String, password: String)
    case otpReset(email: String)
    case newPassword(email: String, code: String)
}

struct AuthFlowView: View {
    @State private var route: AuthRoute = .signIn

    var body: some View {
        ZStack {
            AuthBackground()

            switch route {
            case .signIn:
                SignInView(
                    onSignUp:         { withAnimation { route = .signUp } },
                    onForgotPassword: { withAnimation { route = .forgotPassword } }
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .leading).combined(with: .opacity),
                    removal:   .move(edge: .trailing).combined(with: .opacity)
                ))

            case .signUp:
                SignUpView(onSignIn: { withAnimation { route = .signIn } }) { name, email, password in
                    withAnimation { route = .otpSignup(email: email, name: name, password: password) }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal:   .move(edge: .leading).combined(with: .opacity)
                ))

            case .forgotPassword:
                ForgotPasswordView(
                    onBack: { withAnimation { route = .signIn } }
                ) { email in
                    withAnimation { route = .otpReset(email: email) }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal:   .move(edge: .leading).combined(with: .opacity)
                ))

            case let .otpSignup(email, name, password):
                OTPVerificationView(
                    email:    email,
                    purpose:  .signup(name: name, password: password),
                    onBack:   { withAnimation { route = .signUp } }
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal:   .move(edge: .leading).combined(with: .opacity)
                ))

            case let .otpReset(email):
                OTPVerificationView(
                    email:   email,
                    purpose: .passwordReset,
                    onBack:  { withAnimation { route = .forgotPassword } }
                ) { verifiedCode in
                    withAnimation { route = .newPassword(email: email, code: verifiedCode) }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal:   .move(edge: .leading).combined(with: .opacity)
                ))

            case let .newPassword(email, code):
                NewPasswordView(
                    email:  email,
                    code:   code,
                    onBack: { withAnimation { route = .forgotPassword } },
                    onDone: { withAnimation { route = .signIn } }
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal:   .move(edge: .leading).combined(with: .opacity)
                ))
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.82), value: route)
    }
}
