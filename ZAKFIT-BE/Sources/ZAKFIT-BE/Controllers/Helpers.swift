import Vapor

extension Request {
    // recupere l'id de l'utilisateur connecte grace au token
    func userId() throws -> UUID {
        let payload = try auth.require(UserPayload.self)
        guard let id = payload.userId else {
            throw Abort(.unauthorized)
        }
        return id
    }

    // lit une date au format yyyy-MM-dd dans l'URL (ex: ?debut=2026-12-01)
    // renvoie le debut de la journee, ou nil si le parametre n'est pas la
    func dateDuJour(_ nom: String) throws -> Date? {
        guard let texte = query[String.self, at: nom] else {
            return nil
        }
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "yyyy-MM-dd"
        guard let date = format.date(from: texte) else {
            throw Abort(.badRequest, reason: "\(nom) doit etre au format yyyy-MM-dd")
        }
        return Calendrier.semaine.startOfDay(for: date)
    }
}

enum Calendrier {
    // calendrier avec des semaines qui commencent le lundi
    static var semaine: Calendar {
        var calendrier = Calendar(identifier: .gregorian)
        calendrier.firstWeekday = 2
        calendrier.minimumDaysInFirstWeek = 4
        return calendrier
    }
}
