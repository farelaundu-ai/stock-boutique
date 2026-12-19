import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/stock_viewmodel.dart';
import 'validateurs.dart';

/// Écran 2 : formulaire (avec validation) pour ajouter un produit.
class AjoutProduitPage extends StatefulWidget {
  const AjoutProduitPage({super.key});

  @override
  State<AjoutProduitPage> createState() => _AjoutProduitPageState();
}

class _AjoutProduitPageState extends State<AjoutProduitPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _stockCtrl = TextEditingController(text: '0');
  final _seuilCtrl = TextEditingController(text: '5');

  @override
  void dispose() {
    _nomCtrl.dispose();
    _stockCtrl.dispose();
    _seuilCtrl.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    final erreur = await context.read<StockViewModel>().ajouterProduit(
          _nomCtrl.text,
          int.parse(_seuilCtrl.text.trim()),
          stockInitial: int.parse(_stockCtrl.text.trim()),
        );
    if (!mounted) return;
    if (erreur != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erreur)));
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau produit')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nom du produit',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Le nom est obligatoire'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock initial',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => validerEntier(v, minimum: 0),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _seuilCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Seuil d'alerte (stock bas)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) => validerEntier(v, minimum: 0),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _enregistrer,
                icon: const Icon(Icons.save),
                label: const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
