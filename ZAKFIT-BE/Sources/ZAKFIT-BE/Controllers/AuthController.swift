import Fluent
import Vapor

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let auth = routes.grouped("auth")
        auth.post("inscription", use: inscription)
    }

    // POST /auth/inscription
    @Sendable
    func inscription(req: Request) async throws -> UserDTO {
        try InscriptionDTO.validate(content: req)
        let data = try req.content.decode(InscriptionDTO.self)
        let email = data.email.lowercased()

        // verifier que l'email n'existe pas deja
        let existe = try await User.query(on: req.db)
            .filter(\.$email == email)
            .first()
        if existe != nil {
            throw Abort(.conflict, reason: "Cet email est deja utilise")
        }

        // on hache le mot de passe avec bcrypt
        let hash = try Bcrypt.hash(data.motDePasse)
        let user = User(nom: data.nom, prenom: data.prenom, email: email, motDePasse: hash)
        try await user.save(on: req.db)
        return user.toDTO()
    }
}
