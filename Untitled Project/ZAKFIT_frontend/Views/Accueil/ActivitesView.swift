import SwiftUI

struct ActivitesView: View {
    var body: some View {
        NavigationStack {
            List {
                Text("Aucune activité pour le moment")
                    .foregroundStyle(.secondary)
            }
            .navigationTitle("Mes activités")
        }
    }
}

#Preview {
    ActivitesView()
}
