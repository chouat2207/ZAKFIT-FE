import SwiftUI

struct ContentView: View {
    @Environment(AuthViewModel.self) private var auth

    var body: some View {
        if auth.estConnecte {
            MainTabView()
        } else {
            ConnexionView()
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthViewModel())
}
