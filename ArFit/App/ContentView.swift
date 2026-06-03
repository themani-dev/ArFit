import SwiftUI

enum AppScreen {
    case splash, auth, main
}

struct ContentView: View {
    @State private var screen: AppScreen = .splash

    var body: some View {
        ZStack {
            LinearGradient.arBg.ignoresSafeArea()

            switch screen {
            case .splash:
                SplashView()
                    .transition(.opacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
                            withAnimation(.easeInOut(duration: 0.5)) {
                                screen = .auth
                            }
                        }
                    }
            case .auth:
                AuthView { withAnimation(.easeInOut(duration: 0.4)) { screen = .main } }
                    .transition(.opacity)
            case .main:
                MainTabView()
                    .transition(.opacity)
            }
        }
    }
}
