import SwiftUI

struct SplashView: View {
    @State private var visible = false
    @State private var pulsing = false

    var body: some View {
        ZStack {
            LinearGradient.arBg.ignoresSafeArea()

            VStack(spacing: 20) {
                // Logo icon
                ZStack {
                    Color(hex: "1a1a1a")
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(color: Color.black.opacity(0.5), radius: 12, y: 4)

                    Image(systemName: "figure.strengthtraining.traditional")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(.white)
                }

                // Wordmark
                VStack(spacing: 4) {
                    Text("Arfit")
                        .font(.system(size: 44, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color(hex: "888888")],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                    Text("YOUR FITNESS AI")
                        .font(.system(size: 12, weight: .semibold))
                        .kerning(2.5)
                        .foregroundColor(.arTextMuted)
                }

                // Loading dots
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(Color.arPrimary)
                            .frame(width: 6, height: 6)
                            .scaleEffect(pulsing ? 1.0 : 0.5)
                            .opacity(pulsing ? 1.0 : 0.3)
                            .animation(
                                .easeInOut(duration: 0.6)
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(i) * 0.2),
                                value: pulsing
                            )
                    }
                }
                .padding(.top, 4)
            }
            .scaleEffect(visible ? 1.0 : 0.7)
            .offset(y: visible ? 0 : 20)
            .opacity(visible ? 1.0 : 0)
            .animation(.easeOut(duration: 0.4), value: visible)
        }
        .onAppear {
            visible = true
            pulsing = true
        }
    }
}

#Preview {
    SplashView()
}
