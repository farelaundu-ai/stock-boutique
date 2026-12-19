import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stock_boutique/models/produit.dart';
import 'package:stock_boutique/views/validateurs.dart';

void main() {
  group('Règle : stock actuel', () {
    test('stock = entrées - sorties', () {
      final p = Produit(id: '1', nom: 'Savon', seuilAlerte: 2);
      p.ajouterEntree(10);
      p.ajouterEntree(5);
      p.ajouterSortie(4);
      expect(p.stockActuel, 11);
    });

    test('un produit sans mouvement a un stock de 0', () {
      final p = Produit(id: '1', nom: 'Savon', seuilAlerte: 2);
      expect(p.stockActuel, 0);
    });

    test('une sortie supérieure au stock est refusée', () {
      final p = Produit(id: '1', nom: 'Savon', seuilAlerte: 2);
      p.ajouterEntree(3);
      expect(() => p.ajouterSortie(4), throwsArgumentError);
      expect(p.stockActuel, 3); // le stock n'a pas changé
    });

    test('une quantité nulle ou négative est refusée', () {
      final p = Produit(id: '1', nom: 'Savon', seuilAlerte: 2);
      expect(() => p.ajouterEntree(0), throwsArgumentError);
      expect(() => p.ajouterEntree(-3), throwsArgumentError);
    });
  });

  group('Règle : alerte de stock bas', () {
    test('alerte quand le stock est inférieur au seuil', () {
      final p = Produit(id: '1', nom: 'Riz', seuilAlerte: 5);
      p.ajouterEntree(3);
      expect(p.stockBas, isTrue);
    });

    test('alerte quand le stock est égal au seuil', () {
      final p = Produit(id: '1', nom: 'Riz', seuilAlerte: 5);
      p.ajouterEntree(5);
      expect(p.stockBas, isTrue);
    });

    test('pas d\'alerte quand le stock dépasse le seuil', () {
      final p = Produit(id: '1', nom: 'Riz', seuilAlerte: 5);
      p.ajouterEntree(6);
      expect(p.stockBas, isFalse);
    });

    test('l\'alerte se déclenche après une sortie', () {
      final p = Produit(id: '1', nom: 'Riz', seuilAlerte: 5);
      p.ajouterEntree(10);
      expect(p.stockBas, isFalse);
      p.ajouterSortie(6);
      expect(p.stockBas, isTrue);
    });
  });

  group('Sauvegarde JSON', () {
    test('un produit survit à la conversion en JSON', () {
      final p = Produit(id: 'a', nom: 'Sucre', seuilAlerte: 3);
      p.ajouterEntree(8);
      p.ajouterSortie(2);
      final copie = Produit.fromJson(jsonDecode(jsonEncode(p.toJson())));
      expect(copie.nom, 'Sucre');
      expect(copie.stockActuel, 6);
      expect(copie.mouvements.length, 2);
    });
  });

  group('Validation du formulaire', () {
    test('refuse vide, texte et valeur trop petite', () {
      expect(validerEntier('', minimum: 1), isNotNull);
      expect(validerEntier('abc', minimum: 1), isNotNull);
      expect(validerEntier('0', minimum: 1), isNotNull);
    });

    test('accepte un entier valide', () {
      expect(validerEntier('5', minimum: 1), isNull);
      expect(validerEntier('0', minimum: 0), isNull);
    });
  });
}
