import SwiftUI

struct HistoriqueView: View {
    @State private var viewModel = HistoriqueViewModel()

    var body: some View {
        List {
            Section {
                Picker("Vue", selection: $viewModel.vue) {
                    ForEach(VueHistorique.allCases, id: \.self) { vue in
                        Text(vue.titre).tag(vue)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                SelecteurPeriode(titre: viewModel.titrePeriode) { valeur in
                    viewModel.changerPeriode(de: valeur)
                }
            }

            if !viewModel.messageErreur.isEmpty {
                Text(viewModel.messageErreur)
                    .foregroundStyle(.red)
            }

            if let h = viewModel.historique {
                Section("Résumé") {
                    HStack {
                        ChiffreCle(valeur: "\(h.nombreSeances)", legende: "séances")
                        ChiffreCle(valeur: "\(h.totalMinutes)", legende: "minutes")
                        ChiffreCle(valeur: "\(h.totalCalories)", legende: "kcal brûlées", couleur: .green)
                    }
                }

                if viewModel.joursActifs.isEmpty {
                    Section {
                        Text("Aucune activité sur cette période")
                            .foregroundStyle(.secondary)
                    }
                }

                ForEach(viewModel.joursActifs) { jour in
                    Section {
                        ForEach(jour.activites) { activite in
                            ActiviteRow(activite: activite)
                        }
                    } header: {
                        HStack {
                            Text(jour.jour.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                            Spacer()
                            Text("\(jour.minutes) min · \(jour.calories) kcal")
                        }
                    }
                }
            } else if viewModel.messageErreur.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Historique")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: "\(viewModel.vue.rawValue)-\(viewModel.dateReference.jourAPI)") {
            await viewModel.charger()
        }
        .refreshable {
            await viewModel.charger()
        }
    }
}

#Preview {
    NavigationStack {
        HistoriqueView()
    }
}
