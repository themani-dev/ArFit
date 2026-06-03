import SwiftUI

struct AuthView: View {
    var onSuccess: () -> Void

    @State private var mode: AuthMode = .login
    @State private var email    = ""
    @State private var password = ""
    @State private var name     = ""
    @State private var pressing = false

    enum AuthMode { case login, signup }

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "1a1a1a"), Color(hex: "111111"), Color(hex: "0a0a0a")],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    Spacer().frame(height: 60)

                    // Logo
                    VStack(spacing: 12) {
                        ZStack {
                            LinearGradient(
                                colors: [Color(hex: "1e2a3a"), Color(hex: "0a1628")],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .shadow(color: Color.black.opacity(0.5), radius: 8, y: 3)

                            Image(systemName: "figure.strengthtraining.traditional")
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundColor(.white)
                        }

                        VStack(spacing: 4) {
                            Text("Arfit")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.arText)
                            Text("Your personal fitness AI")
                                .font(.arCaption())
                                .foregroundColor(.arTextSub)
                        }
                    }

                    // Mode switcher
                    HStack(spacing: 0) {
                        ForEach([AuthMode.login, AuthMode.signup], id: \.self) { m in
                            Button(action: { withAnimation(.easeInOut(duration: 0.2)) { mode = m } }) {
                                Text(m == .login ? "Log In" : "Sign Up")
                                    .font(.arBodyMed())
                                    .foregroundColor(mode == m ? .arText : .arTextSub)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(
                                        mode == m
                                        ? LinearGradient(colors: [Color(hex: "2a2a2a"), Color(hex: "1e1e1e")], startPoint: .top, endPoint: .bottom)
                                        : LinearGradient(colors: [.clear, .clear], startPoint: .top, endPoint: .bottom)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .shadow(color: mode == m ? Color.black.opacity(0.4) : .clear, radius: 4, y: 2)
                            }
                        }
                    }
                    .padding(4)
                    .background(Color(hex: "1a1a1a"))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.06), lineWidth: 1))

                    // Form fields
                    VStack(spacing: 16) {
                        if mode == .signup {
                            AuthField(label: "FULL NAME", placeholder: "John Smith", text: $name)
                        }
                        AuthField(label: "EMAIL ADDRESS", placeholder: "you@example.com", text: $email, keyboard: .emailAddress)
                        AuthField(label: "PASSWORD", placeholder: "••••••••", text: $password, isSecure: true)
                    }

                    // Primary button
                    Button(action: onSuccess) {
                        Text(mode == .login ? "Log In" : "Create Account")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "1a8cff"), Color.arPrimary, Color(hex: "005fe0")],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: Color.black.opacity(0.4), radius: 8, y: 4)
                    }
                    .scaleEffect(pressing ? 0.97 : 1.0)
                    .animation(.easeInOut(duration: 0.15), value: pressing)
                    ._onButtonGesture(pressing: $pressing, perform: {})

                    // Divider
                    HStack {
                        Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
                        Text("or continue with")
                            .font(.arMicro())
                            .foregroundColor(.arTextMuted)
                            .fixedSize()
                        Rectangle().fill(Color.white.opacity(0.07)).frame(height: 1)
                    }

                    // Social buttons
                    HStack(spacing: 12) {
                        SocialButton(label: "Apple",  icon: "apple.logo", action: onSuccess)
                        SocialButton(label: "Google", icon: "g.circle.fill", action: onSuccess)
                    }

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 24)
            }
        }
    }
}

// MARK: - Auth Field

struct AuthField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var isSecure: Bool = false

    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.arLabel())
                .foregroundColor(.arTextSub)
                .kerning(0.5)

            Group {
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboard)
                        .autocapitalization(.none)
                }
            }
            .font(.arBody())
            .foregroundColor(.arText)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                LinearGradient(colors: [Color.arInputBg, Color.arInputBgDark], startPoint: .top, endPoint: .bottom)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(focused ? Color.white.opacity(0.25) : Color.white.opacity(0.08), lineWidth: 1)
            )
            .focused($focused)
        }
    }
}

// MARK: - Social Button

struct SocialButton: View {
    let label: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                Text(label)
                    .font(.arBodyMed())
            }
            .foregroundColor(Color(hex: "cccccc"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                LinearGradient(colors: [Color(hex: "222222"), Color(hex: "181818")], startPoint: .top, endPoint: .bottom)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.08), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.4), radius: 4, y: 3)
        }
    }
}

// Needed for press animation
extension View {
    func _onButtonGesture(pressing: Binding<Bool>, perform: @escaping () -> Void) -> some View {
        self.simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressing.wrappedValue = true }
                .onEnded   { _ in pressing.wrappedValue = false; perform() }
        )
    }
}

#Preview {
    AuthView(onSuccess: {})
}
