import Foundation

struct Objectif: Codable {
    var poidsCible: Double?
    var caloriesJour: Int
    var proteinesJour: Int
    var glucidesJour: Int
    var lipidesJour: Int
    var entrainementsSemaine: Int
    var minutesSemaine: Int
}

struct JourCalories: Codable, Identifiable {
    var jour: String
    var consommees: Double
    var brulees: Double

    var id: String { jour }
}

struct TableauDeBord: Codable {
    var caloriesConsommeesAujourdhui: Double
    var caloriesBruleesAujourdhui: Double
    var nutritionAujourdhui: Nutrition
    var entrainementsSemaine: Int
    var minutesSemaine: Int
    var objectif: Objectif
    var septDerniersJours: [JourCalories]
    var messages: [String]
}
