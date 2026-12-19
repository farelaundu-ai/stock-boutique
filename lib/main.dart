import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/stock_repository.dart';
import 'viewmodels/stock_viewmodel.dart';
import 'views/home_page.dart';

void main() {
  runApp(const StockBoutiqueApp());
}

class StockBoutiqueApp extends StatelessWidget {
  const StockBoutiqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Le ViewModel reçoit le dépôt réel, puis charge les données sauvegardées.
      create: (_) => StockViewModel(SharedPrefsStockRepository())..charger(),
      child: MaterialApp(
        title: 'Stock Boutique',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const HomePage(),
      ),
    );
  }
}
