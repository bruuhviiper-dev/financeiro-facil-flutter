import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Resultado de uma conversão guardada no histórico.
class ConversaoHistorico {
  ConversaoHistorico({
    required this.moeda,
    required this.valorOrigem,
    required this.valorBrl,
    required this.data,
  });

  final String moeda;
  final double valorOrigem;
  final double valorBrl;
  final DateTime data;

  Map<String, dynamic> toJson() => {
        'moeda': moeda,
        'valorOrigem': valorOrigem,
        'valorBrl': valorBrl,
        'data': data.toIso8601String(),
      };

  static ConversaoHistorico fromJson(Map<String, dynamic> j) =>
      ConversaoHistorico(
        moeda: j['moeda'] as String,
        valorOrigem: (j['valorOrigem'] as num).toDouble(),
        valorBrl: (j['valorBrl'] as num).toDouble(),
        data: DateTime.parse(j['data'] as String),
      );
}

/// Consome cotações gratuitas e mantém histórico local.
class CambioService {
  CambioService._();
  static final CambioService instance = CambioService._();

  static const _moedas = ['USD', 'EUR', 'GBP', 'ARS', 'BTC'];
  static const _histKey = 'cambio_historico';

  /// Retorna quantos REAIS vale 1 unidade de cada moeda suportada.
  /// Ex: { 'USD': 5.45, 'EUR': 5.90, 'BTC': 350000.0 }
  Future<Map<String, double>> buscarTaxas() async {
    final resultado = <String, double>{};

    // Moedas fiduciárias — base BRL
    try {
      final resp = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/BRL'))
          .timeout(const Duration(seconds: 12));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final rates = (data['rates'] as Map<String, dynamic>?) ?? {};
        for (final m in ['USD', 'EUR', 'GBP', 'ARS']) {
          final r = (rates[m] as num?)?.toDouble();
          if (r != null && r > 0) {
            // rates[m] = quanto de M vale 1 BRL → invertido = BRL por 1 M
            resultado[m] = 1 / r;
          }
        }
      }
    } catch (_) {
      // Falha de rede: retorna o que conseguiu (possivelmente vazio)
    }

    // Bitcoin — via Coinbase (sem chave)
    try {
      final resp = await http
          .get(Uri.parse(
              'https://api.coinbase.com/v2/exchange-rates?currency=BTC'))
          .timeout(const Duration(seconds: 12));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final rates =
            (data['data']?['rates'] as Map<String, dynamic>?) ?? {};
        final brl = double.tryParse(rates['BRL']?.toString() ?? '');
        if (brl != null && brl > 0) resultado['BTC'] = brl;
      }
    } catch (_) {}

    return resultado;
  }

  List<String> get moedasSuportadas => _moedas;

  // ── Histórico ────────────────────────────────────────────────────────────────

  Future<void> salvarConversao(ConversaoHistorico c) async {
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList(_histKey) ?? [];
    lista.insert(0, jsonEncode(c.toJson()));
    // Mantém apenas as 20 conversões mais recentes
    await prefs.setStringList(_histKey, lista.take(20).toList());
  }

  Future<List<ConversaoHistorico>> historico() async {
    final prefs = await SharedPreferences.getInstance();
    final lista = prefs.getStringList(_histKey) ?? [];
    return lista
        .map((s) =>
            ConversaoHistorico.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> limparHistorico() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_histKey);
  }
}
