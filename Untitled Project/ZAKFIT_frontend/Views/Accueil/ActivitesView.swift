import SwiftUI

struct ActivitesView: View {
    @State private var viewModel = ActivitesViewModel()
    @State private var afficherAjout = false

    var body: some View {
        NavigationStack {
            List {
                Section("Filtres") {
                    Picker("Type", selection: $viewModel.filtreType) {
                        Text("Tous").tag(TypeActivite?.none)
                        ForEach(TypeActivite.allCases, id: \.self) { type in
                            Text(type.titre).tag(TypeActivite?.some(type))
                        }
                    }
                    Stepper("Durée min : \(viewModel.dureeMin) min", value: $viewModel.dureeMin, in: 0...180, step: 15)
                    Toggle("Plus anciennes d'abord", isOn: $viewModel.triCroissant)
                }

                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }

                Section("Historique") {
                    if viewModel.activites.isEmpty {
                        Text("Aucune activité pour le moment")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(viewModel.activites) { activite in
                        ActiviteRow(activite: activite)
                    }
                    .onDelete { index in
                        for i in index {
                            let activite = viewModel.activites[i]
                            Task { await viewModel.supprimer(activite) }
                        }
                    }
                }
            }
            .navigationTitle("Mes activités")
            .toolbar {
                Button {
                    afficherAjout = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $afficherAjout) {
                AjoutActiviteView(viewModel: viewModel)
            }
            .task(id: "\(String(describing: viewModel.filtreType))-\(viewModel.dureeMin)-\(viewModel.triCroissant)") {
                await viewModel.charger()
            }
            .refreshable {
                await viewModel.charger()
            }
        }
    }
}

struct ActiviteRow: View {
    var activite: Activite

    var type: TypeActivite? {
        TypeActivite(rawValue: activite.type)
    }

    var body: some View {
        HStack {
            Image(systemName: type?.icone ?? "figure.mixed.cardio")
                .foregroundStyle(.orange)
                .frame(width: 30)
            VStack(alignment: .leading) {
                Text(type?.titre ?? activite.type)
                    .bold()
                Text(activite.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("\(activite.dureeMinutes) min")
                Text("\(activite.caloriesBrulees) kcal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct AjoutActiviteView: View {
    var viewModel: ActivitesViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var type: TypeActivite = .cardio
    @State private var duree = 30
    @State private var calories = ""
    @State private var date = Date()

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type d'activité", selection: $type) {
                    ForEach(TypeActivite.allCases, id: \.self) { type in
                        Label(type.titre, systemImage: type.icone).tag(type)
                    }
                }
                Stepper("Durée : \(duree) min", value: $duree, in: 5...600, step: 5)
                TextField("Calories brûlées (optionnel)", text: $calories)
                    .keyboardType(.numberPad)
                DatePicker("Date", selection: $date)

                Text("Si tu laisses les calories vides, elles sont calculées automatiquement.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Nouvelle activité")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter") {
                        Task {
                            let ok = await viewModel.ajouter(type: type, duree: duree, calories: Int(calories), date: date)
                            if ok { dismiss() }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    ActivitesView()
}
