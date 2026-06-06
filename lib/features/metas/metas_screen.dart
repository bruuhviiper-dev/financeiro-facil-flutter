import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../shared/models/meta.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../../core/constants/ad_constants.dart';
import 'metas_provider.dart';

class MetasScreen extends StatelessWidget {
  const MetasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MetasProvider>();
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Column(
      children: [
        Expanded(
          child: Scaffold(
            appBar: AppBar(title: const Text('Metas Financeiras')),
            body: provider.metas.isEmpty
                ? const _Empty()
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: provider.metas
                        .map((m) =>
                            _MetaCard(meta: m, currency: currency))
                        .toList(),
                  ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _novaMeta(context),
              icon: const Icon(Icons.add),
              label: const Text('Nova meta'),
            ),
          ),
        ),
        const BannerAdWidget(adUnitId: AdConstants.metasBannerAdUnitId),
      ],
    );
  }

  void _novaMeta(BuildContext context) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const MetaFormScreen()));
  }
}

class _MetaCard extends StatelessWidget {
  const _MetaCard({required this.meta, required this.currency});
  final Meta meta;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final provider = context.read<MetasProvider>();
    final df = DateFormat('dd/MM/yyyy', 'pt_BR');
    final cor = meta.concluida
        ? const Color(0xFF2E7D32)
        : Theme.of(context).colorScheme.primary;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(meta.concluida ? Icons.emoji_events : Icons.flag, color: cor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(meta.nome,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'add') _dialogAdicionar(context, provider);
                    if (v == 'del' && meta.id != null) {
                      provider.deletar(meta.id!);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'add', child: Text('Adicionar valor')),
                    PopupMenuItem(value: 'del', child: Text('Excluir')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: meta.progresso,
                minHeight: 12,
                backgroundColor: cor.withOpacity(0.12),
                valueColor: AlwaysStoppedAnimation(cor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${currency.format(meta.valorAtual)} de ${currency.format(meta.valorAlvo)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text('${meta.percentual.toStringAsFixed(0)}%',
                    style: TextStyle(color: cor, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 4),
            Text('Prazo: ${df.format(meta.prazo)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline)),
            const SizedBox(height: 8),
            if (!meta.concluida)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _dialogAdicionar(context, provider),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Adicionar valor'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _dialogAdicionar(
      BuildContext context, MetasProvider provider) async {
    final ctrl = TextEditingController();
    final valor = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Adicionar a "${meta.nome}"'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
              labelText: 'Valor (R\$)', prefixIcon: Icon(Icons.attach_money)),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.replaceAll(',', '.'));
              Navigator.pop(ctx, v);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
    if (valor != null && valor > 0) {
      await provider.adicionarValor(meta, valor);
    }
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_outlined,
              size: 80, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 16),
          Text('Nenhuma meta ainda',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Crie uma meta e acompanhe seu progresso',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.outline)),
        ],
      ),
    );
  }
}

// ── Formulário de nova meta ──────────────────────────────────────────────────

class MetaFormScreen extends StatefulWidget {
  const MetaFormScreen({super.key});

  @override
  State<MetaFormScreen> createState() => _MetaFormScreenState();
}

class _MetaFormScreenState extends State<MetaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();
  final _alvoCtrl = TextEditingController();
  final _atualCtrl = TextEditingController(text: '0');
  DateTime _prazo = DateTime.now().add(const Duration(days: 180));

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _alvoCtrl.dispose();
    _atualCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final meta = Meta(
      nome: _nomeCtrl.text.trim(),
      valorAlvo: double.parse(_alvoCtrl.text.replaceAll(',', '.')),
      valorAtual: double.tryParse(_atualCtrl.text.replaceAll(',', '.')) ?? 0,
      prazo: _prazo,
    );
    await context.read<MetasProvider>().adicionar(meta);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd/MM/yyyy', 'pt_BR');
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Meta')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nomeCtrl,
              decoration: const InputDecoration(
                  labelText: 'Nome da meta',
                  prefixIcon: Icon(Icons.flag_outlined)),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _alvoCtrl,
              decoration: const InputDecoration(
                  labelText: 'Valor alvo (R\$)',
                  prefixIcon: Icon(Icons.savings_outlined)),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                if (n == null || n <= 0) return 'Valor inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _atualCtrl,
              decoration: const InputDecoration(
                  labelText: 'Valor já guardado (R\$)',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _prazo,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                  locale: const Locale('pt', 'BR'),
                );
                if (picked != null) setState(() => _prazo = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Prazo',
                    prefixIcon: Icon(Icons.calendar_today_outlined)),
                child: Text(df.format(_prazo)),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.save),
              label: const Text('Criar Meta'),
            ),
          ],
        ),
      ),
    );
  }
}
