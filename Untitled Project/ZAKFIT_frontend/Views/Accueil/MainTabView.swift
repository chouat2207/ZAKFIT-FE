import SwiftUI

struct MainTabView: View {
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

            ObjectifsView()
                .tabItem {
                    Label("Objectifs", systemImage: "target")
                }
        }
        .tint(.orange)
    }
}

#Preview {
    MainTabView()
        .environment(AuthViewModel())
}
