import Foundation

enum APIErreur: LocalizedError {
    case urlInvalide
    case serveur(String)
    case pasConnecte

    var errorDescription: String? {
        switch self {
        case .urlInvalide: return "URL pas valide"
        case .serveur(let message): return message
        case .pasConnecte: return "Tu dois te reconnecter"
        }
    }
}

struct ReponseErreur: Codable {
    var reason: String
}

struct Vide: Codable {}

extension Notification.Name {
    // envoye quand le token n'est plus valable
    static let deconnexion = Notification.Name("deconnexion")
}

class APIService {
    static let shared = APIService()

    let baseURL = "http://localhost:8080"

    var token: String? {
        get { UserDefaults.standard.string(forKey: "token") }
        set { UserDefaults.standard.set(newValue, forKey: "token") }
    }

    let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    func requete<Reponse: Decodable, Body: Encodable>(
        _ chemin: String,
        methode: String = "GET",
        body: Body? = nil as Vide?
    ) async throws -> Reponse {
        guard let url = URL(string: baseURL + chemin) else {
            throw APIErreur.urlInvalide
        }

        var request = URLRequest(url: url)
        request.httpMethod = methode
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body {
            request.httpBody = try encoder.encode(body)
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0

        if code == 401 {
            seDeconnecter()
            throw APIErreur.pasConnecte
        }
        if code >= 400 {
            let erreur = try? decoder.decode(ReponseErreur.self, from: data)
            throw APIErreur.serveur(erreur?.reason ?? "Erreur \(code)")
        }

        return try decoder.decode(Reponse.self, from: data)
    }

    func requeteSansReponse(_ chemin: String, methode: String) async throws {
        guard let url = URL(string: baseURL + chemin) else {
            throw APIErreur.urlInvalide
        }
        var request = URLRequest(url: url)
        request.httpMethod = methode
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (_, response) = try await URLSession.shared.data(for: request)
        let code = (response as? HTTPURLResponse)?.statusCode ?? 0
        if code == 401 {
            seDeconnecter()
            throw APIErreur.pasConnecte
        }
        if code >= 400 {
            throw APIErreur.serveur("Erreur \(code)")
        }
    }

    // on oublie le token et on retourne a l'ecran de connexion
    func seDeconnecter() {
        token = nil
        Task { @MainActor in
            NotificationCenter.default.post(name: .deconnexion, object: nil)
        }
    }
}
