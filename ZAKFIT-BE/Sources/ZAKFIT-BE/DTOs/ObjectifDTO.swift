import Fluent
import Vapor

struct ObjectifDTO: Content {
    var poidsCible: Double?
    var caloriesJour: Int
    var proteinesJour: Int
    var glucidesJour: Int
    var lipidesJour: Int
    var entrainementsSemaine: Int
    var minutesSemaine: Int
}

extension Objectif {
    func toDTO() -> ObjectifDTO {
        ObjectifDTO(
            poidsCible: poidsCible,
            caloriesJour: caloriesJour,
            proteinesJour: proteinesJour,
            glucidesJour: glucidesJour,
            lipidesJour: lipidesJour,
            entrainementsSemaine: entrainementsSemaine,
            minutesSemaine: minutesSemaine
        )
    }

    static func pour(userId: UUID, on db: any Database) async throws -> Objectif {
        if let objectif = try await Objectif.query(on: db).filter(\.$user.$id == userId).first() {
            return objectif
        }
        let objectif = Objectif(userId: userId)
        try await objectif.save(on: db)
        return objectif
    }
}
