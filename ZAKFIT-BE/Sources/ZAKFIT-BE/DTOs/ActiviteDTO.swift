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

    // estimation simple des calories par minute selon le type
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

// historique d'une semaine ou d'un mois
struct HistoriqueActivitesDTO: Content {
    var periode: String
    var debut: Date
    var fin: Date
    var nombreSeances: Int
    var totalMinutes: Int
    var totalCalories: Int
    var jours: [JourActivitesDTO]
    var semaines: [SemaineActivitesDTO]
}

struct JourActivitesDTO: Content {
    var jour: Date
    var minutes: Int
    var calories: Int
    var activites: [ActiviteDTO]
}

struct SemaineActivitesDTO: Content {
    var debut: Date
    var nombreSeances = 0
    var minutes = 0
    var calories = 0

    mutating func ajouter(_ jour: JourActivitesDTO) {
        nombreSeances += jour.activites.count
        minutes += jour.minutes
        calories += jour.calories
    }
}
