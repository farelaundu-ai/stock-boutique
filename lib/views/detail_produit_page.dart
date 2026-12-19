import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/mouvement.dart';
import '../models/produit.dart';
import '../viewmodels/stock_viewmodel.dart';
import 'validateurs.dart';

/// Écran 3 : stock actuel, entrées/sorties et historique d'un produit.
class DetailProduitPage extends StatefulWidget {
  final String produitId;

  const DetailProduitPage({super.key, required this.produitId});

  @override
  State<DetailProduitPage> createState() => _DetailProduitPageState();
}

class _DetailProduitPageState extends State<DetailProduitPage> {
  final _formKey = GlobalKey<FormState>();
  final _quantiteCtrl = TextEditingController();

  @override
  void dispose() {
    _quantiteCtrl.dispose();
    super.dispose();
  }

  String _formaterDate(DateTime d) {
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.day)}/${deux(d.month)}/${d.year} '
        '${deux(d.hour)}:${deux(d.minute)}';
  }

  Future<void> _valider(TypeMouvement type) async {
    if (!_formKey.currentState!.validate()) return;
    final quantite = int.parse(_quantiteCtrl.text.trim());
    final erreur = await context
        .read<StockViewModel>()
        .enregistrerMouvement(widget.produitId, type, quantite);
    if (!mounted) return;
    if (erreur != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erreur)));
    } else {
      _quantiteCtrl.clear();
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _supprimer(Produit produit) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce produit ?'),
        content: Text('« ${produit.nom} » et son historique seront effacés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme != true || !mounted) return;
    final vm = context.read<StockViewModel>();
    Navigator.pop(context);
    await vm.supprimerProduit(produit.id);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<StockViewModel>();
    final produit = vm.trouver(widget.produitId);
    if (produit == null) return const Scaffold(body: SizedBox.shrink());

    final historique = produit.mouvements.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(produit.nom),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _supprimer(produit),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: produit.stockBas
                  ? Colors.red.shade100
                  : Colors.green.shade100,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Stock actuel : ${produit.stockActuel}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (produit.stockBas)
                      const Text(
                        'STOCK BAS',
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _quantiteCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantité',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => validerEntier(v, minimum: 1),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _valider(TypeMouvement.entree),
                    icon: const Icon(Icons.add),
                    label: const Text('Entrée'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _valider(TypeMouvement.sortie),
                    icon: const Icon(Icons.remove),
                    label: const Text('Sortie'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Historique', style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            Expanded(
              child: historique.isEmpty
                  ? const Center(child: Text('Aucun mouvement'))
                  : ListView.builder(
                      itemCount: historique.length,
                      itemBuilder: (context, i) {
                        final m = historique[i];
                        final entree = m.type == TypeMouvement.entree;
                        return ListTile(
                          dense: true,
                          leading: Icon(
                            entree ? Icons.arrow_downward : Icons.arrow_upward,
                            color: entree ? Colors.green : Colors.orange,
                          ),
                          title: Text(
                              '${entree ? 'Entrée' : 'Sortie'} de ${m.quantite}'),
                          subtitle: Text(_formaterDate(m.date)),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
