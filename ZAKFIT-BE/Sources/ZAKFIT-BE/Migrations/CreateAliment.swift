import Fluent

struct CreateAliment: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Aliment.schema)
            .id()
            .field("nom", .string, .required)
            .field("calories", .double, .required)
            .field("proteines", .double, .required)
            .field("glucides", .double, .required)
            .field("lipides", .double, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Aliment.schema).delete()
    }
}

// quelques aliments de base (valeurs pour 100 g)
struct AjouterAlimentsDeBase: AsyncMigration {
    func prepare(on database: any Database) async throws {
        let aliments = [
            Aliment(nom: "Poulet rôti", calories: 165, proteines: 31, glucides: 0, lipides: 3.6),
            Aliment(nom: "Riz blanc cuit", calories: 130, proteines: 2.7, glucides: 28, lipides: 0.3),
            Aliment(nom: "Pâtes cuites", calories: 158, proteines: 5.8, glucides: 31, lipides: 0.9),
            Aliment(nom: "Oeuf", calories: 155, proteines: 13, glucides: 1.1, lipides: 11),
            Aliment(nom: "Pain", calories: 265, proteines: 9, glucides: 49, lipides: 3.2),
            Aliment(nom: "Pomme", calories: 52, proteines: 0.3, glucides: 14, lipides: 0.2),
            Aliment(nom: "Banane", calories: 89, proteines: 1.1, glucides: 23, lipides: 0.3),
            Aliment(nom: "Lait demi-écrémé", calories: 46, proteines: 3.3, glucides: 4.8, lipides: 1.6),
            Aliment(nom: "Yaourt nature", calories: 61, proteines: 3.5, glucides: 4.7, lipides: 3.3),
            Aliment(nom: "Saumon", calories: 208, proteines: 20, glucides: 0, lipides: 13),
            Aliment(nom: "Brocoli", calories: 34, proteines: 2.8, glucides: 7, lipides: 0.4),
            Aliment(nom: "Carotte", calories: 41, proteines: 0.9, glucides: 10, lipides: 0.2),
            Aliment(nom: "Avocat", calories: 160, proteines: 2, glucides: 9, lipides: 15),
            Aliment(nom: "Flocons d'avoine", calories: 389, proteines: 17, glucides: 66, lipides: 7),
            Aliment(nom: "Amandes", calories: 579, proteines: 21, glucides: 22, lipides: 50),
        ]
        for aliment in aliments {
            try await aliment.save(on: database)
        }
    }

    func revert(on database: any Database) async throws {
        try await Aliment.query(on: database).delete()
    }
}
