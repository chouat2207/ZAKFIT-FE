import SwiftUI

struct RepasView: View {
    @State private var viewModel = RepasViewModel()
    @State private var afficherAjout = false

    var body: some View {
        NavigationStack {
            List {
                DatePicker("Jour", selection: $viewModel.jour, displayedComponents: .date)

                if let total = viewModel.journee?.total {
                    Section("Total de la journée") {
                        Text("\(Int(total.calories)) kcal")
                            .font(.title2)
                            .bold()
                            .foregroundStyle(.orange)
                        Text("Protéines \(Int(total.proteines)) g · Glucides \(Int(total.glucides)) g · Lipides \(Int(total.lipides)) g")
                            .font(.footnote)
                    }
                }

                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }

                ForEach(TypeRepas.allCases, id: \.self) { type in
                    Section(type.titre) {
                        let liste = viewModel.repas(du: type)
                        if liste.isEmpty {
                            Text("Aucun repas")
                                .foregroundStyle(.secondary)
                        }
                        ForEach(liste) { repas in
                            RepasRow(repas: repas)
                                .swipeActions {
                                    Button("Supprimer", role: .destructive) {
                                        Task { await viewModel.supprimer(repas) }
                                    }
                                }
                        }
                    }
                }
            }
            .navigationTitle("Mes repas")
            .toolbar {
                Button {
                    afficherAjout = true
                } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $afficherAjout) {
                AjoutRepasView(viewModel: viewModel)
            }
            .task(id: viewModel.jour) {
                await viewModel.charger()
            }
            .refreshable {
                await viewModel.charger()
            }
        }
    }
}

struct RepasRow: View {
    var repas: Repas

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(repas.aliments, id: \.nom) { aliment in
                HStack {
                    Text(aliment.nom)
                    Text("\(Int(aliment.quantite)) g")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(aliment.nutrition.calories)) kcal")
                        .font(.caption)
                }
            }
            Text("Total : \(Int(repas.total.calories)) kcal")
                .bold()
        }
    }
}

struct AjoutRepasView: View {
    var viewModel: RepasViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var type: TypeRepas = .dejeuner
    @State private var recherche = ""
    @State private var choisis: [AlimentChoisi] = []
    @State private var afficherNouvelAliment = false

    var totalCalories: Double {
        choisis.reduce(0) { $0 + $1.calories }
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type de repas", selection: $type) {
                    ForEach(TypeRepas.allCases, id: \.self) { type in
                        Text(type.titre).tag(type)
                    }
                }

                Section("Aliments choisis (\(Int(totalCalories)) kcal)") {
                    if choisis.isEmpty {
                        Text("Choisis des aliments plus bas")
                            .foregroundStyle(.secondary)
                    }
                    ForEach($choisis) { $choisi in
                        HStack {
                            Text(choisi.aliment.nom)
                            Spacer()
                            TextField("g", value: $choisi.quantite, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 60)
                            Text("g")
                        }
                    }
                    .onDelete { choisis.remove(atOffsets: $0) }
                }

                Section("Chercher un aliment") {
                    TextField("Ex : poulet", text: $recherche)
                    ForEach(viewModel.aliments) { aliment in
                        Button {
                            choisis.append(AlimentChoisi(aliment: aliment, quantite: 100))
                        } label: {
                            HStack {
                                Text(aliment.nom)
                                Spacer()
                                Text("\(Int(aliment.calories)) kcal / 100 g")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    Button("Aliment introuvable ? En créer un") {
                        afficherNouvelAliment = true
                    }
                }

                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Nouveau repas")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter") {
                        Task {
                            let ok = await viewModel.ajouterRepas(type: type, choisis: choisis)
                            if ok { dismiss() }
                        }
                    }
                }
            }
            .task(id: recherche) {
                await viewModel.chercherAliments(recherche)
            }
            .sheet(isPresented: $afficherNouvelAliment) {
                NouvelAlimentView(viewModel: viewModel) { aliment in
                    choisis.append(AlimentChoisi(aliment: aliment, quantite: 100))
                }
            }
        }
    }
}

struct NouvelAlimentView: View {
    var viewModel: RepasViewModel
    var quandCree: (Aliment) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var nom = ""
    @State private var calories = 0.0
    @State private var proteines = 0.0
    @State private var glucides = 0.0
    @State private var lipides = 0.0

    var body: some View {
        NavigationStack {
            Form {
                TextField("Nom", text: $nom)
                Section("Pour 100 g") {
                    LabeledContent("Calories") {
                        TextField("kcal", value: $calories, format: .number).keyboardType(.decimalPad)
                    }
                    LabeledContent("Protéines") {
                        TextField("g", value: $proteines, format: .number).keyboardType(.decimalPad)
                    }
                    LabeledContent("Glucides") {
                        TextField("g", value: $glucides, format: .number).keyboardType(.decimalPad)
                    }
                    LabeledContent("Lipides") {
                        TextField("g", value: $lipides, format: .number).keyboardType(.decimalPad)
                    }
                }
            }
            .navigationTitle("Nouvel aliment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Créer") {
                        Task {
                            if let aliment = await viewModel.creerAliment(nom: nom, calories: calories, proteines: proteines, glucides: glucides, lipides: lipides) {
                                quandCree(aliment)
                                dismiss()
                            }
                        }
                    }
                    .disabled(nom.isEmpty)
                }
            }
        }
    }
}

#Preview {
    RepasView()
}
