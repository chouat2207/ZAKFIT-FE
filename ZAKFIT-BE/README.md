# ZAKFIT - Backend

API REST faite avec Vapor, Fluent et MySQL. L'authentification se fait avec un token JWT.

## Lancer le projet

1. Démarrer MySQL (XAMPP)
2. Créer une base `zakfit`
3. Copier `.env.example` en `.env` et mettre ses valeurs
4. Lancer les migrations : `swift run ZAKFIT-BE migrate`
5. Lancer le serveur : `swift run ZAKFIT-BE serve` (http://localhost:8080)

## Endpoints

Les routes marquées 🔒 demandent le header `Authorization: Bearer <token>`.
Les dates sont au format ISO 8601 (ex : `2026-12-08T10:00:00Z`).

### Authentification

| Méthode | Route | Body | Réponse |
|---|---|---|---|
| POST | `/auth/inscription` | `nom, prenom, email, motDePasse` (8 caractères min) | l'utilisateur |
| POST | `/auth/connexion` | `email, motDePasse` | `token` + utilisateur |

### Profil 🔒

| Méthode | Route | Body |
|---|---|---|
| GET | `/profil` | |
| PUT | `/profil` | `nom, prenom, email, motDePasse, tailleCm, poidsKg, objectifSante, preferenceAlimentaire` (tout est optionnel) |

### Activités 🔒

| Méthode | Route | Détail |
|---|---|---|
| GET | `/activites` | filtres : `type`, `dureeMin`, `debut` et `fin` (yyyy-MM-dd, fin incluse), `tri=asc/desc`, `triPar=date/duree/type` |
| GET | `/activites/historique` | `periode=semaine/mois`, `date` (yyyy-MM-dd, par défaut aujourd'hui) : totaux, détail jour par jour et par semaine |
| POST | `/activites` | `type` (cardio, musculation, yoga, marche), `dureeMinutes`, `caloriesBrulees` (optionnel, sinon estimation), `date` (optionnel) |
| DELETE | `/activites/:id` | |

### Aliments 🔒

| Méthode | Route | Détail |
|---|---|---|
| GET | `/aliments` | `recherche` pour chercher par nom |
| POST | `/aliments` | `nom, calories, proteines, glucides, lipides` (pour 100 g) |

### Repas 🔒

| Méthode | Route | Détail |
|---|---|---|
| GET | `/repas` | `date=yyyy-MM-dd` (aujourd'hui par défaut), `type`. Renvoie les repas et le total de la journée |
| POST | `/repas` | `type` (petit-dejeuner, dejeuner, diner, collation), `date`, `aliments: [{alimentId, quantite}]` (quantité en grammes) |
| DELETE | `/repas/:id` | |

### Objectifs 🔒

| Méthode | Route | Body |
|---|---|---|
| GET | `/objectifs` | |
| PUT | `/objectifs` | `poidsCible, caloriesJour, proteinesJour, glucidesJour, lipidesJour, entrainementsSemaine, minutesSemaine` |

### Tableau de bord 🔒

| Méthode | Route | Détail |
|---|---|---|
| GET | `/tableau-de-bord` | calories du jour, activités de la semaine, 7 derniers jours (requêtes SQL en dur), messages |
