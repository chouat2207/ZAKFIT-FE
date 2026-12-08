import Fluent
import Vapor

// les objectifs d'un utilisateur (un seul par utilisateur)
final class Objectif: Model, @unchecked Sendable {
    static let schema = "objectifs"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "user_id")
    var user: User

    @OptionalField(key: "poids_cible")
    var poidsCible: Double?

    @Field(key: "calories_jour")
    var caloriesJour: Int

    @Field(key: "proteines_jour")
    var proteinesJour: Int

    @Field(key: "glucides_jour")
    var glucidesJour: Int

    @Field(key: "lipides_jour")
    var lipidesJour: Int

    @Field(key: "entrainements_semaine")
    var entrainementsSemaine: Int

    @Field(key: "minutes_semaine")
    var minutesSemaine: Int

    init() {}

    // valeurs par defaut
    init(userId: UUID) {
        self.$user.id = userId
        self.poidsCible = nil
        self.caloriesJour = 2000
        self.proteinesJour = 150
        self.glucidesJour = 250
        self.lipidesJour = 70
        self.entrainementsSemaine = 3
        self.minutesSemaine = 150
    }
}
