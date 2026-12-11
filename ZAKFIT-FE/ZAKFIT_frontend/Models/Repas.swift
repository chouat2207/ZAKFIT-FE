import Foundation

struct Aliment: Codable, Identifiable, Hashable {
    var id: UUID?
    var nom: String
    var calories: Double
    var proteines: Double
    var glucides: Double
    var lipides: Double
}

struct Nutrition: Codable {
    var calories: Double
    var proteines: Double
    var glucides: Double
    var lipides: Double
}

struct AlimentDuRepas: Codable {
    var nom: String
    var quantite: Double
    var nutrition: Nutrition
}

struct Repas: Codable, Identifiable {
    var id: UUID?
    var type: String
    var date: Date
    var aliments: [AlimentDuRepas]
    var total: Nutrition
}

struct JourneeRepas: Codable {
    var repas: [Repas]
    var total: Nutrition
}

struct LigneRepasRequete: Codable {
    var alimentId: UUID
    var quantite: Double
}

struct CreerRepasRequete: Codable {
    var type: String
    var date: Date
    var aliments: [LigneRepasRequete]
}

enum TypeRepas: String, CaseIterable {
    case petitDejeuner = "petit-dejeuner"
    case dejeuner
    case diner
    case collation

    var titre: String {
        switch self {
        case .petitDejeuner: return "Petit-déjeuner"
        case .dejeuner: return "Déjeuner"
        case .diner: return "Dîner"
        case .collation: return "Collation"
        }
    }

    var titreCourt: String {
        self == .petitDejeuner ? "Petit-déj." : titre
    }
}
