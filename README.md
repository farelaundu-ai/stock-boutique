# Stock Boutique

Application Flutter de gestion du stock d'une petite boutique.
TP de Programmation Mobile : L3 Informatique, Université de Kinshasa (2026-2027).
Titulaire : Prof. Justin Nduhura.

## Groupe

| Nom | Postnom | Rôle |
| --- | --- | --- |
| *À compléter* | | |
| *À compléter* | | |
| *À compléter* | | |

## Sujet

**Sujet 10 : Stock d'une petite boutique.** Produits, entrées et sorties de stock.

Règles métier testées :
1. stock actuel = somme des entrées − somme des sorties ;
2. alerte « stock bas » quand le stock est inférieur ou égal au seuil d'alerte ;
3. une sortie ne peut pas dépasser le stock disponible.

## Fonctionnalités

- Liste des produits avec indicateur d'alerte (rouge = stock bas) ;
- Formulaire d'ajout de produit avec validation ;
- Fiche produit : entrées, sorties, historique, suppression ;
- Données conservées après fermeture de l'application (`shared_preferences`).

## Architecture MVVM

```
lib/
├── models/       Produit, Mouvement : données et règles métier
├── services/     StockRepository : sauvegarde sur le téléphone
├── viewmodels/   StockViewModel : état + logique (ChangeNotifier)
└── views/        Écrans : liste, ajout, détail
```

- **Model** : décrit un produit, calcule le stock et l'alerte.
- **ViewModel** : appelle le Model, sauvegarde, prévient les vues des changements.
- **View** : affiche l'état du ViewModel et lui transmet les actions de l'utilisateur.
  Elle ne contient aucune règle métier.

## Captures d'écran

*À ajouter : liste des produits, formulaire d'ajout, fiche produit.*

## Lancer le projet

```bash
flutter pub get
flutter run          # lancer sur téléphone ou émulateur
flutter test         # lancer les tests unitaires
flutter build apk --release
```

Sans Flutter en local : le fichier `.github/workflows/build.yml` lance les tests et
construit l'APK automatiquement sur GitHub (onglet **Actions**).

## APK

Téléchargeable dans la page **Releases** du dépôt.
