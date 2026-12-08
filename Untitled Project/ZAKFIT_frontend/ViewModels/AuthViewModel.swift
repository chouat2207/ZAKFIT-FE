import Foundation
import Observation

@Observable
class AuthViewModel {
    var estConnecte = APIService.shared.token != nil
    var user: User?
    var messageErreur = ""
    var chargement = false

    // verification simple de l'email
    func emailValide(_ email: String) -> Bool {
        email.contains("@") && email.contains(".")
    }

    func connexion(email: String, motDePasse: String) async {
        messageErreur = ""
        if !emailValide(email) {
            messageErreur = "Email pas valide"
            return
        }
        if motDePasse.isEmpty {
            messageErreur = "Le mot de passe est vide"
            return
        }

        chargement = true
        do {
            let reponse: TokenReponse = try await APIService.shared.requete(
                "/auth/connexion",
                methode: "POST",
                body: ConnexionRequete(email: email, motDePasse: motDePasse)
            )
            APIService.shared.token = reponse.token
            user = reponse.user
            estConnecte = true
        } catch {
            messageErreur = error.localizedDescription
        }
        chargement = false
    }

    // renvoie true si le compte est cree
    func inscription(nom: String, prenom: String, email: String, motDePasse: String, confirmation: String) async -> Bool {
        messageErreur = ""
        if nom.isEmpty || prenom.isEmpty {
            messageErreur = "Remplis ton nom et ton prénom"
            return false
        }
        if !emailValide(email) {
            messageErreur = "Email pas valide"
            return false
        }
        if motDePasse.count < 8 {
            messageErreur = "Le mot de passe doit faire 8 caractères minimum"
            return false
        }
        if motDePasse != confirmation {
            messageErreur = "Les mots de passe ne sont pas pareils"
            return false
        }

        chargement = true
        defer { chargement = false }
        do {
            let _: User = try await APIService.shared.requete(
                "/auth/inscription",
                methode: "POST",
                body: InscriptionRequete(nom: nom, prenom: prenom, email: email, motDePasse: motDePasse)
            )
            return true
        } catch {
            messageErreur = error.localizedDescription
            return false
        }
    }

    func deconnexion() {
        // on supprime juste le token du telephone
        APIService.shared.token = nil
        user = nil
        estConnecte = false
    }
}
