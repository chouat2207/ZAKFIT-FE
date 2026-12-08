import Fluent
import FluentMySQLDriver
import Vapor

func configure(_ app: Application) async throws {
    // connexion a la base MySQL (XAMPP en local)
    app.databases.use(.mysql(
        hostname: Environment.get("DATABASE_HOST") ?? "localhost",
        port: Environment.get("DATABASE_PORT").flatMap(Int.init(_:)) ?? 3306,
        username: Environment.get("DATABASE_USERNAME") ?? "root",
        password: Environment.get("DATABASE_PASSWORD") ?? "",
        database: Environment.get("DATABASE_NAME") ?? "zakfit",
        tlsConfiguration: nil
    ), as: .mysql)

    // les migrations
    app.migrations.add(CreateUser())

    // les routes
    try routes(app)
}
