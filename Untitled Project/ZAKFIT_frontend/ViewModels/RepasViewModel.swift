import Foundation
import Observation

// un aliment choisi avec sa quantite (avant d'envoyer le repas)
struct AlimentChoisi: Identifiable {
    var id = UUID()
    var aliment: Aliment
    var quantite: Double

    var calories: Double {
        aliment.calories * quantite / 100
    }
}

@Observable
class RepasViewModel {
    var jour = Date()
    var journee: JourneeRepas?
    var aliments: [Aliment] = []
    var messageErreur = ""

    func charger() async {
        messageErreur = ""
        let format = DateFormatter()
        format.dateFormat = "yyyy-MM-dd"
        do {
            journee = try await APIService.shared.requete("/repas?date=\(format.string(from: jour))")
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    func repas(du type: TypeRepas) -> [Repas] {
        journee?.repas.filter { $0.type == type.rawValue } ?? []
    }

    func chercherAliments(_ texte: String) async {
        let recherche = texte.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        do {
            aliments = try await APIService.shared.requete("/aliments?recherche=\(recherche)")
        } catch {
            messageErreur = error.localizedDescription
        }
    }

    func creerAliment(nom: String, calories: Double, proteines: Double, glucides: Double, lipides: Double) async -> Aliment? {
        do {
            let aliment: Aliment = try await APIService.shared.requete(
                "/aliments",
                methode: "POST",
                body: Aliment(nom: nom, calories: calories, proteines: proteines, glucides: glucides, lipides: lipides)
            )
            return aliment
        } catch {
            messageErreur = error.localizedDescription
            return nil
        }
    }

    func ajouterRepas(type: TypeRepas, choisis: [AlimentChoisi]) async -> Bool {
        messageErreur = ""
        if choisis.isEmpty {
            messageErreur = "Ajoute au moins un aliment"
            return false
        }
        if choisis.contains(where: { $0.quantite <= 0 }) {
            messageErreur = "La quantité doit être positive"
            return false
        }

        let lignes = choisis.compactMap { choisi -> LigneRepasRequete? in
            guard let id = choisi.aliment.id else { return nil }
            return LigneRepasRequete(alimentId: id, quantite: choisi.quantite)
        }

        do {
            let _: Repas = try await APIService.shared.requete(
                "/repas",
                methode: "POST",
                body: CreerRepasRequete(type: type.rawValue, date: jour, aliments: lignes)
            )
            await charger()
            return true
        } catch {
            messageErreur = error.localizedDescription
            return false
        }
    }

    func supprimer(_ repas: Repas) async {
        guard let id = repas.id else { return }
        do {
            try await APIService.shared.requeteSansReponse("/repas/\(id)", methode: "DELETE")
            await charger()
        } catch {
            messageErreur = error.localizedDescription
        }
    }
}
