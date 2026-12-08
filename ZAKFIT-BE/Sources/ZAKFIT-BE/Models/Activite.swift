import Fluent
import Vapor

final class Activite: Model, @unchecked Sendable {
    static let schema = "activites"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "user_id")
    var user: User

    // cardio, musculation, yoga, marche
    @Field(key: "type")
    var type: String

    @Field(key: "duree_minutes")
    var dureeMinutes: Int

    @Field(key: "calories_brulees")
    var caloriesBrulees: Int

    @Field(key: "date")
    var date: Date

    init() {}

    init(id: UUID? = nil, userId: UUID, type: String, dureeMinutes: Int, caloriesBrulees: Int, date: Date) {
        self.id = id
        self.$user.id = userId
        self.type = type
        self.dureeMinutes = dureeMinutes
        self.caloriesBrulees = caloriesBrulees
        self.date = date
    }
}
