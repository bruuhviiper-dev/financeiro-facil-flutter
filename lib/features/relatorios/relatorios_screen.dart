import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/database/database_helper.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/ad_constants.dart';
import '../../shared/models/lancamento.dart';
import '../../shared/widgets/banner_ad_widget.dart';

enum PeriodoRelatorio { mesAtual, tresMeses, seisMeses, ano }

extension PeriodoLabel on PeriodoRelatorio {
  String get label => switch (this) {
        PeriodoRelatorio.mesAtual => 'Mês atual',
        PeriodoRelatorio.tresMeses => '3 meses',
        PeriodoRelatorio.seisMeses => '6 meses',
        PeriodoRelatorio.ano => 'Ano',
      };
}

class _AggMes {
  _AggMes(this.ano, this.mes);
  final int ano;
  final int mes;
  double receitas = 0;
  double despesas = 0;
  double get saldo => receitas - despesas;
  String get label => DateFormat('MMM', 'pt_BR')
      .format(DateTime(ano, mes))
      .replaceAll('.', '');
}

class RelatoriosScreen extends StatefulWidget {
  const RelatoriosScreen({super.key});

  @override
  State<RelatoriosScreen> createState() => _RelatoriosScreenState();
}

class _RelatoriosScreenState extends State<RelatoriosScreen> {
  PeriodoRelatorio _periodo = PeriodoRelatorio.mesAtual;
  int _touchedIndex = -1;

  bool _carregando = true;
  Map<String, double> _despesasPorCategoria = {};
  double _totalReceitas = 0;
  double _totalDespesas = 0;
  List<_AggMes> _ultimos6Meses = [];

  final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  ({DateTime inicio, DateTime fim}) _intervaloPeriodo() {
    final now = DateTime.now();
    final fim = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return switch (_periodo) {
      PeriodoRelatorio.mesAtual => (
          inicio: DateTime(now.year, now.month, 1),
          fim: fim
        ),
      PeriodoRelatorio.tresMeses => (
          inicio: DateTime(now.year, now.month - 2, 1),
          fim: fim
        ),
      PeriodoRelatorio.seisMeses => (
          inicio: DateTime(now.year, now.month - 5, 1),
          fim: fim
        ),
      PeriodoRelatorio.ano => (inicio: DateTime(now.year, 1, 1), fim: fim),
    };
  }

  Future<void> _carregar() async {
    setState(() => _carregando = true);
    final db = DatabaseHelper.instance;

    // Dados do período selecionado (pizza + totais)
    final intervalo = _intervaloPeriodo();
    final doPeriodo =
        await db.listarPorIntervalo(intervalo.inicio, intervalo.fim);

    final catMap = <String, double>{};
    double rec = 0, desp = 0;
    for (final l in doPeriodo) {
      if (l.tipo == TipoLancamento.despesa) {
        desp += l.valor;
        catMap[l.categoria] = (catMap[l.categoria] ?? 0) + l.valor;
      } else {
        rec += l.valor;
      }
    }

    // Últimos 6 meses (linha + barras) — sempre fixos
    final now = DateTime.now();
    final inicio6 = DateTime(now.year, now.month - 5, 1);
    final do6 = await db.listarPorIntervalo(inicio6, now);
    final buckets = <String, _AggMes>{};
    for (int k = 5; k >= 0; k--) {
      final d = DateTime(now.year, now.month - k, 1);
      buckets['${d.year}-${d.month}'] = _AggMes(d.year, d.month);
    }
    for (final l in do6) {
      final key = '${l.data.year}-${l.data.month}';
      final agg = buckets[key];
      if (agg == null) continue;
      if (l.tipo == TipoLancamento.receita) {
        agg.receitas += l.valor;
      } else {
        agg.despesas += l.valor;
      }
    }

    if (!mounted) return;
    setState(() {
      _despesasPorCategoria = catMap;
      _totalReceitas = rec;
      _totalDespesas = desp;
      _ultimos6Meses = buckets.values.toList();
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Scaffold(
            appBar: AppBar(title: const Text('Relatórios')),
            body: _carregando
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _FiltroPeriodo(
                        atual: _periodo,
                        onChanged: (p) {
                          setState(() => _periodo = p);
                          _carregar();
                        },
                      ),
                      const SizedBox(height: 16),
                      _ResumoCard(
                        receitas: _totalReceitas,
                        despesas: _totalDespesas,
                        currency: _currency,
                      ),
                      const SizedBox(height: 24),
                      // ── Pizza por categoria ──────────────────────────────
                      _Titulo('Despesas por Categoria'),
                      const SizedBox(height: 12),
                      if (_despesasPorCategoria.isEmpty)
                        _SemDados('Nenhuma despesa no período')
                      else ...[
                        SizedBox(height: 220, child: _buildPizza()),
                        const SizedBox(height: 16),
                        _LegendaCategorias(
                            categorias: _despesasPorCategoria,
                            total: _totalDespesas,
                            currency: _currency),
                      ],
                      const SizedBox(height: 28),
                      // ── Linha: evolução do saldo ─────────────────────────
                      _Titulo('Evolução do Saldo (6 meses)'),
                      const SizedBox(height: 12),
                      SizedBox(height: 200, child: _buildLinha()),
                      const SizedBox(height: 28),
                      // ── Barras: receitas vs despesas ─────────────────────
                      _Titulo('Receitas vs Despesas (6 meses)'),
                      const SizedBox(height: 12),
                      SizedBox(height: 220, child: _buildBarras()),
                      const SizedBox(height: 12),
                      _LegendaBarras(),
                    ],
                  ),
          ),
        ),
        const BannerAdWidget(adUnitId: AdConstants.relatoriosBannerAdUnitId),
      ],
    );
  }

  // ── Pizza ──────────────────────────────────────────────────────────────────

  Widget _buildPizza() {
    final entries = _despesasPorCategoria.entries.toList();
    return PieChart(PieChartData(
      pieTouchData: PieTouchData(touchCallback: (event, response) {
        setState(() {
          if (!event.isInterestedForInteractions ||
              response?.touchedSection == null) {
            _touchedIndex = -1;
            return;
          }
          _touchedIndex = response!.touchedSection!.touchedSectionIndex;
        });
      }),
      borderData: FlBorderData(show: false),
      sectionsSpace: 2,
      centerSpaceRadius: 48,
      sections: List.generate(entries.length, (i) {
        final isTouched = i == _touchedIndex;
        final pct =
            _totalDespesas > 0 ? entries[i].value / _totalDespesas * 100 : 0.0;
        return PieChartSectionData(
          color: AppCategorias.cor(entries[i].key),
          value: entries[i].value,
          title: '${pct.toStringAsFixed(0)}%',
          radius: isTouched ? 70 : 55,
          titleStyle: TextStyle(
              fontSize: isTouched ? 14 : 11,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        );
      }),
    ));
  }

  // ── Linha ──────────────────────────────────────────────────────────────────

  Widget _buildLinha() {
    final spots = <FlSpot>[];
    for (int i = 0; i < _ultimos6Meses.length; i++) {
      spots.add(FlSpot(i.toDouble(), _ultimos6Meses[i].saldo));
    }
    final primary = Theme.of(context).colorScheme.primary;

    return LineChart(LineChartData(
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 44)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, _) {
              final i = value.toInt();
              if (i < 0 || i >= _ultimos6Meses.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_ultimos6Meses[i].label,
                    style: const TextStyle(fontSize: 11)),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: primary,
          barWidth: 3,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(show: true, color: primary.withOpacity(0.12)),
        ),
      ],
    ));
  }

  // ── Barras ─────────────────────────────────────────────────────────────────

  Widget _buildBarras() {
    final maxY = _ultimos6Meses.fold<double>(0, (m, a) {
      final localMax = a.receitas > a.despesas ? a.receitas : a.despesas;
      return localMax > m ? localMax : m;
    });

    return BarChart(BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxY == 0 ? 100 : maxY * 1.2,
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles:
            const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 44)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, _) {
              final i = value.toInt();
              if (i < 0 || i >= _ultimos6Meses.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(_ultimos6Meses[i].label,
                    style: const TextStyle(fontSize: 11)),
              );
            },
          ),
        ),
      ),
      barGroups: List.generate(_ultimos6Meses.length, (i) {
        final a = _ultimos6Meses[i];
        return BarChartGroupData(x: i, barRods: [
          BarChartRodData(
              toY: a.receitas,
              color: const Color(0xFF43A047),
              width: 9,
              borderRadius: BorderRadius.circular(2)),
          BarChartRodData(
              toY: a.despesas,
              color: const Color(0xFFE53935),
              width: 9,
              borderRadius: BorderRadius.circular(2)),
        ]);
      }),
    ));
  }
}

// ── Componentes ────────────────────────────────────────────────────────────────

class _FiltroPeriodo extends StatelessWidget {
  const _FiltroPeriodo({required this.atual, required this.onChanged});
  final PeriodoRelatorio atual;
  final ValueChanged<PeriodoRelatorio> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: PeriodoRelatorio.values.map((p) {
          final sel = p == atual;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(p.label),
              selected: sel,
              onSelected: (_) => onChanged(p),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ResumoCard extends StatelessWidget {
  const _ResumoCard(
      {required this.receitas,
      required this.despesas,
      required this.currency});
  final double receitas;
  final double despesas;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final saldo = receitas - despesas;
    final positivo = saldo >= 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          _row('Total de Receitas', currency.format(receitas), Colors.green),
          const Divider(),
          _row('Total de Despesas', currency.format(despesas), Colors.red),
          const Divider(),
          _row(
              'Saldo',
              '${positivo ? '+' : '-'} ${currency.format(saldo.abs())}',
              positivo ? Colors.green : Colors.red,
              bold: true),
        ]),
      ),
    );
  }

  Widget _row(String label, String valor, Color color, {bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
            Text(valor,
                style: TextStyle(
                    color: color,
                    fontWeight: bold ? FontWeight.bold : FontWeight.w500)),
          ],
        ),
      );
}

class _LegendaCategorias extends StatelessWidget {
  const _LegendaCategorias(
      {required this.categorias, required this.total, required this.currency});
  final Map<String, double> categorias;
  final double total;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final entries = categorias.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      children: entries.map((e) {
        final pct = total > 0 ? e.value / total * 100 : 0.0;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                    color: AppCategorias.cor(e.key), shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Expanded(
                child: Text('${AppCategorias.emoji(e.key)} ${e.key}',
                    style: Theme.of(context).textTheme.bodySmall)),
            Text('${pct.toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline)),
            const SizedBox(width: 8),
            Text(currency.format(e.value),
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ]),
        );
      }).toList(),
    );
  }
}

class _LegendaBarras extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _item(const Color(0xFF43A047), 'Receitas'),
        const SizedBox(width: 24),
        _item(const Color(0xFFE53935), 'Despesas'),
      ],
    );
  }

  Widget _item(Color c, String label) => Row(children: [
        Container(width: 12, height: 12, color: c),
        const SizedBox(width: 6),
        Text(label),
      ]);
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);
  final String texto;
  @override
  Widget build(BuildContext context) => Text(texto,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.bold));
}

class _SemDados extends StatelessWidget {
  const _SemDados(this.texto);
  final String texto;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Text(texto,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline)),
          ),
        ),
      );
}
