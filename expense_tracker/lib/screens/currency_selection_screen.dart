import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/currency.dart';
import '../providers/currency_provider.dart';

class CurrencySelectionScreen extends StatelessWidget {
  const CurrencySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyProvider = Provider.of<CurrencyProvider>(context);
    final selectedCurrency = currencyProvider.selectedCurrency;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Currency'),
      ),
      body: ListView.builder(
        itemCount: SupportedCurrencies.all.length,
        itemBuilder: (context, index) {
          final currency = SupportedCurrencies.all[index];
          return ListTile(
            title: Text('${currency.name} (${currency.code})'),
            trailing: Text(currency.symbol),
            onTap: () {
              currencyProvider.updateCurrency(currency);
              Navigator.of(context).pop();
            },
            selected: currency.code == selectedCurrency.code,
            selectedTileColor: Theme.of(context).primaryColor.withOpacity(0.1),
          );
        },
      ),
    );
  }
}
