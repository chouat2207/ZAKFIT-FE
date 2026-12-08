import Foundation
import Observation

@Observable
class ActivitesViewModel {
    var activites: [Activite] = []
    var messageErreur = ""

    // filtres
    var filtreType: TypeActivite? = nil
    var dureeMin = 0
    var triCroissant = false

    func charger() async {
        messageErreur = ""
        var chemin = "/activites?tri=\(triCroissant ? "asc" : "desc")"
        if let filtreType {
            chemin += "&type=\(filtreType.rawValue)"
        }
        if dureeMin > 0 {
            chemin += "&dureeMin=\(dureeMin)"
        }

        do {
            activites = try await APIService.shared.requete(chemin)
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    // renvoie true si l'activite est bien ajoutee
    func ajouter(type: TypeActivite, duree: Int, calories: Int?, date: Date) async -> Bool {
        messageErreur = ""
        if duree <= 0 || duree > 600 {
            messageErreur = "La durée doit être entre 1 et 600 minutes"
            return false
        }

        do {
            let _: Activite = try await APIService.shared.requete(
                "/activites",
                methode: "POST",
                body: CreerActiviteRequete(type: type.rawValue, dureeMinutes: duree, caloriesBrulees: calories, date: date)
            )
            await charger()
            return true
        } catch {
            messageErreur = error.localizedDescription
            return false
        }
    }

    func supprimer(_ activite: Activite) async {
        guard let id = activite.id else { return }
        do {
            try await APIService.shared.requeteSansReponse("/activites/\(id)", methode: "DELETE")
            activites.removeAll { $0.id == id }
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
