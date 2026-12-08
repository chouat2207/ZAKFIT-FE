import Vapor

struct LigneRepasDTO: Content {
    var alimentId: UUID
    var quantite: Double
}

struct CreerRepasDTO: Content {
    var type: String
    var date: Date?
    var aliments: [LigneRepasDTO]
}

// les valeurs nutritionnelles
struct NutritionDTO: Content {
    var calories: Double = 0
    var proteines: Double = 0
    var glucides: Double = 0
    var lipides: Double = 0

    mutating func ajouter(_ autre: NutritionDTO) {
        calories += autre.calories
        proteines += autre.proteines
        glucides += autre.glucides
        lipides += autre.lipides
    }
}

struct AlimentDuRepasDTO: Content {
    var nom: String
    var quantite: Double
    var nutrition: NutritionDTO
}

struct RepasDTO: Content {
    var id: UUID?
    var type: String
    var date: Date
    var aliments: [AlimentDuRepasDTO]
    var total: NutritionDTO
}

struct JourneeRepasDTO: Content {
    var repas: [RepasDTO]
    var total: NutritionDTO
}

extension Repas {
    // calcule les valeurs du repas (les lignes et les aliments doivent etre charges)
    func toDTO() -> RepasDTO {
        var total = NutritionDTO()
        var aliments: [AlimentDuRepasDTO] = []

        for ligne in lignes {
            let a = ligne.aliment
            let ratio = ligne.quantite / 100
            let nutrition = NutritionDTO(
                calories: a.calories * ratio,
                proteines: a.proteines * ratio,
                glucides: a.glucides * ratio,
                lipides: a.lipides * ratio
            )
            total.ajouter(nutrition)
            aliments.append(AlimentDuRepasDTO(nom: a.nom, quantite: ligne.quantite, nutrition: nutrition))
        }

        return RepasDTO(id: id, type: type, date: date, aliments: aliments, total: total)
    }
}
