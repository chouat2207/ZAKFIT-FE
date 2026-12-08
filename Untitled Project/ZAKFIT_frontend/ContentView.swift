import SwiftUI

struct ContentView: View {
    // pour l'instant on garde juste un booleen
    @State private var estConnecte = false

    var body: some View {
        if estConnecte {
            MainTabView(estConnecte: $estConnecte)
        } else {
            ConnexionView(estConnecte: $estConnecte)
        }
    }
}

#Preview {
    ContentView()
}
