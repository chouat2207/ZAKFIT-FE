import Fluent

struct CreateRepas: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Repas.schema)
            .id()
            .field("user_id", .uuid, .required, .references(User.schema, "id", onDelete: .cascade))
            .field("type", .string, .required)
            .field("date", .datetime, .required)
            .create()

        try await database.schema(RepasAliment.schema)
            .id()
            .field("repas_id", .uuid, .required, .references(Repas.schema, "id", onDelete: .cascade))
            .field("aliment_id", .uuid, .required, .references(Aliment.schema, "id"))
            .field("quantite", .double, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(RepasAliment.schema).delete()
        try await database.schema(Repas.schema).delete()
    }
}
