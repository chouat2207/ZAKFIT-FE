import Foundation
import Observation

@Observable
class TableauDeBordViewModel {
    var donnees: TableauDeBord?
    var messageErreur = ""
    var doitSeReconnecter = false

    func charger() async {
        messageErreur = ""
        do {
            donnees = try await APIService.shared.requete("/tableau-de-bord")
        } catch APIErreur.pasConnecte {
            doitSeReconnecter = true
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    // pourcentage de l'objectif de calories (entre 0 et 1)
    var progressionCalories: Double {
        guard let d = donnees, d.objectif.caloriesJour > 0 else { return 0 }
        return min(d.caloriesConsommeesAujourdhui / Double(d.objectif.caloriesJour), 1)
    }

    var progressionEntrainements: Double {
        guard let d = donnees, d.objectif.entrainementsSemaine > 0 else { return 0 }
        return min(Double(d.entrainementsSemaine) / Double(d.objectif.entrainementsSemaine), 1)
    }
}
