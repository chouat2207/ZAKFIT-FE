import Vapor

extension Request {
    func userId() throws -> UUID {
        let payload = try auth.require(UserPayload.self)
        guard let id = payload.userId else {
            throw Abort(.unauthorized)
        }
        return id
    }

  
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
    static var semaine: Calendar {
        var calendrier = Calendar(identifier: .gregorian)
        calendrier.firstWeekday = 2
        calendrier.minimumDaysInFirstWeek = 4
        return calendrier
    }
}
