import SwiftUI

struct InscriptionView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var nom = ""
    @State private var prenom = ""
    @State private var email = ""
    @State private var motDePasse = ""
    @State private var confirmation = ""
    @State private var messageErreur = ""

    var body: some View {
        Form {
            Section("Mes infos") {
                TextField("Nom", text: $nom)
                TextField("Prénom", text: $prenom)
                TextField("Email", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
            }

            Section("Mot de passe") {
                SecureField("Mot de passe (8 caractères min)", text: $motDePasse)
                SecureField("Confirmer le mot de passe", text: $confirmation)
            }

            if !messageErreur.isEmpty {
                Text(messageErreur)
                    .foregroundStyle(.red)
            }

            Button("Créer mon compte") {
                inscrire()
            }
        }
        .navigationTitle("Inscription")
    }

    func inscrire() {
        if nom.isEmpty || prenom.isEmpty {
            messageErreur = "Remplis ton nom et ton prénom"
        } else if !email.contains("@") || !email.contains(".") {
            messageErreur = "Email pas valide"
        } else if motDePasse.count < 8 {
            messageErreur = "Le mot de passe doit faire 8 caractères minimum"
        } else if motDePasse != confirmation {
            messageErreur = "Les mots de passe ne sont pas pareils"
        } else {
            messageErreur = ""
            // retour a l'ecran de connexion
            dismiss()
        }
    }
}

#Preview {
    NavigationStack {
        InscriptionView()
    }
}
