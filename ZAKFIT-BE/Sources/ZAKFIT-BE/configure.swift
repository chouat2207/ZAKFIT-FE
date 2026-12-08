import Fluent
import FluentMySQLDriver
import JWT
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

    // CORS pour que l'appli puisse parler a l'API
    let cors = CORSMiddleware(configuration: .init(
        allowedOrigin: .all,
        allowedMethods: [.GET, .POST, .PUT, .DELETE, .OPTIONS],
        allowedHeaders: [.accept, .authorization, .contentType, .origin]
    ))
    app.middleware.use(cors, at: .beginning)

    // la cle secrete pour signer les tokens JWT
    let secret = Environment.get("JWT_SECRET") ?? "cle_secrete_zakfit_pour_le_dev_123456"
    await app.jwt.keys.add(hmac: HMACKey(from: secret), digestAlgorithm: .sha256)

    // les migrations
    app.migrations.add(CreateUser())
    app.migrations.add(CreateActivite())
    app.migrations.add(CreateAliment())
    app.migrations.add(AjouterAlimentsDeBase())
    app.migrations.add(CreateRepas())
    app.migrations.add(CreateObjectif())

    // les routes
    try routes(app)
}
