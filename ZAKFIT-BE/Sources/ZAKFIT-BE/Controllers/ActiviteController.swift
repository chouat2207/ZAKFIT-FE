import Fluent
import Vapor

struct ActiviteController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let activites = routes.grouped("activites")
        activites.get(use: liste)
        activites.post(use: creer)
        activites.delete(":id", use: supprimer)
    }

    // GET /activites?type=cardio&dureeMin=30&debut=...&fin=...&tri=asc
    @Sendable
    func liste(req: Request) async throws -> [ActiviteDTO] {
        let userId = try req.userId()
        let query = Activite.query(on: req.db).filter(\.$user.$id == userId)

        if let type = req.query[String.self, at: "type"] {
            query.filter(\.$type == type)
        }
        if let dureeMin = req.query[Int.self, at: "dureeMin"] {
            query.filter(\.$dureeMinutes >= dureeMin)
        }
        if let debut = req.query[Date.self, at: "debut"] {
            query.filter(\.$date >= debut)
        }
        if let fin = req.query[Date.self, at: "fin"] {
            query.filter(\.$date <= fin)
        }

        let tri = req.query[String.self, at: "tri"] ?? "desc"
        query.sort(\.$date, tri == "asc" ? .ascending : .descending)

        return try await query.all().map { $0.toDTO() }
    }

    // POST /activites
    @Sendable
    func creer(req: Request) async throws -> ActiviteDTO {
        let data = try req.content.decode(CreerActiviteDTO.self)
        if data.dureeMinutes <= 0 || data.dureeMinutes > 600 {
            throw Abort(.badRequest, reason: "La duree doit etre entre 1 et 600 minutes")
        }

        // si pas de calories, on fait une estimation
        let calories = data.caloriesBrulees ?? Activite.estimerCalories(type: data.type, dureeMinutes: data.dureeMinutes)

        let activite = Activite(
            userId: try req.userId(),
            type: data.type,
            dureeMinutes: data.dureeMinutes,
            caloriesBrulees: calories,
            date: data.date ?? Date()
        )
        try await activite.save(on: req.db)
        return activite.toDTO()
    }

    // DELETE /activites/:id
    @Sendable
    func supprimer(req: Request) async throws -> HTTPStatus {
        let userId = try req.userId()
        guard let activite = try await Activite.find(req.parameters.get("id"), on: req.db),
              activite.$user.id == userId
        else {
            throw Abort(.notFound)
        }
        try await activite.delete(on: req.db)
        return .noContent
    }
}
