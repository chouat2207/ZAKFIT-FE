import Fluent
import Vapor

struct ObjectifController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let objectifs = routes.grouped("objectifs")
        objectifs.get(use: voir)
        objectifs.put(use: modifier)
    }

    // GET /objectifs
    @Sendable
    func voir(req: Request) async throws -> ObjectifDTO {
        try await Objectif.pour(userId: try req.userId(), on: req.db).toDTO()
    }

    // PUT /objectifs
    @Sendable
    func modifier(req: Request) async throws -> ObjectifDTO {
        let data = try req.content.decode(ObjectifDTO.self)
        if data.caloriesJour <= 0 || data.entrainementsSemaine < 0 || data.minutesSemaine < 0 {
            throw Abort(.badRequest, reason: "Valeurs pas valides")
        }

        let objectif = try await Objectif.pour(userId: try req.userId(), on: req.db)
        objectif.poidsCible = data.poidsCible
        objectif.caloriesJour = data.caloriesJour
        objectif.proteinesJour = data.proteinesJour
        objectif.glucidesJour = data.glucidesJour
        objectif.lipidesJour = data.lipidesJour
        objectif.entrainementsSemaine = data.entrainementsSemaine
        objectif.minutesSemaine = data.minutesSemaine
        try await objectif.save(on: req.db)
        return objectif.toDTO()
    }
}
