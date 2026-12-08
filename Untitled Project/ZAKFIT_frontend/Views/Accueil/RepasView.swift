import SwiftUI

struct RepasView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Petit-déjeuner") { Text("Aucun repas") }
                Section("Déjeuner") { Text("Aucun repas") }
                Section("Dîner") { Text("Aucun repas") }
                Section("Collation") { Text("Aucun repas") }
            }
            .navigationTitle("Mes repas")
        }
    }
}

#Preview {
    RepasView()
}
