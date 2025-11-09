# OMPay Mobile

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue.svg)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.0-blue.svg)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Application mobile Flutter pour la gestion et le transfert d'argent via mobile - OMPay. Une solution complète de paiement mobile conçue pour l'Afrique de l'Ouest, offrant des transferts sécurisés, des paiements instantanés et une gestion avancée du portefeuille.

## 📋 Table des matières

- [Fonctionnalités](#-fonctionnalités)
- [Architecture](#-architecture)
- [Technologies utilisées](#-technologies-utilisées)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Utilisation](#-utilisation)
- [Tests](#-tests)
- [Structure du projet](#-structure-du-projet)
- [API et intégrations](#-api-et-intégrations)
- [Sécurité](#-sécurité)
- [Contribution](#-contribution)
- [Licence](#-licence)
- [Contact](#-contact)

## ✨ Fonctionnalités

### 🔐 Authentification
- Connexion/inscription sécurisée
- Vérification OTP par SMS
- Authentification biométrique (empreinte digitale/face ID)
- Gestion des sessions utilisateur

### 💰 Gestion du portefeuille
- Consultation du solde en temps réel
- Historique des transactions
- Recharges de compte
- Gestion des méthodes de paiement

### 🔄 Transactions
- Transferts d'argent instantanés
- Paiements de factures et services
- Scanner QR code pour paiements rapides
- Historique détaillé des transactions
- Suivi du statut des transactions

### 👥 Gestion des utilisateurs
- Profils utilisateur complets
- Gestion des bénéficiaires
- Contacts intégrés
- Vérification d'identité

### 🏪 Mode Agent
- Interface dédiée pour les agents OMPay
- Gestion des transactions clients
- Validation des opérations
- Rapports d'activité

### ⚙️ Paramètres et sécurité
- Modification du profil
- Changement de mot de passe
- Paramètres de sécurité
- Gestion des notifications
- Mode sombre/clair

### 📱 Interface utilisateur
- Design Material Design 3
- Interface adaptative (mobile/tablette)
- Animations fluides avec Lottie
- Support multilingue (préparé)
- Accessibilité

## 🏗️ Architecture

Le projet suit une architecture modulaire et scalable :

```
lib/
├── core/                    # Logique métier centrale
│   ├── constants/          # Constantes de l'application
│   ├── models/             # Modèles de données
│   ├── providers/          # State management (Riverpod)
│   ├── services/           # Services métier
│   ├── theme/              # Thème et styles
│   └── utils/              # Utilitaires
├── features/               # Fonctionnalités métier
│   ├── auth/               # Authentification
│   ├── dashboard/          # Tableau de bord
│   ├── transactions/       # Transactions
│   ├── wallet/             # Portefeuille
│   ├── agent/              # Mode agent
│   ├── settings/           # Paramètres
│   ├── notifications/      # Notifications
│   ├── support/            # Support
│   ├── onboarding/         # Introduction
│   └── splash/             # Écran de démarrage
└── shared/                 # Composants partagés
    ├── extensions/         # Extensions Dart
    ├── routes/             # Configuration des routes
    ├── services/           # Services partagés
    └── widgets/            # Composants UI réutilisables
```

### Patterns utilisés
- **MVVM** avec séparation claire des responsabilités
- **Repository Pattern** pour l'accès aux données
- **Provider Pattern** avec Riverpod pour la gestion d'état
- **Clean Architecture** principles

## 🛠️ Technologies utilisées

### Framework principal
- **Flutter** 3.9.2+ - Framework UI cross-platform
- **Dart** 3.0+ - Langage de programmation

### Gestion d'état
- **Flutter Riverpod** 2.5.1 - State management réactif

### Réseau et API
- **Dio** 5.4.3+1 - Client HTTP avancé
- **Connectivity Plus** 6.0.3 - Vérification de connectivité

### Stockage et sécurité
- **Shared Preferences** 2.2.3 - Stockage local léger
- **Flutter Secure Storage** 9.2.2 - Stockage sécurisé (clés, tokens)
- **Local Auth** 2.3.0 - Authentification biométrique

### UI/UX
- **Material Design 3** - Design system Google
- **Lottie** 3.1.2 - Animations vectorielles
- **Lucide Icons** 0.257.0 - Icônes modernes

### Fonctionnalités spécifiques
- **QR Flutter** 4.1.0 - Génération de QR codes
- **Mobile Scanner** 5.2.3 - Scanner QR code
- **Image Picker** 1.1.2 - Sélection d'images
- **Intl** 0.20.2 - Internationalisation

### Développement
- **Flutter Lints** 5.0.0 - Analyse statique du code
- **Mockito** 5.4.4 - Framework de mocking pour tests
- **Build Runner** 2.4.9 - Génération de code

## 🚀 Installation

### Prérequis
- **Flutter SDK** 3.9.2 ou supérieur
- **Dart SDK** 3.0 ou supérieur
- **Android Studio** (pour développement Android)
- **Xcode** 13+ (pour développement iOS - macOS uniquement)
- **Git** pour le contrôle de version

### Installation des dépendances
```bash
# Cloner le repository
git clone https://github.com/votre-organisation/ompay-mobile.git
cd ompay-mobile

# Installer les dépendances Flutter
flutter pub get

# Installer les dépendances CocoaPods (iOS uniquement)
cd ios && pod install && cd ..
```

### Configuration de l'environnement
```bash
# Vérifier l'installation Flutter
flutter doctor

# Générer les fichiers de configuration automatique
flutter pub run build_runner build
```

## ⚙️ Configuration

### Configuration Android
1. Modifier `android/app/build.gradle.kts` :
   ```kotlin
   android {
       namespace = "com.ompay.mobile"  // Remplacer l'exemple
       defaultConfig {
           applicationId = "com.ompay.mobile"  // Remplacer l'exemple
       }
   }
   ```

2. Configurer la signature de production dans `android/app/build.gradle.kts`

### Configuration iOS
1. Modifier `ios/Runner.xcodeproj/project.pbxproj` :
   - Changer le PRODUCT_BUNDLE_IDENTIFIER
   - Configurer les capacités (NFC si nécessaire)

2. Configurer les certificats de développement Apple

### Variables d'environnement
Créer un fichier `.env` à la racine :
```env
API_BASE_URL=https://api.ompay.com
API_KEY=votre_api_key
ENCRYPTION_KEY=votre_cle_chiffrement
```

### Configuration des assets
Les assets sont configurés dans `pubspec.yaml` :
```yaml
assets:
  - assets/images/
  - assets/icons/
  - assets/logos/
```

## 📱 Utilisation

### Démarrage de l'application
```bash
# Mode debug
flutter run

# Mode release
flutter run --release

# Spécifier une plateforme
flutter run -d android
flutter run -d ios
```

### Build de production
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (macOS uniquement)
flutter build ios --release
```

### Fonctionnalités principales

#### Authentification
- **Première utilisation** : Écran d'onboarding
- **Connexion** : Numéro de téléphone + OTP
- **Sécurité** : Biométrie disponible

#### Transactions
- **Transfert** : Sélectionner bénéficiaire → montant → confirmation
- **Paiement** : Scanner QR ou saisir référence
- **Historique** : Liste filtrable des transactions

#### Portefeuille
- **Solde** : Mise à jour en temps réel
- **Recharge** : Via mobile money ou carte bancaire
- **Historique** : Détails de toutes les opérations

## 🧪 Tests

### Tests unitaires
```bash
flutter test test/unit_tests_test.dart
```

### Tests de widgets
```bash
flutter test test/widget_test.dart
```

### Tests d'intégration
```bash
flutter test integration_test/
```

### Couverture de tests
```bash
flutter test --coverage
# Générer le rapport HTML
genhtml coverage/lcov.info -o coverage/html
```

### Tests manuels
- Tests sur différents appareils
- Tests de performance
- Tests de sécurité
- Tests d'accessibilité

## 📁 Structure du projet

```
ompay-mobile/
├── android/                 # Configuration Android native
├── ios/                     # Configuration iOS native
├── lib/                     # Code source Flutter
├── assets/                  # Ressources statiques
│   ├── images/             # Images de l'application
│   ├── icons/              # Icônes personnalisées
│   └── logos/              # Logos et branding
├── fonts/                   # Polices personnalisées
├── test/                    # Tests unitaires et widgets
├── integration_test/        # Tests d'intégration
├── .vscode/                 # Configuration VS Code
├── analysis_options.yaml    # Configuration de l'analyse statique
├── pubspec.yaml            # Configuration Flutter
└── README.md               # Cette documentation
```

## 🔗 API et intégrations

### Endpoints principaux
- `POST /auth/login` - Authentification
- `POST /auth/verify-otp` - Vérification OTP
- `GET /user/profile` - Profil utilisateur
- `POST /transactions/transfer` - Transfert d'argent
- `GET /transactions/history` - Historique des transactions
- `POST /wallet/recharge` - Recharge de portefeuille

### Services externes
- **Orange Money API** - Intégration mobile money
- **Firebase** - Notifications push
- **Stripe/PayPal** - Paiements internationaux
- **SMS Gateway** - Envoi d'OTP

### Gestion des erreurs
- Gestion des erreurs réseau
- Retry automatique pour les échecs temporaires
- Messages d'erreur utilisateur-friendly
- Logging des erreurs pour debugging

## 🔒 Sécurité

### Chiffrement
- **AES-256** pour les données sensibles
- **RSA** pour l'échange de clés
- Stockage sécurisé avec KeyStore (Android) / Keychain (iOS)

### Authentification
- **JWT** pour l'authentification API
- **Refresh tokens** avec rotation automatique
- **Session timeout** configurable

### Conformité
- **PCI DSS** pour les paiements
- **RGPD** pour la protection des données
- **ISO 27001** standards de sécurité

### Mesures de sécurité
- **Certificate pinning** pour les appels API
- **Root detection** basique
- **Jailbreak detection** (iOS)
- **Rate limiting** côté client

## 🤝 Contribution

### Processus de contribution
1. **Fork** le projet
2. Créer une **branche feature** (`git checkout -b feature/nouvelle-fonctionnalite`)
3. **Commit** vos changements (`git commit -m 'Ajout nouvelle fonctionnalité'`)
4. **Push** vers la branche (`git push origin feature/nouvelle-fonctionnalite`)
5. Ouvrir une **Pull Request**

### Standards de code
- Suivre les [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Utiliser `flutter analyze` pour vérifier le code
- Écrire des tests pour toute nouvelle fonctionnalité
- Documenter les APIs publiques

### Branches
- `main` - Code de production stable
- `develop` - Développement actif
- `feature/*` - Nouvelles fonctionnalités
- `bugfix/*` - Corrections de bugs
- `release/*` - Préparation des releases

## 📄 Licence

Ce projet est sous licence MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 📞 Contact

**OMPay**
- Site web : [https://ompay.com](https://ompay.com)
- Email : contact@ompay.com
- Support : support@ompay.com

**Équipe de développement**
- Lead Developer : [Votre nom]
- Email : dev@ompay.com

---

**Note** : Cette documentation est maintenue à jour avec le code. Pour les dernières modifications, consultez le changelog du projet.
