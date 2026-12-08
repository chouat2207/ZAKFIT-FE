import Charts
import SwiftUI

struct TableauDeBordView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var viewModel = TableauDeBordViewModel()

    var body: some View {
        NavigationStack {
            List {
                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }

                if let d = viewModel.donnees {
                    Section("Aujourd'hui") {
                        VStack(alignment: .leading) {
                            Text("Calories consommées : \(Int(d.caloriesConsommeesAujourdhui)) / \(d.objectif.caloriesJour) kcal")
                            ProgressView(value: viewModel.progressionCalories)
                                .tint(.orange)
                        }
                        Text("Calories brûlées : \(Int(d.caloriesBruleesAujourdhui)) kcal")
                        HStack {
                            MacroView(nom: "Protéines", valeur: d.nutritionAujourdhui.proteines, objectif: d.objectif.proteinesJour)
                            MacroView(nom: "Glucides", valeur: d.nutritionAujourdhui.glucides, objectif: d.objectif.glucidesJour)
                            MacroView(nom: "Lipides", valeur: d.nutritionAujourdhui.lipides, objectif: d.objectif.lipidesJour)
                        }
                    }

                    Section("Cette semaine") {
                        VStack(alignment: .leading) {
                            Text("Entraînements : \(d.entrainementsSemaine) / \(d.objectif.entrainementsSemaine)")
                            ProgressView(value: viewModel.progressionEntrainements)
                                .tint(.green)
                        }
                        Text("Minutes d'activité : \(d.minutesSemaine) / \(d.objectif.minutesSemaine)")
                    }

                    Section("7 derniers jours") {
                        Chart(d.septDerniersJours) { jour in
                            BarMark(
                                x: .value("Jour", String(jour.jour.suffix(5))),
                                y: .value("Calories", jour.consommees)
                            )
                            .foregroundStyle(by: .value("Type", "Consommées"))
                            .position(by: .value("Type", "Consommées"))

                            BarMark(
                                x: .value("Jour", String(jour.jour.suffix(5))),
                                y: .value("Calories", jour.brulees)
                            )
                            .foregroundStyle(by: .value("Type", "Brûlées"))
                            .position(by: .value("Type", "Brûlées"))
                        }
                        .chartForegroundStyleScale(["Consommées": .orange, "Brûlées": .green])
                        .frame(height: 200)
                    }

                    if !d.messages.isEmpty {
                        Section("Conseils") {
                            ForEach(d.messages, id: \.self) { message in
                                Label(message, systemImage: "lightbulb")
                            }
                        }
                    }
                } else if viewModel.messageErreur.isEmpty {
                    ProgressView()
                }
            }
            .navigationTitle("Tableau de bord")
            .refreshable {
                await viewModel.charger()
            }
            .task {
                await viewModel.charger()
                if viewModel.doitSeReconnecter {
                    auth.deconnexion()
                }
            }
        }
    }
}

// petite case pour un macronutriment
struct MacroView: View {
    var nom: String
    var valeur: Double
    var objectif: Int

    var body: some View {
        VStack {
            Text(nom)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(Int(valeur)) / \(objectif) g")
                .font(.footnote)
                .bold()
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    TableauDeBordView()
        .environment(AuthViewModel())
}
