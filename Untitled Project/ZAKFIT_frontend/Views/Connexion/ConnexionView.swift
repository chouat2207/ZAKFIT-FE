import SwiftUI

struct ConnexionView: View {
    @Binding var estConnecte: Bool

    @State private var email = ""
    @State private var motDePasse = ""
    @State private var messageErreur = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("ZAKFIT")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.orange)

                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)

                SecureField("Mot de passe", text: $motDePasse)
                    .textFieldStyle(.roundedBorder)

                if !messageErreur.isEmpty {
                    Text(messageErreur)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                Button("Se connecter") {
                    seConnecter()
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)

                NavigationLink("Pas de compte ? S'inscrire") {
                    InscriptionView()
                }
            }
            .padding()
        }
    }

    func seConnecter() {
        // verification simple avant d'appeler l'API (plus tard)
        if !email.contains("@") || !email.contains(".") {
            messageErreur = "Email pas valide"
        } else if motDePasse.isEmpty {
            messageErreur = "Le mot de passe est vide"
        } else {
            messageErreur = ""
            estConnecte = true
        }
    }
}

#Preview {
    ConnexionView(estConnecte: .constant(false))
}
