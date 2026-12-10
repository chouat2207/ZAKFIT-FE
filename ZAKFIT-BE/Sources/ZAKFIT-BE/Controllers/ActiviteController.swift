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

    // GET /activites?type=cardio&dureeMin=30&debut=2026-12-01&fin=2026-12-07&tri=asc&triPar=date
    // debut et fin sont au format yyyy-MM-dd, la date de fin est incluse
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
            // on prend toute la journee de fin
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

    // GET /activites/historique?periode=semaine&date=2026-12-10
    // renvoie le resume de la semaine (ou du mois) qui contient la date, jour par jour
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

        // un element par jour de la periode, meme s'il n'y a pas d'activite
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

        // regroupement par semaine (utile pour la vue du mois)
        var semaines: [SemaineActivitesDTO] = []
        for j in jours {
            let debutSemaine = calendrier.dateInterval(of: .weekOfYear, for: j.jour)!.start
            if let i = semaines.firstIndex(where: { $0.debut == debutSemaine }) {
                semaines[i].ajouter(j)
            } else {
                var semaine = SemaineActivitesDTO(debut: debutSemaine)
                semaine.ajouter(j)
                semaines.append(semaine)
            }
        }

        return HistoriqueActivitesDTO(
            periode: periode,
            debut: intervalle.start,
            fin: calendrier.date(byAdding: .day, value: -1, to: intervalle.end)!,
            nombreSeances: activites.count,
            totalMinutes: activites.reduce(0) { $0 + $1.dureeMinutes },
            totalCalories: activites.reduce(0) { $0 + $1.caloriesBrulees },
            jours: jours,
            semaines: semaines
        )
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
