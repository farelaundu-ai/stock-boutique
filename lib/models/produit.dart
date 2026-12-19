import 'mouvement.dart';

/// Un produit de la boutique avec son historique de mouvements.
///
/// RÈGLES MÉTIER (testées dans test/produit_test.dart) :
///  1. stock actuel = somme des entrées - somme des sorties ;
///  2. alerte « stock bas » quand stock actuel <= seuil d'alerte ;
///  3. une sortie ne peut jamais dépasser le stock disponible.
class Produit {
  final String id;
  final String nom;
  final int seuilAlerte;
  final List<Mouvement> mouvements;

  Produit({
    required this.id,
    required this.nom,
    required this.seuilAlerte,
    List<Mouvement>? mouvements,
  }) : mouvements = mouvements ?? [];

  /// Règle 1 : calcul du stock actuel.
  int get stockActuel {
    var total = 0;
    for (final m in mouvements) {
      total += m.type == TypeMouvement.entree ? m.quantite : -m.quantite;
    }
    return total;
  }

  /// Règle 2 : alerte quand le stock est bas.
  bool get stockBas => stockActuel <= seuilAlerte;

  void ajouterEntree(int quantite, {DateTime? date}) {
    if (quantite <= 0) {
      throw ArgumentError('La quantité doit être supérieure à 0');
    }
    mouvements.add(Mouvement(
      type: TypeMouvement.entree,
      quantite: quantite,
      date: date ?? DateTime.now(),
    ));
  }

  /// Règle 3 : on ne peut pas sortir plus que le stock disponible.
  void ajouterSortie(int quantite, {DateTime? date}) {
    if (quantite <= 0) {
      throw ArgumentError('La quantité doit être supérieure à 0');
    }
    if (quantite > stockActuel) {
      throw ArgumentError(
          'Stock insuffisant : il reste seulement $stockActuel unité(s)');
    }
    mouvements.add(Mouvement(
      type: TypeMouvement.sortie,
      quantite: quantite,
      date: date ?? DateTime.now(),
    ));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nom': nom,
        'seuilAlerte': seuilAlerte,
        'mouvements': mouvements.map((m) => m.toJson()).toList(),
      };

  factory Produit.fromJson(Map<String, dynamic> json) => Produit(
        id: json['id'] as String,
        nom: json['nom'] as String,
        seuilAlerte: json['seuilAlerte'] as int,
        mouvements: (json['mouvements'] as List<dynamic>)
            .map((m) => Mouvement.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}
