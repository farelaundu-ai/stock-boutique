import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/produit.dart';

/// Contrat de stockage : le ViewModel ne connaît que cette interface,
/// ce qui permet de la remplacer par une version « mémoire » dans les tests.
abstract class StockRepository {
  Future<List<Produit>> charger();
  Future<void> sauvegarder(List<Produit> produits);
}

/// Stockage réel sur le téléphone avec shared_preferences (données en JSON).
class SharedPrefsStockRepository implements StockRepository {
  static const _cle = 'produits';

  @override
  Future<List<Produit>> charger() async {
    final prefs = await SharedPreferences.getInstance();
    final texte = prefs.getString(_cle);
    if (texte == null) return [];
    final liste = jsonDecode(texte) as List<dynamic>;
    return liste
        .map((e) => Produit.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> sauvegarder(List<Produit> produits) async {
    final prefs = await SharedPreferences.getInstance();
    final texte = jsonEncode(produits.map((p) => p.toJson()).toList());
    await prefs.setString(_cle, texte);
  }
}
