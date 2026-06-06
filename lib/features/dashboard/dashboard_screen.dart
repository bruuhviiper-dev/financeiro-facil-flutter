import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../lancamentos/lancamentos_provider.dart';
import '../lancamentos/lancamento_form_screen.dart';
import '../dashboard/streak_provider.dart';
import '../metas/metas_provider.dart';
import '../configuracoes/perfil_provider.dart';
import '../../core/database/database_helper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/ad_constants.dart';
import '../../shared/models/lancamento.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../../shared/services/financial_health_service.dart';

/// Iniciais para o avatar do cabeçalho (ex.: "Maria Silva" → "MS").
String _iniciais(String nome) {
  final partes =
      nome.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (partes.isEmpty) return '🙂';
  if (partes.length == 1) return partes.first.characters.first.toUpperCase();
  return (partes.first.characters.first + partes.last.characters.first)
      .toUpperCase();
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late LancamentosProvider _lancamentos;
  List<Lancamento> _proximasContas = [];
  List<double> _saldoSemana = List.filled(7, 0);

  @override
  void initState() {
    super.initState();
    _lancamentos = context.read<LancamentosProvider>();
    _lancamentos.addListener(_carregarExtra);
    _carregarExtra();
  }

  @override
  void dispose() {
    _lancamentos.removeListener(_carregarExtra);
    super.dispose();
  }

  Future<void> _carregarExtra() async {
    final db = DatabaseHelper.instance;
    final futuros = await db.listarFuturos();

    // Sparkline: saldo (receitas - despesas) por dia nos últimos 7 dias
    final now = DateTime.now();
    final inicio = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 6));
    final semana = await db.listarPorIntervalo(inicio, now);
    final saldos = List.filled(7, 0.0);
    for (final l in semana) {
      final idx = l.data
          .difference(DateTime(inicio.year, inicio.month, inicio.day))
          .inDays;
      if (idx >= 0 && idx < 7) {
        saldos[idx] +=
            l.tipo == TipoLancamento.receita ? l.valor : -l.valor;
      }
    }

    if (!mounted) return;
    setState(() {
      _proximasContas = futuros.take(3).toList();
      _saldoSemana = saldos;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lanc = context.watch<LancamentosProvider>();
    final streak = context.watch<StreakProvider>().days;
    final qtdMetas = context.watch<MetasProvider>().quantidade;
    final perfil = context.watch<PerfilProvider>();
    final appColors = Theme.of(context).extension<AppColors>()!;
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final mesAno = DateFormat('MMMM yyyy', 'pt_BR').format(DateTime.now());

    final saude = FinancialHealthService.calcular(
      receitas: lanc.totalReceitas,
      despesas: lanc.totalDespesas,
      qtdMetas: qtdMetas,
      streakDias: streak,
    );

    final saudacao = perfil.nome.isEmpty ? 'Olá!' : 'Olá, ${perfil.nome}!';

    return Column(
      children: [
        // ── Banner do TOPO ────────────────────────────────────────────────
        const BannerAdWidget(adUnitId: AdConstants.dashboardTopBannerAdUnitId),
        Expanded(
          child: Scaffold(
            floatingActionButton: FloatingActionButton(
              tooltip: 'Lançamento rápido',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const LancamentoFormScreen()),
              ),
              child: const Icon(Icons.add),
            ),
            body: CustomScrollView(
              slivers: [
              SliverAppBar(
                expandedHeight: 210,
                pinned: true,
                automaticallyImplyLeading: false,
                backgroundColor: Theme.of(context).colorScheme.primary,
                systemOverlayStyle: SystemUiOverlayStyle.light,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.zero,
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF1B7A4B),
                          const Color(0xFF114E30),
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.white.withOpacity(0.18),
                                  child: Text(
                                    _iniciais(perfil.nome),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(saudacao,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700)),
                                      Text('Bem-vindo de volta',
                                          style: TextStyle(
                                              color: Colors.white
                                                  .withOpacity(0.75),
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Icon(Icons.notifications_none_rounded,
                                    color: Colors.white.withOpacity(0.85)),
                              ],
                            ),
                            const Spacer(),
                            Text('Saldo de $mesAno',
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 13)),
                            const SizedBox(height: 2),
                            Text(currency.format(lanc.saldo),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (streak > 0) _StreakCard(days: streak),
                    if (streak > 0) const SizedBox(height: 12),

                    _SaudeFinanceiraCard(saude: saude),
                    const SizedBox(height: 12),

                    Row(children: [
                      Expanded(
                        child: _SummaryCard(
                          label: 'Receitas',
                          value: currency.format(lanc.totalReceitas),
                          icon: Icons.arrow_upward,
                          color: appColors.positive,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          label: 'Despesas',
                          value: currency.format(lanc.totalDespesas),
                          icon: Icons.arrow_downward,
                          color: appColors.negative,
                        ),
                      ),
                    ]),

                    // ── Sparkline da semana ──────────────────────────────────
                    const SizedBox(height: 16),
                    _SparklineCard(saldos: _saldoSemana),

                    // ── Próximas contas ──────────────────────────────────────
                    if (_proximasContas.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text('Próximas contas',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ..._proximasContas.map(
                          (l) => _ContaTile(lancamento: l, currency: currency)),
                    ],

                    // ── Últimos lançamentos ──────────────────────────────────
                    const SizedBox(height: 20),
                    Text('Últimos lançamentos',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (lanc.lancamentos.isEmpty)
                      const _EmptyLancamentos()
                    else
                      ...lanc.lancamentos.take(5).map(
                          (l) => _LancamentoTile(lancamento: l, currency: currency)),
                    const SizedBox(height: 80),
                  ]),
                ),
              ),
            ],
            ),
          ),
        ),
        // ── Banner do RODAPÉ ──────────────────────────────────────────────
        const BannerAdWidget(adUnitId: AdConstants.dashboardBannerAdUnitId),
      ],
    );
  }
}

// ── Saúde Financeira ─────────────────────────────────────────────────────────

class _SaudeFinanceiraCard extends StatelessWidget {
  const _SaudeFinanceiraCard({required this.saude});
  final SaudeFinanceira saude;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: CircularProgressIndicator(
                      value: saude.score / 100,
                      strokeWidth: 7,
                      backgroundColor: saude.cor.withOpacity(0.15),
                      valueColor: AlwaysStoppedAnimation(saude.cor),
                    ),
                  ),
                  Text('${saude.score}',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: saude.cor)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Text('Saúde Financeira',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: saude.cor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(saude.classificacao,
                          style: TextStyle(
                              color: saude.cor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(saude.dica,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sparkline ────────────────────────────────────────────────────────────────

class _SparklineCard extends StatelessWidget {
  const _SparklineCard({required this.saldos});
  final List<double> saldos;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final temDados = saldos.any((s) => s != 0);
    final spots = <FlSpot>[
      for (int i = 0; i < saldos.length; i++) FlSpot(i.toDouble(), saldos[i])
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sua semana',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 60,
              child: temDados
                  ? LineChart(LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineTouchData: const LineTouchData(enabled: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: primary,
                          barWidth: 2.5,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                              show: true, color: primary.withOpacity(0.12)),
                        ),
                      ],
                    ))
                  : Center(
                      child: Text('Sem movimentações nos últimos 7 dias',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.outline)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Streak ───────────────────────────────────────────────────────────────────

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    final isHot = days >= 7;
    final color = isHot ? Colors.deepOrange : Colors.orange;
    return Card(
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          const Text('🔥', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$days ${days == 1 ? 'dia' : 'dias'} consecutivos!',
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.bold, fontSize: 15)),
              Text(
                  isHot
                      ? 'Incrível! Você está no controle 🚀'
                      : 'Continue registrando para manter o streak!',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ]),
      ),
    );
  }
}

// ── Cards auxiliares ─────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 4),
              Text(label,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: color)),
            ]),
            const SizedBox(height: 6),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _ContaTile extends StatelessWidget {
  const _ContaTile({required this.lancamento, required this.currency});
  final Lancamento lancamento;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd/MM', 'pt_BR');
    final isReceita = lancamento.tipo == TipoLancamento.receita;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        dense: true,
        leading: CircleAvatar(
          backgroundColor: Colors.orange.withOpacity(0.15),
          child: const Icon(Icons.schedule, color: Colors.orange, size: 20),
        ),
        title: Text(lancamento.descricao,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text('Vence em ${df.format(lancamento.data)}',
            style: Theme.of(context).textTheme.bodySmall),
        trailing: Text(
          '${isReceita ? '+' : '-'} ${currency.format(lancamento.valor)}',
          style: TextStyle(
              color: isReceita ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _EmptyLancamentos extends StatelessWidget {
  const _EmptyLancamentos();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(children: [
          Icon(Icons.receipt_long_outlined,
              size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 8),
          Text('Nenhum lançamento este mês',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.outline)),
        ]),
      ),
    );
  }
}

class _LancamentoTile extends StatelessWidget {
  const _LancamentoTile({required this.lancamento, required this.currency});
  final Lancamento lancamento;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    final isReceita = lancamento.tipo == TipoLancamento.receita;
    final color = isReceita ? appColors.positive : appColors.negative;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(AppCategorias.icone(lancamento.categoria),
              color: color, size: 20),
        ),
        title: Text(lancamento.descricao,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: Text(lancamento.categoria,
            style: Theme.of(context).textTheme.bodySmall),
        trailing: Text(
          '${isReceita ? '+' : '-'} ${currency.format(lancamento.valor)}',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
