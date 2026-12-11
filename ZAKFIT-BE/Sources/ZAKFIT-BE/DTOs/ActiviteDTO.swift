import Vapor

struct CreerActiviteDTO: Content {
    var type: String
    var dureeMinutes: Int
    var caloriesBrulees: Int?
    var date: Date?
}

struct ActiviteDTO: Content {
    var id: UUID?
    var type: String
    var dureeMinutes: Int
    var caloriesBrulees: Int
    var date: Date
}

extension Activite {
    func toDTO() -> ActiviteDTO {
        ActiviteDTO(id: id, type: type, dureeMinutes: dureeMinutes, caloriesBrulees: caloriesBrulees, date: date)
    }

    static func estimerCalories(type: String, dureeMinutes: Int) -> Int {
        let parMinute: Double
        switch type.lowercased() {
        case "cardio": parMinute = 10
        case "musculation": parMinute = 7
        case "yoga": parMinute = 4
        case "marche": parMinute = 5
        default: parMinute = 6
        }
        return Int(parMinute * Double(dureeMinutes))
    }
}

struct HistoriqueActivitesDTO: Content {
    var periode: String
    var debut: Date
    var fin: Date
    var nombreSeances: Int
    var totalMinutes: Int
    var totalCalories: Int
    var jours: [JourActivitesDTO]
}

struct JourActivitesDTO: Content {
    var jour: Date
    var minutes: Int
    var calories: Int
    var activites: [ActiviteDTO]
}
