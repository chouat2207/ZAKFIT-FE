import Vapor

struct InscriptionDTO: Content, Validatable {
    var nom: String
    var prenom: String
    var email: String
    var motDePasse: String

    static func validations(_ validations: inout Validations) {
        validations.add("nom", as: String.self, is: !.empty)
        validations.add("prenom", as: String.self, is: !.empty)
        validations.add("email", as: String.self, is: .email)
        validations.add("motDePasse", as: String.self, is: .count(8...))
    }
}

struct UserDTO: Content {
    var id: UUID?
    var nom: String
    var prenom: String
    var email: String
    var tailleCm: Int?
    var poidsKg: Double?
    var objectifSante: String?
    var preferenceAlimentaire: String?
}

extension User {
    func toDTO() -> UserDTO {
        UserDTO(
            id: id,
            nom: nom,
            prenom: prenom,
            email: email,
            tailleCm: tailleCm,
            poidsKg: poidsKg,
            objectifSante: objectifSante,
            preferenceAlimentaire: preferenceAlimentaire
        )
    }
}

struct ConnexionDTO: Content {
    var email: String
    var motDePasse: String
}

struct TokenDTO: Content {
    var token: String
    var user: UserDTO
}

struct ModifierProfilDTO: Content {
    var nom: String?
    var prenom: String?
    var email: String?
    var motDePasse: String?
    var tailleCm: Int?
    var poidsKg: Double?
    var objectifSante: String?
    var preferenceAlimentaire: String?
}
