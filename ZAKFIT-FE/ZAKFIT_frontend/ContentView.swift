import SwiftUI

struct ContentView: View {
    @Environment(AuthViewModel.self) private var auth

    var body: some View {
        Group {
            if auth.estConnecte {
                MainTabView()
            } else {
                ConnexionView()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .deconnexion)) { _ in
            auth.deconnexion()
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthViewModel())
}
