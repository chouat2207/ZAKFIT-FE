import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "ZAKFIT API marche !"
    }

    try app.register(collection: AuthController())
}
