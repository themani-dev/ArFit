import SwiftUI
struct ContentView: View {
    @EnvironmentObject private var auth: AuthManager
    @State private var splashDone = false
    var body: some View {
        ZStack {
            LinearGradient.arBg.ignoresSafeArea()
            if !splashDone {
                SplashView().transition(.opacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
                            withAnimation(.easeInOut(duration: 0.5)) { splashDone = true }
                        }
                    }
            } else if !auth.isSignedIn {
                AuthFlowView().transition(.opacity)
            } else if auth.needsDisplayName {
                PreferredNameView().transition(.opacity)
            } else if auth.needsOnboarding {
                OnboardingView().transition(.opacity)
            } else {
                MainTabView().transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: splashDone)
        .animation(.easeInOut(duration: 0.4), value: auth.isSignedIn)
        .animation(.easeInOut(duration: 0.4), value: auth.needsDisplayName)
        .animation(.easeInOut(duration: 0.4), value: auth.needsOnboarding)
        .hideKeyboardOnTap()
    }
}
