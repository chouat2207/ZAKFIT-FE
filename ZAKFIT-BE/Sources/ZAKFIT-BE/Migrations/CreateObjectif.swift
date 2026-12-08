import Fluent

struct CreateObjectif: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Objectif.schema)
            .id()
            .field("user_id", .uuid, .required, .references(User.schema, "id", onDelete: .cascade))
            .field("poids_cible", .double)
            .field("calories_jour", .int, .required)
            .field("proteines_jour", .int, .required)
            .field("glucides_jour", .int, .required)
            .field("lipides_jour", .int, .required)
            .field("entrainements_semaine", .int, .required)
            .field("minutes_semaine", .int, .required)
            .unique(on: "user_id")
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Objectif.schema).delete()
    }
}
