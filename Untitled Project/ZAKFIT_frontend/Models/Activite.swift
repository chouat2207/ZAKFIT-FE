import Foundation

struct Activite: Codable, Identifiable {
    var id: UUID?
    var type: String
    var dureeMinutes: Int
    var caloriesBrulees: Int
    var date: Date
}

struct CreerActiviteRequete: Codable {
    var type: String
    var dureeMinutes: Int
    var caloriesBrulees: Int?
    var date: Date
}

// les types d'activite du cahier des charges
enum TypeActivite: String, CaseIterable {
    case cardio
    case musculation
    case yoga
    case marche

    var titre: String {
        switch self {
        case .cardio: return "Cardio"
        case .musculation: return "Musculation"
        case .yoga: return "Yoga"
        case .marche: return "Marche"
        }
    }

    var icone: String {
        switch self {
        case .cardio: return "figure.run"
        case .musculation: return "dumbbell"
        case .yoga: return "figure.yoga"
        case .marche: return "figure.walk"
        }
    }
}
