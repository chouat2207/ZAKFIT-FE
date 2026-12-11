import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "ZAKFIT API marche !"
    }

    // routes publiques
    try app.register(collection: AuthController())

    // routes protegees par le token JWT
    let protege = app.grouped(UserPayload.authenticator(), UserPayload.guardMiddleware(), VerifierUtilisateurMiddleware())
    try protege.register(collection: ProfilController())
    try protege.register(collection: ActiviteController())
    try protege.register(collection: AlimentController())
    try protege.register(collection: RepasController())
    try protege.register(collection: ObjectifController())
    try protege.register(collection: TableauDeBordController())
}
