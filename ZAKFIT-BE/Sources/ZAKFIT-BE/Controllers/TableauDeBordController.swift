import Fluent
import SQLKit
import Vapor

struct TableauDeBordController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        routes.get("tableau-de-bord", use: voir)
    }

    // une ligne du resultat SQL
    struct LigneJour: Decodable {
        var jour: String
        var total: Double?
    }

    // GET /tableau-de-bord
    @Sendable
    func voir(req: Request) async throws -> TableauDeBordDTO {
        let userId = try req.userId()
        let objectif = try await Objectif.pour(userId: userId, on: req.db)

        let calendrier = Calendar.current
        let aujourdhui = calendrier.startOfDay(for: Date())
        let demain = calendrier.date(byAdding: .day, value: 1, to: aujourdhui)!
        let ilYa7Jours = calendrier.date(byAdding: .day, value: -6, to: aujourdhui)!

        // les repas d'aujourd'hui
        let repas = try await Repas.query(on: req.db)
            .filter(\.$user.$id == userId)
            .filter(\.$date >= aujourdhui)
            .filter(\.$date < demain)
            .with(\.$lignes) { $0.with(\.$aliment) }
            .all()
        var nutrition = NutritionDTO()
        for r in repas {
            nutrition.ajouter(r.toDTO().total)
        }

        // les activites de la semaine
        let activitesSemaine = try await Activite.query(on: req.db)
            .filter(\.$user.$id == userId)
            .filter(\.$date >= ilYa7Jours)
            .all()
        let bruleesAujourdhui = activitesSemaine
            .filter { $0.date >= aujourdhui }
            .reduce(0) { $0 + $1.caloriesBrulees }
        let minutesSemaine = activitesSemaine.reduce(0) { $0 + $1.dureeMinutes }

        // requetes SQL en dur pour le graphique des 7 derniers jours
        guard let sql = req.db as? any SQLDatabase else {
            throw Abort(.internalServerError)
        }
        let brulees = try await sql.raw("""
            SELECT DATE_FORMAT(date, '%Y-%m-%d') AS jour, SUM(calories_brulees) AS total
            FROM activites
            WHERE user_id = \(bind: userId) AND date >= \(bind: ilYa7Jours)
            GROUP BY jour
            """).all(decoding: LigneJour.self)

        let consommees = try await sql.raw("""
            SELECT DATE_FORMAT(r.date, '%Y-%m-%d') AS jour, SUM(a.calories * ra.quantite / 100) AS total
            FROM repas r
            JOIN repas_aliments ra ON ra.repas_id = r.id
            JOIN aliments a ON a.id = ra.aliment_id
            WHERE r.user_id = \(bind: userId) AND r.date >= \(bind: ilYa7Jours)
            GROUP BY jour
            """).all(decoding: LigneJour.self)

        let format = DateFormatter()
        format.dateFormat = "yyyy-MM-dd"
        var jours: [JourCaloriesDTO] = []
        for i in 0..<7 {
            let date = calendrier.date(byAdding: .day, value: i, to: ilYa7Jours)!
            let cle = format.string(from: date)
            jours.append(JourCaloriesDTO(
                jour: cle,
                consommees: consommees.first { $0.jour == cle }?.total ?? 0,
                brulees: brulees.first { $0.jour == cle }?.total ?? 0
            ))
        }

        // petits messages de motivation
        var messages: [String] = []
        let reste = Double(objectif.caloriesJour) - nutrition.calories
        if reste < 0 {
            messages.append("Vous avez dépassé votre objectif de calories de \(Int(-reste)) kcal aujourd'hui.")
        } else if nutrition.calories > 0 {
            messages.append("Il vous reste \(Int(reste)) kcal pour aujourd'hui.")
        }
        if activitesSemaine.count >= objectif.entrainementsSemaine {
            messages.append("Bravo ! Objectif d'entraînements de la semaine atteint.")
        } else {
            let manque = objectif.entrainementsSemaine - activitesSemaine.count
            messages.append("Encore \(manque) entraînement(s) pour atteindre votre objectif de la semaine.")
        }

        return TableauDeBordDTO(
            caloriesConsommeesAujourdhui: nutrition.calories,
            caloriesBruleesAujourdhui: Double(bruleesAujourdhui),
            nutritionAujourdhui: nutrition,
            entrainementsSemaine: activitesSemaine.count,
            minutesSemaine: minutesSemaine,
            objectif: objectif.toDTO(),
            septDerniersJours: jours,
            messages: messages
        )
    }
}
