import Foundation
import Observation

enum PeriodeFiltre: String, CaseIterable {
    case tout
    case semaine
    case mois
    case dates

    var titre: String {
        switch self {
        case .tout: return "Tout"
        case .semaine: return "Semaine"
        case .mois: return "Mois"
        case .dates: return "Dates"
        }
    }
}

enum TriActivite: String, CaseIterable {
    case date
    case duree
    case type

    var titre: String {
        switch self {
        case .date: return "Date"
        case .duree: return "Durée"
        case .type: return "Type"
        }
    }
}

extension Calendar {
    static var lundi: Calendar {
        var calendrier = Calendar(identifier: .gregorian)
        calendrier.firstWeekday = 2
        calendrier.minimumDaysInFirstWeek = 4
        return calendrier
    }
}

extension Date {
    var jourAPI: String {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "yyyy-MM-dd"
        return format.string(from: self)
    }
}

@Observable
class ActivitesViewModel {
    var activites: [Activite] = []
    var messageErreur = ""

    // filtres
    var filtreType: TypeActivite? = nil
    var dureeMin = 0
    var triPar: TriActivite = .date
    var triCroissant = false

    // filtre par date
    var periode: PeriodeFiltre = .tout
    var dateReference = Date()
    var debutPerso = Calendar.lundi.date(byAdding: .day, value: -7, to: Date()) ?? Date()
    var finPerso = Date()

    var cleFiltres: String {
        "\(filtreType?.rawValue ?? "")-\(dureeMin)-\(triPar.rawValue)-\(triCroissant)-\(periode.rawValue)-\(dateReference.jourAPI)-\(debutPerso.jourAPI)-\(finPerso.jourAPI)"
    }

    var intervalle: (debut: Date, fin: Date)? {
        let calendrier = Calendar.lundi
        switch periode {
        case .tout:
            return nil
        case .semaine, .mois:
            let composant: Calendar.Component = periode == .semaine ? .weekOfYear : .month
            guard let i = calendrier.dateInterval(of: composant, for: dateReference),
                  let dernierJour = calendrier.date(byAdding: .day, value: -1, to: i.end)
            else { return nil }
            return (i.start, dernierJour)
        case .dates:
            return (min(debutPerso, finPerso), max(debutPerso, finPerso))
        }
    }

    var titrePeriode: String {
        guard let intervalle else { return "" }
        if periode == .mois {
            return intervalle.debut.formatted(.dateTime.month(.wide).year())
        }
        let debut = intervalle.debut.formatted(.dateTime.day().month(.abbreviated))
        let fin = intervalle.fin.formatted(.dateTime.day().month(.abbreviated))
        return "\(debut) – \(fin)"
    }

    func changerPeriode(de valeur: Int) {
        let composant: Calendar.Component = periode == .mois ? .month : .weekOfYear
        if let nouvelle = Calendar.lundi.date(byAdding: composant, value: valeur, to: dateReference) {
            dateReference = nouvelle
        }
    }

    func charger() async {
        messageErreur = ""
        var chemin = "/activites?tri=\(triCroissant ? "asc" : "desc")&triPar=\(triPar.rawValue)"
        if let filtreType {
            chemin += "&type=\(filtreType.rawValue)"
        }
        if dureeMin > 0 {
            chemin += "&dureeMin=\(dureeMin)"
        }
        if let intervalle {
            chemin += "&debut=\(intervalle.debut.jourAPI)&fin=\(intervalle.fin.jourAPI)"
        }

        do {
            activites = try await APIService.shared.requete(chemin)
        } catch {
            messageErreur = error.localizedDescription
        }
    }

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
