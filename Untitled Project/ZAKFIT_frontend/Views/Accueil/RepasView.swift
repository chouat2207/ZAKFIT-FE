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
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text("\(Int(total.calories))")
                                    .font(.largeTitle)
                                    .bold()
                                    .foregroundStyle(.orange)
                                Text("kcal")
                                    .foregroundStyle(.secondary)
                            }
                            HStack {
                                MacroTotal(nom: "Protéines", valeur: total.proteines, couleur: .pink)
                                MacroTotal(nom: "Glucides", valeur: total.glucides, couleur: .blue)
                                MacroTotal(nom: "Lipides", valeur: total.lipides, couleur: .yellow)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }

                ForEach(TypeRepas.allCases, id: \.self) { type in
                    let liste = viewModel.repas(du: type)
                    Section {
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
                    } header: {
                        HStack {
                            Text(type.titre)
                            Spacer()
                            if !liste.isEmpty {
                                Text("\(Int(liste.reduce(0.0) { $0 + $1.total.calories })) kcal")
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

struct MacroTotal: View {
    var nom: String
    var valeur: Double
    var couleur: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(nom)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(Int(valeur)) g")
                .font(.headline)
            Capsule()
                .fill(couleur)
                .frame(height: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct RepasRow: View {
    var repas: Repas

    var body: some View {
        VStack(spacing: 8) {
            ForEach(repas.aliments, id: \.nom) { aliment in
                HStack {
                    Text(aliment.nom)
                    Spacer()
                    Text("\(Int(aliment.quantite)) g")
                        .foregroundStyle(.secondary)
                    Text("\(Int(aliment.nutrition.calories)) kcal")
                        .foregroundStyle(.orange)
                        .frame(minWidth: 70, alignment: .trailing)
                }
            }
        }
        .padding(.vertical, 2)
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


    func choisir(_ aliment: Aliment) {
        choisis.append(AlimentChoisi(aliment: aliment, quantite: 100))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Type de repas") {
                    Picker("Type de repas", selection: $type) {
                        ForEach(TypeRepas.allCases, id: \.self) { type in
                            Text(type.titreCourt).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                Section("Aliments choisis") {
                    if choisis.isEmpty {
                        Text("Cherche un aliment plus bas et appuie sur +")
                            .foregroundStyle(.secondary)
                    }
                    ForEach($choisis) { $choisi in
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(choisi.aliment.nom)
                                Text("\(Int(choisi.aliment.calories)) kcal / 100 g")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            HStack(spacing: 2) {
                                TextField("0", value: $choisi.quantite, format: .number)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 44)
                                Text("g")
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 8))
                            Text("\(Int(choisi.calories)) kcal")
                                .foregroundStyle(.orange)
                                .bold()
                                .frame(minWidth: 70, alignment: .trailing)
                        }
                    }
                    .onDelete { choisis.remove(atOffsets: $0) }

                    if !choisis.isEmpty {
                        HStack {
                            Text("Total")
                                .bold()
                            Spacer()
                            Text("\(Int(totalCalories)) kcal")
                                .font(.title3)
                                .bold()
                                .foregroundStyle(.orange)
                        }
                    }
                }

                Section {
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.secondary)
                        TextField("Chercher un aliment (ex : poulet)", text: $recherche)
                            .autocorrectionDisabled()
                    }

                    ForEach(viewModel.aliments) { aliment in
                        Button {
                            choisir(aliment)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(aliment.nom)
                                        .foregroundStyle(.primary)
                                    Text("\(Int(aliment.calories)) kcal · P \(aliment.proteines.formatted()) · G \(aliment.glucides.formatted()) · L \(aliment.lipides.formatted()) g")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                } header: {
                    Text("Chercher un aliment")
                } footer: {
                    Button("Aliment introuvable ? Créer un aliment") {
                        afficherNouvelAliment = true
                    }
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                }

                if !viewModel.messageErreur.isEmpty {
                    Text(viewModel.messageErreur)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Nouveau repas")
            .navigationBarTitleDisplayMode(.inline)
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
                    .bold()
                    .disabled(choisis.isEmpty)
                }
            }
            .task(id: recherche) {
                await viewModel.chercherAliments(recherche)
            }
            .sheet(isPresented: $afficherNouvelAliment) {
                NouvelAlimentView(viewModel: viewModel) { aliment in
                    choisir(aliment)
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
