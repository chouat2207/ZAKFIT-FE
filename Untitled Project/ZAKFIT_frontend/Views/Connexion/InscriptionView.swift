import SwiftUI

struct InscriptionView: View {
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss

    @State private var nom = ""
    @State private var prenom = ""
    @State private var email = ""
    @State private var motDePasse = ""
    @State private var confirmation = ""
    @State private var compteCree = false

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

            if !auth.messageErreur.isEmpty {
                Text(auth.messageErreur)
                    .foregroundStyle(.red)
            }

            Button("Créer mon compte") {
                Task {
                    compteCree = await auth.inscription(
                        nom: nom,
                        prenom: prenom,
                        email: email,
                        motDePasse: motDePasse,
                        confirmation: confirmation
                    )
                }
            }
            .disabled(auth.chargement)
        }
        .navigationTitle("Inscription")
        .alert("Compte créé !", isPresented: $compteCree) {
            Button("Se connecter") {
                // retour a l'ecran de connexion
                dismiss()
            }
        } message: {
            Text("Tu peux maintenant te connecter.")
        }
    }
}

#Preview {
    NavigationStack {
        InscriptionView()
            .environment(AuthViewModel())
    }
}
