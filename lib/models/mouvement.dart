/// Type d'un mouvement de stock : entrée (achat, réapprovisionnement)
/// ou sortie (vente, perte).
enum TypeMouvement { entree, sortie }

/// Un mouvement de stock : une quantité qui entre ou qui sort à une date.
class Mouvement {
  final TypeMouvement type;
  final int quantite;
  final DateTime date;

  const Mouvement({
    required this.type,
    required this.quantite,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'quantite': quantite,
        'date': date.toIso8601String(),
      };

  factory Mouvement.fromJson(Map<String, dynamic> json) => Mouvement(
        type: TypeMouvement.values.byName(json['type'] as String),
        quantite: json['quantite'] as int,
        date: DateTime.parse(json['date'] as String),
      );
}
