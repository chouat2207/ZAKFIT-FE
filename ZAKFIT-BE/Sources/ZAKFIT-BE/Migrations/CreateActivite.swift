import Fluent

struct CreateActivite: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(Activite.schema)
            .id()
            .field("user_id", .uuid, .required, .references(User.schema, "id", onDelete: .cascade))
            .field("type", .string, .required)
            .field("duree_minutes", .int, .required)
            .field("calories_brulees", .int, .required)
            .field("date", .datetime, .required)
            .create()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(Activite.schema).delete()
    }
}
