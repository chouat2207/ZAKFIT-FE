import SwiftUI

struct MainTabView: View {
    @Binding var estConnecte: Bool

    var body: some View {
        TabView {
            TableauDeBordView()
                .tabItem {
                    Label("Accueil", systemImage: "house")
                }

            RepasView()
                .tabItem {
                    Label("Repas", systemImage: "fork.knife")
                }

            ActivitesView()
                .tabItem {
                    Label("Activités", systemImage: "figure.run")
                }

            ObjectifsView(estConnecte: $estConnecte)
                .tabItem {
                    Label("Objectifs", systemImage: "target")
                }
        }
        .tint(.orange)
    }
}

#Preview {
    MainTabView(estConnecte: .constant(true))
}
