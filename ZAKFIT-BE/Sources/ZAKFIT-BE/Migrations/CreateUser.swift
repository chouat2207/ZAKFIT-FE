import Fluent

struct CreateUser: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(User.schema)
            .id()
            .field("nom", .string, .required)
            .field("prenom", .string, .required)
            .field("email", .string, .required)
            .field("mot_de_passe", .string, .required)
            .field("taille_cm", .int)
            .field("poids_kg", .double)
            .field("objectif_sante", .string)
            .field("preference_alimentaire", .string)
            .field("date_creation", .datetime)
            .unique(on: "email")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(User.schema).delete()
    }
}
