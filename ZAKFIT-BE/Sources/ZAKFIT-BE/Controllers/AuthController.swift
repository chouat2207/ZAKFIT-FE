import Fluent
import Vapor

struct AuthController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let auth = routes.grouped("auth")
        auth.post("inscription", use: inscription)
        auth.post("connexion", use: connexion)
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

    // POST /auth/connexion
    @Sendable
    func connexion(req: Request) async throws -> TokenDTO {
        let data = try req.content.decode(ConnexionDTO.self)

        guard let user = try await User.query(on: req.db)
            .filter(\.$email == data.email.lowercased())
            .first()
        else {
            throw Abort(.unauthorized, reason: "Email ou mot de passe incorrect")
        }

        guard try Bcrypt.verify(data.motDePasse, created: user.motDePasse) else {
            throw Abort(.unauthorized, reason: "Email ou mot de passe incorrect")
        }

        let payload = UserPayload(userId: try user.requireID())
        let token = try await req.jwt.sign(payload)
        return TokenDTO(token: token, user: user.toDTO())
    }
}
