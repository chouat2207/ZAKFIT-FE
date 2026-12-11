import SwiftUI

struct ConnexionView: View {
    @Environment(AuthViewModel.self) private var auth

    @State private var email = ""
    @State private var motDePasse = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("ZAKFIT")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(.orange)

                Text("La forme, c'est pas sorcier !")
                    .foregroundStyle(.secondary)

                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)

                SecureField("Mot de passe", text: $motDePasse)
                    .textFieldStyle(.roundedBorder)

                if !auth.messageErreur.isEmpty {
                    Text(auth.messageErreur)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                Button {
                    Task {
                        await auth.connexion(email: email, motDePasse: motDePasse)
                    }
                } label: {
                    if auth.chargement {
                        ProgressView()
                    } else {
                        Text("Se connecter")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .disabled(auth.chargement)

                NavigationLink("Pas de compte ? S'inscrire") {
                    InscriptionView()
                }
            }
            .padding()
        }
    }
}

#Preview {
    ConnexionView()
        .environment(AuthViewModel())
}
