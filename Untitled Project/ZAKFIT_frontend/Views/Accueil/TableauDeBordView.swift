import SwiftUI

struct TableauDeBordView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Aujourd'hui") {
                    Text("Calories consommées : 0 kcal")
                    Text("Calories brûlées : 0 kcal")
                    Text("Activités : 0")
                }

                Section("Graphiques") {
                    Text("Bientôt ici")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Tableau de bord")
        }
    }
}

#Preview {
    TableauDeBordView()
}
