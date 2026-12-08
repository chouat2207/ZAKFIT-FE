import SwiftUI

struct ObjectifsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var viewModel = ObjectifsViewModel()

    var body: some View {
        NavigationStack {
            Form {
                Section("Mes objectifs") {
                    LabeledContent("Poids cible (kg)") {
                        TextField("-", text: $viewModel.poidsCible)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    Stepper("Calories / jour : \(viewModel.caloriesJour)", value: $viewModel.caloriesJour, in: 1000...5000, step: 50)
                    Button("Calculer selon mon poids et mon objectif") {
                        viewModel.calculerCalories()
                    }
                    Stepper("Protéines : \(viewModel.proteinesJour) g", value: $viewModel.proteinesJour, in: 0...400, step: 5)
                    Stepper("Glucides : \(viewModel.glucidesJour) g", value: $viewModel.glucidesJour, in: 0...600, step: 5)
                    Stepper("Lipides : \(viewModel.lipidesJour) g", value: $viewModel.lipidesJour, in: 0...300, step: 5)
                    Stepper("Entraînements / semaine : \(viewModel.entrainementsSemaine)", value: $viewModel.entrainementsSemaine, in: 0...14)
                    Stepper("Minutes / semaine : \(viewModel.minutesSemaine)", value: $viewModel.minutesSemaine, in: 0...1500, step: 15)
                }

                Section("Mon profil") {
                    TextField("Nom", text: $viewModel.nom)
                    TextField("Prénom", text: $viewModel.prenom)
                    TextField("Email", text: $viewModel.email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                    LabeledContent("Taille (cm)") {
                        TextField("-", text: $viewModel.taille)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Poids (kg)") {
                        TextField("-", text: $viewModel.poids)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    Picker("Objectif santé", selection: $viewModel.objectifSante) {
                        ForEach(viewModel.objectifsSante, id: \.self) { Text($0) }
                    }
                    Picker("Régime", selection: $viewModel.preferenceAlimentaire) {
                        ForEach(viewModel.preferences, id: \.self) { Text($0) }
                    }
                }

                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }
                if !viewModel.messageOk.isEmpty {
                    Text(viewModel.messageOk)
                        .foregroundStyle(.green)
                }

                Section {
                    Button("Enregistrer") {
                        Task { await viewModel.enregistrer() }
                    }
                    Button("Se déconnecter", role: .destructive) {
                        auth.deconnexion()
                    }
                }
            }
            .navigationTitle("Objectifs")
            .task {
                await viewModel.charger()
            }
        }
    }
}

#Preview {
    ObjectifsView()
        .environment(AuthViewModel())
}
