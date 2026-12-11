import SwiftUI

struct ActivitesView: View {
    @State private var viewModel = ActivitesViewModel()
    @State private var afficherAjout = false

    var body: some View {
        NavigationStack {
            List {
                Section("Période") {
                    Picker("Période", selection: $viewModel.periode) {
                        ForEach(PeriodeFiltre.allCases, id: \.self) { periode in
                            Text(periode.titre).tag(periode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())

                    switch viewModel.periode {
                    case .semaine, .mois:
                        SelecteurPeriode(titre: viewModel.titrePeriode) { valeur in
                            viewModel.changerPeriode(de: valeur)
                        }
                    case .dates:
                        DatePicker("Du", selection: $viewModel.debutPerso, in: ...viewModel.finPerso, displayedComponents: .date)
                        DatePicker("Au", selection: $viewModel.finPerso, in: viewModel.debutPerso..., displayedComponents: .date)
                    case .tout:
                        EmptyView()
                    }
                }

                Section("Filtres") {
                    Picker("Type", selection: $viewModel.filtreType) {
                        Text("Tous").tag(TypeActivite?.none)
                        ForEach(TypeActivite.allCases, id: \.self) { type in
                            Text(type.titre).tag(TypeActivite?.some(type))
                        }
                    }
                    Stepper("Durée min : \(viewModel.dureeMin) min", value: $viewModel.dureeMin, in: 0...180, step: 15)
                    Picker("Trier par", selection: $viewModel.triPar) {
                        ForEach(TriActivite.allCases, id: \.self) { tri in
                            Text(tri.titre).tag(tri)
                        }
                    }
                    Toggle("Ordre croissant", isOn: $viewModel.triCroissant)
                }

                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }

                Section {
                    if viewModel.activites.isEmpty {
                        Text(viewModel.periode == .tout ? "Aucune activité pour le moment" : "Aucune activité sur cette période")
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
                } header: {
                    Text("Historique")
                } footer: {
                    if !viewModel.activites.isEmpty {
                        Text("Glisse une séance vers la gauche pour la supprimer.")
                    }
                }
            }
            .navigationTitle("Mes activités")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        HistoriqueView()
                    } label: {
                        Label("Historique", systemImage: "calendar")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        afficherAjout = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $afficherAjout) {
                AjoutActiviteView(viewModel: viewModel)
            }
            .task(id: viewModel.cleFiltres) {
                await viewModel.charger()
            }
            .refreshable {
                await viewModel.charger()
            }
        }
    }
}

struct SelecteurPeriode: View {
    var titre: String
    var changer: (Int) -> Void

    var body: some View {
        HStack {
            Button {
                changer(-1)
            } label: {
                Image(systemName: "chevron.left")
                    .padding(8)
            }
            Spacer()
            Text(titre)
                .font(.headline)
            Spacer()
            Button {
                changer(1)
            } label: {
                Image(systemName: "chevron.right")
                    .padding(8)
            }
        }
        .buttonStyle(.borderless)
    }
}

struct ChiffreCle: View {
    var valeur: String
    var legende: String
    var couleur: Color = .primary

    var body: some View {
        VStack(spacing: 2) {
            Text(valeur)
                .font(.title3)
                .bold()
                .foregroundStyle(couleur)
            Text(legende)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ActiviteRow: View {
    var activite: Activite

    var type: TypeActivite? {
        TypeActivite(rawValue: activite.type)
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type?.icone ?? "figure.mixed.cardio")
                .font(.body.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(type?.couleur ?? .gray, in: RoundedRectangle(cornerRadius: 9))
            VStack(alignment: .leading, spacing: 2) {
                Text(type?.titre ?? activite.type)
                    .font(.headline)
                Text(activite.date.formatted(.dateTime.day().month(.abbreviated).hour().minute()))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(activite.dureeMinutes) min")
                    .font(.headline)
                Label("\(activite.caloriesBrulees) kcal", systemImage: "flame")
                    .font(.subheadline)
                    .foregroundStyle(.green)
            }
        }
        .padding(.vertical, 2)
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
