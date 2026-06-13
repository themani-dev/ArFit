import SwiftUI

// MARK: - Auth background (dark radial gradient matching reference)

struct AuthBackground: View {
    var body: some View {
        ZStack {
            Color(hex: "0d0d0d").ignoresSafeArea()
            RadialGradient(
                colors: [Color(hex: "383838"), Color(hex: "1c1c1c"), Color(hex: "0d0d0d")],
                center: .center,
                startRadius: 0,
                endRadius: 420
            )
            .ignoresSafeArea()
        }
    }
}

// MARK: - Floating glass card

struct GlassCard<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
            .shadow(color: Color.black.opacity(0.6), radius: 48, x: 0, y: 20)
            .shadow(color: Color.black.opacity(0.3), radius: 12, x: 0, y: 4)
    }
}

// MARK: - Avatar (top of card)

struct AuthAvatar: View {
    var body: some View {
        Image("ArFitLogo")
            .resizable()
            .scaledToFit()
            .frame(width: 86, height: 86)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.5), radius: 10, y: 4)
    }
}

// MARK: - Underline input field (icon + text + bottom line)

struct UnderlineField: View {
    let icon:        String
    let placeholder: String
    @Binding var text: String
    var keyboard:    UIKeyboardType     = .default
    var contentType: UITextContentType? = nil
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .light))
                    .foregroundColor(focused ? Color.white.opacity(0.7) : Color.white.opacity(0.35))
                    .frame(width: 20)

                TextField(placeholder, text: $text)
                    .font(.system(size: 15, weight: .light))
                    .foregroundColor(Color.white.opacity(0.85))
                    .keyboardType(keyboard)
                    .textContentType(contentType)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .focused($focused)
                    .placeholder(when: text.isEmpty) {
                        Text(placeholder)
                            .font(.system(size: 15, weight: .light))
                            .foregroundColor(Color.white.opacity(0.3))
                    }
            }

            Rectangle()
                .fill(focused ? Color.white.opacity(0.45) : Color.white.opacity(0.15))
                .frame(height: 0.5)
                .animation(.easeInOut(duration: 0.2), value: focused)
        }
    }
}

// MARK: - Underline secure field

struct UnderlineSecureField: View {
    let icon:        String
    let placeholder: String
    @Binding var text: String
    @State  private var visible  = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .light))
                    .foregroundColor(focused ? Color.white.opacity(0.7) : Color.white.opacity(0.35))
                    .frame(width: 20)

                Group {
                    if visible {
                        TextField(placeholder, text: $text)
                            .autocapitalization(.none)
                    } else {
                        SecureField(placeholder, text: $text)
                    }
                }
                .font(.system(size: 15, weight: .light))
                .foregroundColor(Color.white.opacity(0.85))
                .textContentType(.password)
                .focused($focused)

                Button { visible.toggle() } label: {
                    Image(systemName: visible ? "eye.slash" : "eye")
                        .font(.system(size: 13, weight: .light))
                        .foregroundColor(Color.white.opacity(0.3))
                }
                .buttonStyle(.plain)
            }

            Rectangle()
                .fill(focused ? Color.white.opacity(0.45) : Color.white.opacity(0.15))
                .frame(height: 0.5)
                .animation(.easeInOut(duration: 0.2), value: focused)
        }
    }
}

// MARK: - Primary button (monochromatic, uppercase, wide)

struct AuthPrimaryButton: View {
    let title:     String
    let isLoading: Bool
    let disabled:  Bool
    let action:    () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(Color.white.opacity(0.7))
                        .scaleEffect(0.85)
                } else {
                    Text(title.uppercased())
                        .font(.system(size: 13, weight: .semibold))
                        .kerning(2.5)
                        .foregroundColor(disabled ? Color.white.opacity(0.3) : Color.white.opacity(0.85))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(disabled ? Color.white.opacity(0.04) : Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(disabled ? 0.06 : 0.18), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(disabled || isLoading)
        .animation(.easeInOut(duration: 0.2), value: disabled)
    }
}

// MARK: - Google button (muted to match monochromatic vibe)

struct AuthGoogleButton: View {
    let isLoading: Bool
    let action:    () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                ZStack {
                    Circle().fill(Color.white.opacity(0.1)).frame(width: 22, height: 22)
                    Text("G")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.6))
                }
                Text("Continue with Google")
                    .font(.system(size: 13, weight: .light))
                    .kerning(0.5)
                    .foregroundColor(Color.white.opacity(0.55))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .opacity(isLoading ? 0.4 : 1)
    }
}

// MARK: - Divider

struct AuthDivider: View {
    var body: some View {
        HStack(spacing: 16) {
            Rectangle().fill(Color.white.opacity(0.1)).frame(height: 0.5)
            Text("or")
                .font(.system(size: 11, weight: .light))
                .kerning(1)
                .foregroundColor(Color.white.opacity(0.25))
            Rectangle().fill(Color.white.opacity(0.1)).frame(height: 0.5)
        }
    }
}

// MARK: - Error banner

struct AuthErrorBanner: View {
    let message: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle")
                .font(.system(size: 13, weight: .light))
                .foregroundColor(Color.white.opacity(0.5))
            Text(message)
                .font(.system(size: 12, weight: .light))
                .foregroundColor(Color.white.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8)
            .stroke(Color.white.opacity(0.1), lineWidth: 0.5))
        .transition(.opacity.combined(with: .scale(scale: 0.97, anchor: .top)))
    }
}

// MARK: - Placeholder modifier

extension View {
    func placeholder<T: View>(when show: Bool, @ViewBuilder placeholder: () -> T) -> some View {
        ZStack(alignment: .leading) {
            if show { placeholder() }
            self
        }
    }
}
