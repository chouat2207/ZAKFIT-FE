import Foundation
import SwiftUI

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

    var couleur: Color {
        switch self {
        case .cardio: return .red
        case .musculation: return .indigo
        case .yoga: return .green
        case .marche: return .orange
        }
    }
}

struct HistoriqueActivites: Codable {
    var periode: String
    var debut: Date
    var fin: Date
    var nombreSeances: Int
    var totalMinutes: Int
    var totalCalories: Int
    var jours: [JourActivites]
}

struct JourActivites: Codable, Identifiable {
    var jour: Date
    var minutes: Int
    var calories: Int
    var activites: [Activite]

    var id: Date { jour }
}
