import 'package:flutter/foundation.dart';

import '../models/mouvement.dart';
import '../models/produit.dart';
import '../services/stock_repository.dart';

/// ViewModel : contient l'état et la logique de l'écran.
/// Les vues l'observent (ChangeNotifier) et l'appellent pour agir.
/// Les méthodes qui peuvent échouer renvoient un message d'erreur,
/// ou null si tout s'est bien passé.
class StockViewModel extends ChangeNotifier {
  final StockRepository _repository;

  StockViewModel(this._repository);

  List<Produit> _produits = [];
  bool _chargement = true;

  List<Produit> get produits => List.unmodifiable(_produits);
  bool get chargement => _chargement;
  List<Produit> get produitsEnAlerte =>
      _produits.where((p) => p.stockBas).toList();

  Future<void> charger() async {
    _produits = await _repository.charger();
    _chargement = false;
    notifyListeners();
  }

  Produit? trouver(String id) {
    for (final p in _produits) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<String?> ajouterProduit(
    String nom,
    int seuil, {
    int stockInitial = 0,
  }) async {
    final nomPropre = nom.trim();
    if (nomPropre.isEmpty) return 'Le nom est obligatoire';
    if (_produits.any((p) => p.nom.toLowerCase() == nomPropre.toLowerCase())) {
      return 'Ce produit existe déjà';
    }
    if (seuil < 0) return 'Le seuil ne peut pas être négatif';
    if (stockInitial < 0) return 'Le stock initial ne peut pas être négatif';

    final produit = Produit(
      id: '${DateTime.now().microsecondsSinceEpoch}_${_produits.length}',
      nom: nomPropre,
      seuilAlerte: seuil,
    );
    if (stockInitial > 0) produit.ajouterEntree(stockInitial);
    _produits.add(produit);
    await _sauvegarderEtNotifier();
    return null;
  }

  Future<String?> enregistrerMouvement(
    String id,
    TypeMouvement type,
    int quantite,
  ) async {
    final produit = trouver(id);
    if (produit == null) return 'Produit introuvable';
    try {
      if (type == TypeMouvement.entree) {
        produit.ajouterEntree(quantite);
      } else {
        produit.ajouterSortie(quantite);
      }
    } on ArgumentError catch (e) {
      return e.message.toString();
    }
    await _sauvegarderEtNotifier();
    return null;
  }

  Future<void> supprimerProduit(String id) async {
    _produits.removeWhere((p) => p.id == id);
    await _sauvegarderEtNotifier();
  }

  Future<void> _sauvegarderEtNotifier() async {
    await _repository.sauvegarder(_produits);
    notifyListeners();
  }
}
