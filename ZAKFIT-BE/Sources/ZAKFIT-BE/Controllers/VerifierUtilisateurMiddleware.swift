import Fluent
import Vapor

// verifie que l'utilisateur du token existe encore dans la base
// (par exemple si la base a ete reimportee, l'ancien token n'est plus bon)
struct VerifierUtilisateurMiddleware: AsyncMiddleware {
    func respond(to request: Request, chainingTo next: AsyncResponder) async throws -> Response {
        let userId = try request.userId()
        guard try await User.find(userId, on: request.db) != nil else {
            throw Abort(.unauthorized, reason: "Utilisateur introuvable, reconnecte-toi")
        }
        return try await next.respond(to: request)
    }
}
