import SwiftUI

struct ObjectifsView: View {
    @Environment(AuthViewModel.self) private var auth

    var body: some View {
        NavigationStack {
            List {
                Section("Mes objectifs") {
                    Text("Poids cible : -")
                    Text("Calories par jour : -")
                    Text("Entraînements par semaine : -")
                }

                Section("Mon profil") {
                    Text("Nom, prénom, taille, poids...")
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button("Se déconnecter", role: .destructive) {
                        auth.deconnexion()
                    }
                }
            }
            .navigationTitle("Objectifs")
        }
    }
}

#Preview {
    ObjectifsView()
        .environment(AuthViewModel())
}
