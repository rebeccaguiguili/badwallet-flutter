# BadWallet Mobile App 📱

Application mobile Flutter de portefeuille électronique, à l'image de **Wave** ou **Orange Money**.

## Technologies

| Technologie | Rôle |
|---|---|
| Flutter / Dart | Framework mobile multiplateforme |
| Provider | Gestion d'état (State Management) |
| HTTP | Appels API vers le backend |
| Intl | Formatage monnaie (XOF) |
| Google Fonts | Typographie Poppins |
| Shared Preferences | Sauvegarde locale du numéro de téléphone |

## Architecture « Feature-First »

```
lib/
├── core/
│   ├── constants/     # URLs API, fournisseurs
│   ├── theme/         # Thème sombre (couleurs, polices)
│   └── services/      # ApiService — tous les appels HTTP
├── features/
│   ├── auth/          # Splash Screen + saisie numéro téléphone
│   ├── dashboard/     # Solde masquable + 5 dernières transactions
│   ├── transfers/     # Formulaire transfert avec validation
│   ├── bills/         # Factures WOYAFAL, ISM, SENELEC, etc.
│   └── history/       # Historique avec filtres
├── models/            # Wallet, Transaction, Facture
└── main.dart          # MultiProvider + routes
```

## Fonctionnalités

### 1. Authentification
- Splash Screen animé avec logo BadWallet
- Saisie du numéro de téléphone (+221)
- Persistance locale via SharedPreferences

### 2. Dashboard
- Solde affiché en grand, **masquable** avec l'icône œil
- 3 boutons d'actions rapides : Transférer · Payer · Historique
- Liste des **5 dernières transactions** en temps réel

### 3. Transfert d'argent
- Saisie du numéro destinataire avec validation
- Confirmation avant envoi
- Interdiction de s'envoyer à soi-même

### 4. Paiement de factures
- Sélection du fournisseur (WOYAFAL, ISM, SENELEC, RAPIDO...)
- Sélection multiple par checkbox
- Paiement en lot en un clic

### 5. Historique
- Toutes les transactions
- **Code couleur** : vert = crédit · rouge = débit
- Filtres : Tous · Dépôts · Retraits · Transferts

## API Backend

Base URL : `http://10.0.2.2:8080` (émulateur Android)

| Endpoint | Méthode | Description |
|---|---|---|
| `/api/wallets/{phone}/balance` | GET | Solde du portefeuille |
| `/api/wallets/{phone}/transactions` | GET | Historique des transactions |
| `/api/wallets/transfer` | POST | Effectuer un transfert |
| `/api/external/factures/{fournisseur}` | GET | Factures impayées |
| `/api/wallets/pay-factures` | POST | Payer des factures |

## Lancer le projet

```bash
# Installer les dépendances
flutter pub get

# Lancer en mode debug
flutter run

# Générer l'APK release
flutter build apk --release
```

L'APK se trouve dans : `build/app/outputs/flutter-apk/app-release.apk`
