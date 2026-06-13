import SwiftUI

// MARK: - OTP purpose

enum OTPPurpose {
    case signup(name: String, password: String)
    case passwordReset
}

// MARK: - OTP Verification View

struct OTPVerificationView: View {
    let email:   String
    let purpose: OTPPurpose
    let onBack:  () -> Void
    var onVerified: ((String) -> Void)? = nil   // called with verified code; passwordReset only

    @EnvironmentObject private var auth: AuthManager
    @State private var code           = ""
    @State private var secondsLeft    = 60
    @State private var canResend      = false
    @State private var otpSent        = false
    @State private var errorMsg: String?
    @State private var shakeOffset: CGFloat = 0

    private var purposeString: String {
        switch purpose {
        case .signup:        return "signup"
        case .passwordReset: return "reset"
        }
    }

    private var maskedEmail: String {
        let parts = email.split(separator: "@")
        guard parts.count == 2 else { return email }
        let local  = String(parts[0])
        let domain = String(parts[1])
        let visible = local.count > 2 ? String(local.prefix(2)) : String(local.prefix(1))
        return "\(visible)***@\(domain)"
    }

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
                                    .font(.arBodyMed())
                            }
                            .foregroundColor(Color.arPrimary)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                    .padding(.horizontal, 28)
                    .padding(.bottom, 40)

                    // Icon
                    ZStack {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Color.white.opacity(0.06))
                            .overlay(RoundedRectangle(cornerRadius: 22)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1))
                            .frame(width: 76, height: 76)
                        Image(systemName: "envelope.badge.fill")
                            .font(.system(size: 30, weight: .light))
                            .foregroundColor(Color.arPrimary.opacity(0.8))
                    }
                    .padding(.bottom, 24)

                    // Heading
                    VStack(spacing: 8) {
                        Text("Verify your email")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                        Text("We sent a 6-digit code to")
                            .font(.system(size: 13, weight: .light))
                            .foregroundColor(Color.white.opacity(0.45))
                        Text(maskedEmail)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color.arPrimary)
                    }
                    .padding(.bottom, 40)

                    // OTP boxes
                    OTPBoxRow(code: $code)
                        .offset(x: shakeOffset)
                        .padding(.horizontal, 28)

                    // Error
                    if let msg = errorMsg {
                        Text(msg)
                            .font(.system(size: 12, weight: .light))
                            .foregroundColor(Color(hex: "ff6b6b"))
                            .padding(.top, 12)
                            .transition(.opacity)
                    }

                    Spacer().frame(height: 32)

                    // Verify button
                    AuthPrimaryButton(
                        title: "Verify",
                        isLoading: auth.isLoading,
                        disabled: code.count < 6
                    ) {
                        verify()
                    }
                    .padding(.horizontal, 28)

                    // Resend
                    Group {
                        if canResend {
                            Button {
                                Task { await resend() }
                            } label: {
                                Text("Resend code")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(Color.arPrimary)
                            }
                            .buttonStyle(.plain)
                        } else {
                            Text("Resend in \(secondsLeft)s")
                                .font(.system(size: 12, weight: .light))
                                .foregroundColor(Color.white.opacity(0.3))
                        }
                    }
                    .padding(.top, 20)

                    Spacer().frame(height: 48)
                }
            }
        }
        .onAppear {
            Task { await sendInitial() }
        }
        .onChange(of: code) { _, new in
            if new.count == 6 { verify() }
        }
    }

    // MARK: - Actions

    private func sendInitial() async {
        let ok = await auth.sendOTP(to: email, purpose: purposeString)
        if ok {
            otpSent = true
            startTimer()
        }
    }

    private func resend() async {
        code = ""
        errorMsg = nil
        secondsLeft = 60
        canResend = false
        let ok = await auth.sendOTP(to: email, purpose: purposeString)
        if ok { startTimer() }
    }

    private func verify() {
        errorMsg = nil
        Task { await performVerify() }
    }

    private func performVerify() async {
        let result = await auth.verifyOTP(email: email, code: code, purpose: purposeString)
        switch result {
        case .valid:
            handleVerified()
        case .invalid:
            shake()
            errorMsg = "Invalid or expired code. Please try again."
            code = ""
        }
    }

    private func handleVerified() {
        switch purpose {
        case let .signup(name, password):
            Task { await auth.createAccount(name: name, email: email, password: password) }
        case .passwordReset:
            onVerified?(code)
        }
    }

    private func startTimer() {
        canResend = false
        Task {
            while secondsLeft > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                await MainActor.run { secondsLeft -= 1 }
            }
            await MainActor.run { canResend = true }
        }
    }

    private func shake() {
        withAnimation(.easeInOut(duration: 0.06).repeatCount(5, autoreverses: true)) {
            shakeOffset = 8
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { shakeOffset = 0 }
    }
}

// MARK: - 6-box OTP input

struct OTPBoxRow: View {
    @Binding var code: String
    @FocusState private var focused: Bool

    var body: some View {
        ZStack {
            // Hidden capture field
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .focused($focused)
                .opacity(0.001)
                .frame(width: 1, height: 1)
                .onChange(of: code) { _, new in
                    code = String(new.filter(\.isNumber).prefix(6))
                }

            // Visual boxes
            HStack(spacing: 10) {
                ForEach(0..<6, id: \.self) { i in
                    let chars   = Array(code)
                    let char    = chars.count > i ? String(chars[i]) : ""
                    let isNext  = chars.count == i

                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(char.isEmpty ? 0.04 : 0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        isNext && focused
                                            ? Color.arPrimary.opacity(0.7)
                                            : Color.white.opacity(char.isEmpty ? 0.1 : 0.25),
                                        lineWidth: 1
                                    )
                            )
                            .frame(width: 46, height: 56)

                        if char.isEmpty {
                            if isNext && focused {
                                RoundedRectangle(cornerRadius: 1)
                                    .fill(Color.arPrimary)
                                    .frame(width: 1.5, height: 22)
                                    .opacity(0.9)
                                    .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: focused)
                            }
                        } else {
                            Text(char)
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundColor(.white)
                                .transition(.scale(scale: 0.6).combined(with: .opacity))
                        }
                    }
                    .animation(.spring(response: 0.25, dampingFraction: 0.7), value: char)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
        }
        .onAppear { focused = true }
    }
}
