import SwiftUI

struct PreferredNameView: View {
    @EnvironmentObject private var auth: AuthManager

    @State private var name    = ""
    @State private var animate = false

    private var canContinue: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        ZStack {
            AuthBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer().frame(height: 72)

                    GlassCard {
                        VStack(spacing: 0) {
                            AuthAvatar()
                                .padding(.top, 36)
                                .padding(.bottom, 28)

                            VStack(spacing: 4) {
                                Text("WELCOME")
                                    .font(.system(size: 13, weight: .semibold))
                                    .kerning(2.5)
                                    .foregroundColor(Color.white.opacity(0.6))
                                Text("What should we call you?")
                                    .font(.system(size: 12, weight: .light))
                                    .foregroundColor(Color.white.opacity(0.3))
                            }
                            .padding(.bottom, 32)

                            // Name field pre-filled from OAuth provider
                            UnderlineField(
                                icon: "person",
                                placeholder: "Preferred name or nickname",
                                text: $name,
                                contentType: .name
                            )
                            .padding(.horizontal, 28)

                            Text("This is how ArFit will address you. You can change it later in your profile.")
                                .font(.system(size: 11, weight: .light))
                                .foregroundColor(Color.white.opacity(0.35))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                                .padding(.top, 12)

                            Spacer().frame(height: 36)

                            // Continue button
                            Button {
                                Task { await auth.setPreferredName(name) }
                            } label: {
                                ZStack {
                                    if auth.isLoading {
                                        ProgressView().tint(.white)
                                    } else {
                                        HStack(spacing: 8) {
                                            Text("Continue")
                                                .font(.system(size: 15, weight: .semibold))
                                                .kerning(0.5)
                                            Image(systemName: "arrow.right")
                                                .font(.system(size: 13, weight: .semibold))
                                        }
                                        .foregroundColor(.white)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    canContinue
                                    ? LinearGradient(colors: [Color.arPrimary, Color(hex: "005fe0")],
                                                     startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [Color.white.opacity(0.08), Color.white.opacity(0.08)],
                                                     startPoint: .leading, endPoint: .trailing)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .animation(.easeInOut(duration: 0.2), value: canContinue)
                            }
                            .buttonStyle(.plain)
                            .disabled(!canContinue || auth.isLoading)
                            .padding(.horizontal, 28)

                            if let err = auth.errorMessage {
                                Text(err)
                                    .font(.system(size: 12, weight: .light))
                                    .foregroundColor(.arDestructive)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 24)
                                    .padding(.top, 10)
                            }

                            Spacer().frame(height: 36)
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer().frame(height: 48)
                }
            }
        }
        .onAppear {
            // Pre-fill from Firebase user's OAuth-provided display name
            if let googleName = auth.user?.displayName, !googleName.isEmpty {
                name = googleName
            }
            withAnimation(.easeOut(duration: 0.5)) { animate = true }
        }
        .opacity(animate ? 1 : 0)
        .offset(y: animate ? 0 : 24)
    }
}
