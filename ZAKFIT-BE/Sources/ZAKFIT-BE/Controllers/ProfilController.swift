import Fluent
import Vapor

struct ProfilController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let profil = routes.grouped("profil")
        profil.get(use: voir)
        profil.put(use: modifier)
    }

    // GET /profil
    @Sendable
    func voir(req: Request) async throws -> UserDTO {
        guard let user = try await User.find(try req.userId(), on: req.db) else {
            throw Abort(.notFound)
        }
        return user.toDTO()
    }

    // PUT /profil
    @Sendable
    func modifier(req: Request) async throws -> UserDTO {
        guard let user = try await User.find(try req.userId(), on: req.db) else {
            throw Abort(.notFound)
        }
        let data = try req.content.decode(ModifierProfilDTO.self)

        if let nom = data.nom { user.nom = nom }
        if let prenom = data.prenom { user.prenom = prenom }

        if let email = data.email?.lowercased(), email != user.email {
            let existe = try await User.query(on: req.db).filter(\.$email == email).first()
            if existe != nil {
                throw Abort(.conflict, reason: "Cet email est deja utilise")
            }
            user.email = email
        }

        if let motDePasse = data.motDePasse {
            if motDePasse.count < 8 {
                throw Abort(.badRequest, reason: "Le mot de passe doit faire 8 caracteres minimum")
            }
            user.motDePasse = try Bcrypt.hash(motDePasse)
        }

        if let taille = data.tailleCm { user.tailleCm = taille }
        if let poids = data.poidsKg { user.poidsKg = poids }
        if let objectif = data.objectifSante { user.objectifSante = objectif }
        if let preference = data.preferenceAlimentaire { user.preferenceAlimentaire = preference }

        try await user.save(on: req.db)
        return user.toDTO()
    }
}
