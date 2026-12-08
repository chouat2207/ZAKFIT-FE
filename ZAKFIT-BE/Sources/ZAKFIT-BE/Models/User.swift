import Fluent
import Vapor

final class User: Model, @unchecked Sendable {
    static let schema = "users"

    @ID(key: .id)
    var id: UUID?

    @Field(key: "nom")
    var nom: String

    @Field(key: "prenom")
    var prenom: String

    @Field(key: "email")
    var email: String

    @Field(key: "mot_de_passe")
    var motDePasse: String

    @OptionalField(key: "taille_cm")
    var tailleCm: Int?

    @OptionalField(key: "poids_kg")
    var poidsKg: Double?

    @OptionalField(key: "objectif_sante")
    var objectifSante: String?

    @OptionalField(key: "preference_alimentaire")
    var preferenceAlimentaire: String?

    @Timestamp(key: "date_creation", on: .create)
    var dateCreation: Date?

    init() {}

    init(id: UUID? = nil, nom: String, prenom: String, email: String, motDePasse: String) {
        self.id = id
        self.nom = nom
        self.prenom = prenom
        self.email = email
        self.motDePasse = motDePasse
    }
}
