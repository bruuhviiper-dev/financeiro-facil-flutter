import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../lancamentos/lancamentos_provider.dart';
import '../../shared/models/lancamento.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/ad_constants.dart';
import '../../core/constants/app_constants.dart';
import 'lancamento_form_screen.dart';

enum PeriodoFiltro { mesAtual, tresMeses, seisMeses, tudo }

extension on PeriodoFiltro {
  String get label => switch (this) {
        PeriodoFiltro.mesAtual => 'Mês atual',
        PeriodoFiltro.tresMeses => '3 meses',
        PeriodoFiltro.seisMeses => '6 meses',
        PeriodoFiltro.tudo => 'Tudo',
      };

  DateTime get inicio {
    final now = DateTime.now();
    return switch (this) {
      PeriodoFiltro.mesAtual => DateTime(now.year, now.month, 1),
      PeriodoFiltro.tresMeses => DateTime(now.year, now.month - 2, 1),
      PeriodoFiltro.seisMeses => DateTime(now.year, now.month - 5, 1),
      PeriodoFiltro.tudo => DateTime(2020),
    };
  }
}

class LancamentosScreen extends StatefulWidget {
  const LancamentosScreen({super.key});

  @override
  State<LancamentosScreen> createState() => _LancamentosScreenState();
}

class _LancamentosScreenState extends State<LancamentosScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  String? _categoria;
  PeriodoFiltro _periodo = PeriodoFiltro.mesAtual;

  List<Lancamento> _lista = [];
  bool _carregando = true;

  late LancamentosProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = context.read<LancamentosProvider>();
    _provider.addListener(_recarregar);
    _recarregar();
  }

  @override
  void dispose() {
    _provider.removeListener(_recarregar);
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _recarregar() async {
    final now = DateTime.now();
    final fim = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final lista = await _provider.buscar(
      inicio: _periodo.inicio,
      fim: _periodo == PeriodoFiltro.tudo
          ? DateTime.now().add(const Duration(days: 365))
          : fim,
      search: _search,
      categoria: _categoria,
    );
    if (!mounted) return;
    setState(() {
      _lista = lista;
      _carregando = false;
    });
  }

  Future<void> _abrirForm({Lancamento? existente}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => LancamentoFormScreen(existente: existente)),
    );
    // provider notifica ao salvar → _recarregar é chamado pelo listener
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final todasCategorias = [
      ...AppCategorias.despesas,
      ...AppCategorias.receitas
    ].toSet().toList();

    return Column(
      children: [
        Expanded(
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Lançamentos'),
              actions: [
                IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => _abrirForm()),
              ],
            ),
            body: Column(
              children: [
                // ── Busca ──────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'Buscar por descrição...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      suffixIcon: _search.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _search = '');
                                _recarregar();
                              },
                            )
                          : null,
                    ),
                    onChanged: (v) {
                      setState(() => _search = v);
                      _recarregar();
                    },
                  ),
                ),
                // ── Filtros ────────────────────────────────────────────────
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final p in PeriodoFiltro.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(p.label),
                            selected: _periodo == p,
                            onSelected: (_) {
                              setState(() => _periodo = p);
                              _recarregar();
                            },
                          ),
                        ),
                      Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 10),
                        color: Theme.of(context).dividerColor,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_categoria ?? 'Categoria'),
                          selected: _categoria != null,
                          onSelected: (_) =>
                              _selecionarCategoria(todasCategorias),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                // ── Lista ──────────────────────────────────────────────────
                Expanded(
                  child: _carregando
                      ? const Center(child: CircularProgressIndicator())
                      : _lista.isEmpty
                          ? const _EmptyState()
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                              itemCount: _lista.length,
                              itemBuilder: (_, i) {
                                final l = _lista[i];
                                return _LancamentoCard(
                                  lancamento: l,
                                  currency: currency,
                                  onTap: () => _abrirForm(existente: l),
                                  onDelete: () async {
                                    if (l.id != null) {
                                      await _provider.deletar(l.id!);
                                    }
                                  },
                                );
                              },
                            ),
                ),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _abrirForm(),
              icon: const Icon(Icons.add),
              label: const Text('Adicionar'),
            ),
          ),
        ),
        const BannerAdWidget(adUnitId: AdConstants.lancamentosBannerAdUnitId),
      ],
    );
  }

  Future<void> _selecionarCategoria(List<String> categorias) async {
    final escolha = await showModalBottomSheet<String?>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.clear_all),
              title: const Text('Todas as categorias'),
              onTap: () => Navigator.pop(ctx, ''),
            ),
            ...categorias.map((c) => ListTile(
                  leading: Icon(AppCategorias.icone(c)),
                  title: Text(c),
                  onTap: () => Navigator.pop(ctx, c),
                )),
          ],
        ),
      ),
    );
    if (escolha != null) {
      setState(() => _categoria = escolha.isEmpty ? null : escolha);
      _recarregar();
    }
  }
}

class _LancamentoCard extends StatelessWidget {
  const _LancamentoCard({
    required this.lancamento,
    required this.currency,
    required this.onTap,
    required this.onDelete,
  });

  final Lancamento lancamento;
  final NumberFormat currency;
  final VoidCallback onTap;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>()!;
    final isReceita = lancamento.tipo == TipoLancamento.receita;
    final color = isReceita ? appColors.positive : appColors.negative;
    final dateFormat = DateFormat('dd/MM/yyyy', 'pt_BR');

    return Dismissible(
      key: ValueKey(lancamento.id ?? UniqueKey()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Excluir lançamento'),
                content: Text('Deseja excluir "${lancamento.descricao}"?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancelar')),
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Excluir',
                          style: TextStyle(color: Colors.red))),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) => onDelete(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(AppCategorias.icone(lancamento.categoria), color: color),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(lancamento.descricao,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
              ),
              if (lancamento.fotoPath != null)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.attachment, size: 16, color: Colors.grey),
                ),
              if (lancamento.isFuturo)
                Container(
                  margin: const EdgeInsets.only(left: 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Agendado',
                      style: TextStyle(fontSize: 10, color: Colors.orange)),
                ),
            ],
          ),
          subtitle: Text(
              '${lancamento.categoria} • ${dateFormat.format(lancamento.data)}',
              style: Theme.of(context).textTheme.bodySmall),
          trailing: Text(
            '${isReceita ? '+' : '-'} ${currency.format(lancamento.valor)}',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 80, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text('Nenhum lançamento encontrado',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Ajuste os filtros ou toque em + para adicionar',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.outline)),
        ],
      ),
    );
  }
}
