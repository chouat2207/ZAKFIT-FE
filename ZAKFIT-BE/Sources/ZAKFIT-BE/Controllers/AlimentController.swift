import Fluent
import Vapor

struct AlimentController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let aliments = routes.grouped("aliments")
        aliments.get(use: liste)
        aliments.post(use: creer)
    }

    // GET /aliments?recherche=pou
    @Sendable
    func liste(req: Request) async throws -> [Aliment] {
        let query = Aliment.query(on: req.db).sort(\.$nom)
        if let recherche = req.query[String.self, at: "recherche"], !recherche.isEmpty {
            query.filter(\.$nom ~~ recherche)
        }
        return try await query.all()
    }

    // POST /aliments (aliment personnalise)
    @Sendable
    func creer(req: Request) async throws -> Aliment {
        let aliment = try req.content.decode(Aliment.self)
        if aliment.calories < 0 || aliment.proteines < 0 || aliment.glucides < 0 || aliment.lipides < 0 {
            throw Abort(.badRequest, reason: "Les valeurs ne peuvent pas etre negatives")
        }
        aliment.id = nil
        try await aliment.save(on: req.db)
        return aliment
    }
}
