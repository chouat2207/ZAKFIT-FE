import Fluent
import Vapor

struct ActiviteController: RouteCollection {
    func boot(routes: any RoutesBuilder) throws {
        let activites = routes.grouped("activites")
        activites.get(use: liste)
        activites.get("historique", use: historique)
        activites.post(use: creer)
        activites.delete(":id", use: supprimer)
    }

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
        if let debut = try req.dateDuJour("debut") {
            query.filter(\.$date >= debut)
        }
        if let fin = try req.dateDuJour("fin") {
            let lendemain = Calendrier.semaine.date(byAdding: .day, value: 1, to: fin)!
            query.filter(\.$date < lendemain)
        }

        let ordre: DatabaseQuery.Sort.Direction = req.query[String.self, at: "tri"] == "asc" ? .ascending : .descending
        switch req.query[String.self, at: "triPar"] {
        case "duree":
            query.sort(\.$dureeMinutes, ordre)
        case "type":
            query.sort(\.$type, ordre)
        default:
            break
        }
        query.sort(\.$date, ordre)

        return try await query.all().map { $0.toDTO() }
    }


    @Sendable
    func historique(req: Request) async throws -> HistoriqueActivitesDTO {
        let userId = try req.userId()
        let periode = req.query[String.self, at: "periode"] ?? "semaine"
        let reference = try req.dateDuJour("date") ?? Date()

        let calendrier = Calendrier.semaine
        let composant: Calendar.Component
        switch periode {
        case "semaine": composant = .weekOfYear
        case "mois": composant = .month
        default: throw Abort(.badRequest, reason: "La periode doit etre semaine ou mois")
        }
        guard let intervalle = calendrier.dateInterval(of: composant, for: reference) else {
            throw Abort(.badRequest)
        }

        let activites = try await Activite.query(on: req.db)
            .filter(\.$user.$id == userId)
            .filter(\.$date >= intervalle.start)
            .filter(\.$date < intervalle.end)
            .sort(\.$date)
            .all()

        var jours: [JourActivitesDTO] = []
        var jour = intervalle.start
        while jour < intervalle.end {
            let lendemain = calendrier.date(byAdding: .day, value: 1, to: jour)!
            let duJour = activites.filter { $0.date >= jour && $0.date < lendemain }
            jours.append(JourActivitesDTO(
                jour: jour,
                minutes: duJour.reduce(0) { $0 + $1.dureeMinutes },
                calories: duJour.reduce(0) { $0 + $1.caloriesBrulees },
                activites: duJour.map { $0.toDTO() }
            ))
            jour = lendemain
        }

        return HistoriqueActivitesDTO(
            periode: periode,
            debut: intervalle.start,
            fin: calendrier.date(byAdding: .day, value: -1, to: intervalle.end)!,
            nombreSeances: activites.count,
            totalMinutes: activites.reduce(0) { $0 + $1.dureeMinutes },
            totalCalories: activites.reduce(0) { $0 + $1.caloriesBrulees },
            jours: jours
        )
    }

    @Sendable
    func creer(req: Request) async throws -> ActiviteDTO {
        let data = try req.content.decode(CreerActiviteDTO.self)
        if data.dureeMinutes <= 0 || data.dureeMinutes > 600 {
            throw Abort(.badRequest, reason: "La duree doit etre entre 1 et 600 minutes")
        }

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
