import 'package:flutter/material.dart';
import '../cambio/cambio_screen.dart';
import 'configuracoes_screen.dart';

/// Menu "Mais": agrupa telas secundárias (Câmbio e Configurações).
class MaisScreen extends StatelessWidget {
  const MaisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mais')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.currency_exchange),
            title: const Text('Conversor de Câmbio'),
            subtitle: const Text('USD, EUR, GBP, BTC, ARS → BRL'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CambioScreen())),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configurações'),
            subtitle: const Text('Perfil, tema, backup e exportação'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ConfiguracoesScreen())),
          ),
        ],
      ),
    );
  }
}
