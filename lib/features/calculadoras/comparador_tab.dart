import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../shared/widgets/medium_rectangle_ad_widget.dart';

/// Comparador de investimentos exibido como aba dentro de Calculadoras.
/// Compara CDB, LCI/LCA, Tesouro Selic e Poupança para um valor e prazo.
class ComparadorTab extends StatefulWidget {
  const ComparadorTab({super.key});

  @override
  State<ComparadorTab> createState() => _ComparadorTabState();
}

class _ComparadorTabState extends State<ComparadorTab> {
  final _capitalCtrl = TextEditingController();
  final _mesesCtrl = TextEditingController();
  final _cdiCtrl = TextEditingController(text: '13.75');
  final _selicCtrl = TextEditingController(text: '13.75');

  List<_Resultado> _resultados = [];
  final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  void dispose() {
    _capitalCtrl.dispose();
    _mesesCtrl.dispose();
    _cdiCtrl.dispose();
    _selicCtrl.dispose();
    super.dispose();
  }

  void _comparar() {
    final capital = double.tryParse(_capitalCtrl.text.replaceAll(',', '.')) ?? 0;
    final meses = int.tryParse(_mesesCtrl.text) ?? 0;
    final cdi = (double.tryParse(_cdiCtrl.text.replaceAll(',', '.')) ?? 0) / 100;
    final selic =
        (double.tryParse(_selicCtrl.text.replaceAll(',', '.')) ?? 0) / 100;

    if (capital <= 0 || meses <= 0 || cdi <= 0 || selic <= 0) return;

    final ir = _aliquotaIR(meses);

    final cdbBruto = capital * pow(1 + cdi / 12, meses);
    final cdbLiquido = cdbBruto - (cdbBruto - capital) * ir;

    final lciLiquido = capital * pow(1 + cdi * 0.9 / 12, meses);

    final taxaTes = selic * 0.995;
    const taxaCustodia = 0.002;
    final tesBruto = capital * pow(1 + taxaTes / 12, meses);
    final tesCustodia = capital * (pow(1 + taxaCustodia, meses / 12) - 1);
    final tesLiquido = tesBruto - tesCustodia - (tesBruto - capital) * ir;

    final taxaPoupanca = selic > 0.085 ? selic * 0.7 : 0.005 * 12;
    final poupancaLiquido = capital * pow(1 + taxaPoupanca / 12, meses);

    setState(() {
      _resultados = [
        _Resultado('CDB (100% CDI)', cdbLiquido, capital,
            'IR ${(ir * 100).toStringAsFixed(1)}%', Colors.blue),
        _Resultado('LCI / LCA (90% CDI)', lciLiquido, capital, 'Isento de IR',
            Colors.green),
        _Resultado('Tesouro Selic', tesLiquido, capital,
            'IR ${(ir * 100).toStringAsFixed(1)}% + custódia', Colors.orange),
        _Resultado('Poupança', poupancaLiquido, capital, 'Isenta de IR',
            Colors.purple),
      ]..sort((a, b) => b.liquido.compareTo(a.liquido));
    });
  }

  double _aliquotaIR(int meses) {
    if (meses <= 6) return 0.225;
    if (meses <= 12) return 0.20;
    if (meses <= 24) return 0.175;
    return 0.15;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Comparador de Investimentos',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text('Compare CDB, LCI/LCA, Tesouro Selic e Poupança.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline)),
        const SizedBox(height: 16),
        _campo(_capitalCtrl, 'Capital a investir (R\$)', 'ex: 10000'),
        const SizedBox(height: 12),
        _campo(_mesesCtrl, 'Prazo (meses)', 'ex: 12'),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _campo(_cdiCtrl, 'CDI % a.a.', '13.75')),
          const SizedBox(width: 12),
          Expanded(child: _campo(_selicCtrl, 'Selic % a.a.', '13.75')),
        ]),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _comparar,
          icon: const Icon(Icons.compare_arrows),
          label: const Text('Comparar'),
        ),
        if (_resultados.isNotEmpty) ...[
          const SizedBox(height: 20),
          ..._resultados.asMap().entries.map((e) => _ResultadoCard(
                resultado: e.value,
                posicao: e.key + 1,
                melhor: _resultados.first.liquido,
                currency: _currency,
              )),
          const MediumRectangleAdWidget(),
        ],
      ],
    );
  }

  Widget _campo(TextEditingController c, String label, String hint) => TextField(
        controller: c,
        decoration: InputDecoration(labelText: label, hintText: hint),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      );
}

class _Resultado {
  _Resultado(this.nome, this.liquido, this.capital, this.nota, this.cor);
  final String nome;
  final double liquido;
  final double capital;
  final String nota;
  final Color cor;
  double get rendimentoPct => capital > 0 ? (liquido / capital - 1) * 100 : 0;
}

class _ResultadoCard extends StatelessWidget {
  const _ResultadoCard({
    required this.resultado,
    required this.posicao,
    required this.melhor,
    required this.currency,
  });

  final _Resultado resultado;
  final int posicao;
  final double melhor;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final isBest = posicao == 1;
    final barPct = melhor > 0 ? resultado.liquido / melhor : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: isBest
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: resultado.cor, width: 2))
          : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: resultado.cor.withOpacity(0.15),
                child: Text('$posicao',
                    style: TextStyle(
                        color: resultado.cor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(resultado.nome,
                      style: const TextStyle(fontWeight: FontWeight.bold))),
              if (isBest)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: resultado.cor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Melhor',
                      style: TextStyle(
                          color: resultado.cor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: barPct.toDouble(),
                minHeight: 8,
                backgroundColor: resultado.cor.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation(resultado.cor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Líquido: ${currency.format(resultado.liquido)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('+${resultado.rendimentoPct.toStringAsFixed(2)}%',
                    style: TextStyle(
                        color: resultado.cor, fontWeight: FontWeight.w600)),
              ],
            ),
            Text(resultado.nota,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline)),
          ],
        ),
      ),
    );
  }
}
