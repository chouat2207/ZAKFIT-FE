import Foundation
import Observation

@Observable
class ObjectifsViewModel {
    // objectifs
    var poidsCible = ""
    var caloriesJour = 2000
    var proteinesJour = 150
    var glucidesJour = 250
    var lipidesJour = 70
    var entrainementsSemaine = 3
    var minutesSemaine = 150

    // profil
    var nom = ""
    var prenom = ""
    var email = ""
    var taille = ""
    var poids = ""
    var objectifSante = "maintien"
    var preferenceAlimentaire = "aucune"

    var messageErreur = ""
    var messageOk = ""

    let objectifsSante = ["perte de poids", "prise de masse", "maintien"]
    let preferences = ["aucune", "végétarien", "végan", "sans lactose", "sans gluten"]

    func charger() async {
        messageErreur = ""
        do {
            let objectif: Objectif = try await APIService.shared.requete("/objectifs")
            poidsCible = objectif.poidsCible.map { String($0) } ?? ""
            caloriesJour = objectif.caloriesJour
            proteinesJour = objectif.proteinesJour
            glucidesJour = objectif.glucidesJour
            lipidesJour = objectif.lipidesJour
            entrainementsSemaine = objectif.entrainementsSemaine
            minutesSemaine = objectif.minutesSemaine

            let user: User = try await APIService.shared.requete("/profil")
            nom = user.nom
            prenom = user.prenom
            email = user.email
            taille = user.tailleCm.map { String($0) } ?? ""
            poids = user.poidsKg.map { String($0) } ?? ""
            objectifSante = user.objectifSante ?? "maintien"
            preferenceAlimentaire = user.preferenceAlimentaire ?? "aucune"
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    func enregistrer() async {
        messageErreur = ""
        messageOk = ""
        if !email.contains("@") || !email.contains(".") {
            messageErreur = "Email pas valide"
            return
        }

        let objectif = Objectif(
            poidsCible: Double(poidsCible.replacingOccurrences(of: ",", with: ".")),
            caloriesJour: caloriesJour,
            proteinesJour: proteinesJour,
            glucidesJour: glucidesJour,
            lipidesJour: lipidesJour,
            entrainementsSemaine: entrainementsSemaine,
            minutesSemaine: minutesSemaine
        )
        let profil = ModifierProfilRequete(
            nom: nom,
            prenom: prenom,
            email: email,
            tailleCm: Int(taille),
            poidsKg: Double(poids.replacingOccurrences(of: ",", with: ".")),
            objectifSante: objectifSante,
            preferenceAlimentaire: preferenceAlimentaire
        )

        do {
            let _: Objectif = try await APIService.shared.requete("/objectifs", methode: "PUT", body: objectif)
            let _: User = try await APIService.shared.requete("/profil", methode: "PUT", body: profil)
            messageOk = "C'est enregistré !"
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    // calcul automatique simple : on enleve 500 kcal pour perdre du poids, on ajoute 300 pour la masse
    func calculerCalories() {
        var base = 2000
        if let p = Double(poids.replacingOccurrences(of: ",", with: ".")) {
            base = Int(p * 30)
        }
        switch objectifSante {
        case "perte de poids": caloriesJour = base - 500
        case "prise de masse": caloriesJour = base + 300
        default: caloriesJour = base
        }
    }
}
