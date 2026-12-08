import Vapor

struct JourCaloriesDTO: Content {
    var jour: String
    var consommees: Double
    var brulees: Double
}

struct TableauDeBordDTO: Content {
    var caloriesConsommeesAujourdhui: Double
    var caloriesBruleesAujourdhui: Double
    var nutritionAujourdhui: NutritionDTO
    var entrainementsSemaine: Int
    var minutesSemaine: Int
    var objectif: ObjectifDTO
    var septDerniersJours: [JourCaloriesDTO]
    var messages: [String]
}
