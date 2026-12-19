import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/stock_viewmodel.dart';
import 'ajout_produit_page.dart';
import 'detail_produit_page.dart';

/// Écran 1 : liste des produits avec alerte de stock bas.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StockViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Stock de la boutique')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AjoutProduitPage()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Produit'),
      ),
      body: _corps(context, vm),
    );
  }

  Widget _corps(BuildContext context, StockViewModel vm) {
    if (vm.chargement) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.produits.isEmpty) {
      return const Center(
        child: Text('Aucun produit. Appuyez sur « Produit » pour en ajouter.'),
      );
    }
    final alertes = vm.produitsEnAlerte.length;
    return Column(
      children: [
        if (alertes > 0)
          Container(
            width: double.infinity,
            color: Colors.red.shade100,
            padding: const EdgeInsets.all(12),
            child: Text(
              '⚠ $alertes produit(s) en stock bas',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: vm.produits.length,
            itemBuilder: (context, i) {
              final p = vm.produits[i];
              return ListTile(
                title: Text(p.nom),
                subtitle:
                    Text('Stock : ${p.stockActuel} (seuil : ${p.seuilAlerte})'),
                trailing: p.stockBas
                    ? const Icon(Icons.warning_amber, color: Colors.red)
                    : const Icon(Icons.check_circle_outline,
                        color: Colors.green),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailProduitPage(produitId: p.id),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
