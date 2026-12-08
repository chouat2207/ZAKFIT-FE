import Fluent
import Vapor

// un aliment avec ses valeurs pour 100 g
final class Aliment: Model, Content, @unchecked Sendable {
    static let schema = "aliments"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "nom")
    var nom: String

    @Field(key: "calories")
    var calories: Double

    @Field(key: "proteines")
    var proteines: Double

    @Field(key: "glucides")
    var glucides: Double

    @Field(key: "lipides")
    var lipides: Double

    init() {}

    init(id: UUID? = nil, nom: String, calories: Double, proteines: Double, glucides: Double, lipides: Double) {
        self.id = id
        self.nom = nom
        self.calories = calories
        self.proteines = proteines
        self.glucides = glucides
        self.lipides = lipides
    }
}
