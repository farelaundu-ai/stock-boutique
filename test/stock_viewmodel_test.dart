import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stock_boutique/models/mouvement.dart';
import 'package:stock_boutique/models/produit.dart';
import 'package:stock_boutique/services/stock_repository.dart';
import 'package:stock_boutique/viewmodels/stock_viewmodel.dart';

/// Faux dépôt en mémoire : permet de tester sans téléphone.
/// Il stocke du JSON, comme le vrai dépôt.
class DepotMemoire implements StockRepository {
  String _contenu = '[]';

  @override
  Future<List<Produit>> charger() async {
    final liste = jsonDecode(_contenu) as List<dynamic>;
    return liste
        .map((e) => Produit.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> sauvegarder(List<Produit> produits) async {
    _contenu = jsonEncode(produits.map((p) => p.toJson()).toList());
  }
}

void main() {
  late DepotMemoire depot;
  late StockViewModel vm;

  setUp(() async {
    depot = DepotMemoire();
    vm = StockViewModel(depot);
    await vm.charger();
  });

  test('ajouter un produit avec un stock initial', () async {
    final erreur = await vm.ajouterProduit('Savon', 3, stockInitial: 10);
    expect(erreur, isNull);
    expect(vm.produits.length, 1);
    expect(vm.produits.first.stockActuel, 10);
  });

  test('un produit en double est refusé', () async {
    await vm.ajouterProduit('Savon', 3);
    final erreur = await vm.ajouterProduit('savon', 3);
    expect(erreur, isNotNull);
    expect(vm.produits.length, 1);
  });

  test('une sortie trop grande renvoie un message et ne change rien',
      () async {
    await vm.ajouterProduit('Riz', 2, stockInitial: 5);
    final id = vm.produits.first.id;
    final erreur = await vm.enregistrerMouvement(id, TypeMouvement.sortie, 9);
    expect(erreur, isNotNull);
    expect(vm.produits.first.stockActuel, 5);
  });

  test('la liste des produits en alerte est correcte', () async {
    await vm.ajouterProduit('Riz', 5, stockInitial: 3); // bas
    await vm.ajouterProduit('Sucre', 5, stockInitial: 20); // normal
    expect(vm.produitsEnAlerte.length, 1);
    expect(vm.produitsEnAlerte.first.nom, 'Riz');
  });

  test('les données sont retrouvées après redémarrage', () async {
    await vm.ajouterProduit('Huile', 2, stockInitial: 7);
    final id = vm.produits.first.id;
    await vm.enregistrerMouvement(id, TypeMouvement.sortie, 2);

    // On simule la fermeture puis la réouverture de l'application.
    final vm2 = StockViewModel(depot);
    await vm2.charger();
    expect(vm2.produits.length, 1);
    expect(vm2.produits.first.stockActuel, 5);
  });
}
