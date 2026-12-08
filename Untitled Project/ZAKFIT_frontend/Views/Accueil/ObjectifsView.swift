import SwiftUI

struct ObjectifsView: View {
    @Binding var estConnecte: Bool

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
                        estConnecte = false
                    }
                }
            }
            .navigationTitle("Objectifs")
        }
    }
}

#Preview {
    ObjectifsView(estConnecte: .constant(true))
}
