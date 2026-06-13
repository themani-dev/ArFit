import Foundation

enum AppConfig {
    static var backendBaseURL: String {
#if DEBUG
        return "http://localhost:8080"
#else
        return "https://arfit-backend.run.app"  // TODO: replace with actual Cloud Run URL after first deploy
#endif
    }
}
