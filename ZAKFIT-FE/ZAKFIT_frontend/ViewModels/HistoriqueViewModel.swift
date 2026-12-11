import Foundation
import Observation

enum VueHistorique: String, CaseIterable {
    case semaine
    case mois

    var titre: String {
        switch self {
        case .semaine: return "Semaine"
        case .mois: return "Mois"
        }
    }
}

@Observable
class HistoriqueViewModel {
    var vue: VueHistorique = .semaine
    var dateReference = Date()
    var historique: HistoriqueActivites?
    var messageErreur = ""

    var joursActifs: [JourActivites] {
        (historique?.jours ?? []).filter { !$0.activites.isEmpty }.reversed()
    }

    var titrePeriode: String {
        guard let h = historique else { return "" }
        if vue == .mois {
            return h.debut.formatted(.dateTime.month(.wide).year())
        }
        let debut = h.debut.formatted(.dateTime.day().month(.abbreviated))
        let fin = h.fin.formatted(.dateTime.day().month(.abbreviated))
        return "\(debut) – \(fin)"
    }

    func changerPeriode(de valeur: Int) {
        let composant: Calendar.Component = vue == .mois ? .month : .weekOfYear
        if let nouvelle = Calendar.lundi.date(byAdding: composant, value: valeur, to: dateReference) {
            dateReference = nouvelle
        }
    }

    func charger() async {
        messageErreur = ""
        do {
            historique = try await APIService.shared.requete(
                "/activites/historique?periode=\(vue.rawValue)&date=\(dateReference.jourAPI)"
            )
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
