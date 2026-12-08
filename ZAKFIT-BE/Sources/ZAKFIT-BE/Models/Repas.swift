import Fluent
import Vapor

final class Repas: Model, @unchecked Sendable {
    static let schema = "repas"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "user_id")
    var user: User

    // petit-dejeuner, dejeuner, diner, collation
    @Field(key: "type")
    var type: String

    @Field(key: "date")
    var date: Date

    @Children(for: \.$repas)
    var lignes: [RepasAliment]

    init() {}

    init(id: UUID? = nil, userId: UUID, type: String, date: Date) {
        self.id = id
        self.$user.id = userId
        self.type = type
        self.date = date
    }
}

// un aliment dans un repas avec la quantite en grammes
final class RepasAliment: Model, @unchecked Sendable {
    static let schema = "repas_aliments"

    @ID(key: .id)
    var id: UUID?

    @Parent(key: "repas_id")
    var repas: Repas

    @Parent(key: "aliment_id")
    var aliment: Aliment

    @Field(key: "quantite")
    var quantite: Double

    init() {}

    init(id: UUID? = nil, repasId: UUID, alimentId: UUID, quantite: Double) {
        self.id = id
        self.$repas.id = repasId
        self.$aliment.id = alimentId
        self.quantite = quantite
    }
}
