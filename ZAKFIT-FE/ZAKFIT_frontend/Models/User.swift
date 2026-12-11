import Foundation

struct User: Codable, Identifiable {
    var id: UUID?
    var nom: String
    var prenom: String
    var email: String
    var tailleCm: Int?
    var poidsKg: Double?
    var objectifSante: String?
    var preferenceAlimentaire: String?
}

struct InscriptionRequete: Codable {
    var nom: String
    var prenom: String
    var email: String
    var motDePasse: String
}

struct ConnexionRequete: Codable {
    var email: String
    var motDePasse: String
}

struct TokenReponse: Codable {
    var token: String
    var user: User
}

struct ModifierProfilRequete: Codable {
    var nom: String?
    var prenom: String?
    var email: String?
    var motDePasse: String?
    var tailleCm: Int?
    var poidsKg: Double?
    var objectifSante: String?
    var preferenceAlimentaire: String?
}
