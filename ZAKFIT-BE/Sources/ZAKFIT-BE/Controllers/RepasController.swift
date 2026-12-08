import Fluent
import Vapor

struct RepasController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let repas = routes.grouped("repas")
        repas.get(use: liste)
        repas.post(use: creer)
        repas.delete(":id", use: supprimer)
    }

    // GET /repas?date=2026-12-08  (par defaut aujourd'hui)
    @Sendable
    func liste(req: Request) async throws -> JourneeRepasDTO {
        let userId = try req.userId()

        var jour = Date()
        if let texte = req.query[String.self, at: "date"] {
            let format = DateFormatter()
            format.dateFormat = "yyyy-MM-dd"
            guard let d = format.date(from: texte) else {
                throw Abort(.badRequest, reason: "Date au format yyyy-MM-dd")
            }
            jour = d
        }
        let debut = Calendar.current.startOfDay(for: jour)
        let fin = Calendar.current.date(byAdding: .day, value: 1, to: debut)!

        let query = Repas.query(on: req.db)
            .filter(\.$user.$id == userId)
            .filter(\.$date >= debut)
            .filter(\.$date < fin)
            .with(\.$lignes) { $0.with(\.$aliment) }
            .sort(\.$date)

        if let type = req.query[String.self, at: "type"] {
            query.filter(\.$type == type)
        }

        let liste = try await query.all().map { $0.toDTO() }

        var total = NutritionDTO()
        for r in liste {
            total.ajouter(r.total)
        }
        return JourneeRepasDTO(repas: liste, total: total)
    }

    // POST /repas
    @Sendable
    func creer(req: Request) async throws -> RepasDTO {
        let data = try req.content.decode(CreerRepasDTO.self)
        if data.aliments.isEmpty {
            throw Abort(.badRequest, reason: "Ajoute au moins un aliment")
        }
        for ligne in data.aliments where ligne.quantite <= 0 {
            throw Abort(.badRequest, reason: "La quantite doit etre positive")
        }

        let repas = Repas(userId: try req.userId(), type: data.type, date: data.date ?? Date())
        try await repas.save(on: req.db)

        for ligne in data.aliments {
            guard try await Aliment.find(ligne.alimentId, on: req.db) != nil else {
                throw Abort(.badRequest, reason: "Aliment introuvable")
            }
            let repasAliment = RepasAliment(repasId: try repas.requireID(), alimentId: ligne.alimentId, quantite: ligne.quantite)
            try await repasAliment.save(on: req.db)
        }

        // on recharge le repas avec ses aliments pour calculer le total
        guard let complet = try await Repas.query(on: req.db)
            .filter(\.$id == repas.requireID())
            .with(\.$lignes, { $0.with(\.$aliment) })
            .first()
        else {
            throw Abort(.internalServerError)
        }
        return complet.toDTO()
    }

    // DELETE /repas/:id
    @Sendable
    func supprimer(req: Request) async throws -> HTTPStatus {
        let userId = try req.userId()
        guard let repas = try await Repas.find(req.parameters.get("id"), on: req.db),
              repas.$user.id == userId
        else {
            throw Abort(.notFound)
        }
        try await repas.delete(on: req.db)
        return .noContent
    }
}
