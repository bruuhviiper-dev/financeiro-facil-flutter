import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../configuracoes/configuracoes_provider.dart';
import '../configuracoes/perfil_provider.dart';
import '../lancamentos/lancamentos_provider.dart';
import '../metas/metas_provider.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../../shared/services/backup_service.dart';
import '../../core/constants/ad_constants.dart';

class ConfiguracoesScreen extends StatefulWidget {
  const ConfiguracoesScreen({super.key});

  @override
  State<ConfiguracoesScreen> createState() => _ConfiguracoesScreenState();
}

class _ConfiguracoesScreenState extends State<ConfiguracoesScreen> {
  String _versao = '1.0.0';

  @override
  void initState() {
    super.initState();
    _carregarVersao();
  }

  Future<void> _carregarVersao() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() => _versao = '${info.version}+${info.buildNumber}');
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfiguracoesProvider>();
    final perfil = context.watch<PerfilProvider>();
    final currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return Column(
      children: [
        Expanded(
          child: Scaffold(
            appBar: AppBar(title: const Text('Configurações')),
            body: ListView(
              children: [
                // ── Perfil ───────────────────────────────────────────────────
                const _SectionHeader(title: 'Perfil'),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Nome'),
                  subtitle: Text(perfil.nome.isEmpty ? 'Não definido' : perfil.nome),
                  trailing: const Icon(Icons.edit, size: 18),
                  onTap: () => _editarNome(context, perfil),
                ),
                ListTile(
                  leading: const Icon(Icons.attach_money),
                  title: const Text('Salário mensal'),
                  subtitle: Text(perfil.salarioMensal > 0
                      ? currency.format(perfil.salarioMensal)
                      : 'Não definido'),
                  trailing: const Icon(Icons.edit, size: 18),
                  onTap: () => _editarSalario(context, perfil),
                ),
                const ListTile(
                  leading: Icon(Icons.payments_outlined),
                  title: Text('Moeda'),
                  subtitle: Text('Real brasileiro (R\$)'),
                ),

                const Divider(),
                // ── Aparência ────────────────────────────────────────────────
                const _SectionHeader(title: 'Aparência'),
                SwitchListTile(
                  title: const Text('Tema escuro'),
                  subtitle: const Text('Alterne entre tema claro e escuro'),
                  secondary:
                      Icon(config.isDark ? Icons.dark_mode : Icons.light_mode),
                  value: config.isDark,
                  onChanged: config.toggleTheme,
                ),

                const Divider(),
                // ── Dados ────────────────────────────────────────────────────
                const _SectionHeader(title: 'Dados'),
                ListTile(
                  leading: const Icon(Icons.table_chart_outlined),
                  title: const Text('Exportar como CSV'),
                  subtitle: const Text('Compartilhe seus lançamentos em planilha'),
                  onTap: () => _exportarCsv(context),
                ),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text('Fazer backup'),
                  subtitle: const Text('Salva e compartilha um arquivo JSON'),
                  onTap: () => _fazerBackup(context),
                ),
                ListTile(
                  leading: const Icon(Icons.restore_outlined),
                  title: const Text('Restaurar backup'),
                  subtitle: const Text('Recupera o último backup local'),
                  onTap: () => _restaurar(context),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text('Limpar todos os dados'),
                  subtitle: const Text('Remove lançamentos e metas permanentemente'),
                  onTap: () => _confirmarLimpeza(context, config),
                ),

                const Divider(),
                // ── Sobre ────────────────────────────────────────────────────
                const _SectionHeader(title: 'Sobre'),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('FinanceiroFácil'),
                  subtitle: Text('Versão $_versao'),
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacidade'),
                  subtitle: const Text(
                      'Seus dados ficam armazenados apenas neste dispositivo'),
                ),
                const ListTile(
                  leading: Icon(Icons.campaign_outlined),
                  title: Text('Anúncios'),
                  subtitle: Text(
                      'Este app exibe anúncios do Google AdMob para se manter gratuito'),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        const BannerAdWidget(adUnitId: AdConstants.configuracoesBannerAdUnitId),
      ],
    );
  }

  // ── Ações ──────────────────────────────────────────────────────────────────

  Future<void> _editarNome(BuildContext context, PerfilProvider perfil) async {
    final ctrl = TextEditingController(text: perfil.nome);
    final novo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Seu nome'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nome'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, ctrl.text),
              child: const Text('Salvar')),
        ],
      ),
    );
    if (novo != null) await perfil.setNome(novo);
  }

  Future<void> _editarSalario(
      BuildContext context, PerfilProvider perfil) async {
    final ctrl = TextEditingController(
        text: perfil.salarioMensal > 0
            ? perfil.salarioMensal.toStringAsFixed(2).replaceAll('.', ',')
            : '');
    final novo = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Salário mensal'),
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
            onPressed: () => Navigator.pop(
                ctx, double.tryParse(ctrl.text.replaceAll(',', '.'))),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (novo != null) await perfil.setSalario(novo);
  }

  Future<void> _exportarCsv(BuildContext context) async {
    try {
      await BackupService.instance.exportarCsv();
    } catch (e) {
      _snack(context, 'Não foi possível exportar: $e');
    }
  }

  Future<void> _fazerBackup(BuildContext context) async {
    try {
      await BackupService.instance.fazerBackup();
      if (context.mounted) _snack(context, 'Backup criado com sucesso!');
    } catch (e) {
      _snack(context, 'Falha ao criar backup: $e');
    }
  }

  Future<void> _restaurar(BuildContext context) async {
    final existe = await BackupService.instance.existeBackup();
    if (!existe) {
      if (context.mounted) _snack(context, 'Nenhum backup encontrado.');
      return;
    }
    if (!context.mounted) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restaurar backup'),
        content: const Text(
            'Isso substituirá os dados atuais pelo último backup. Continuar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Restaurar')),
        ],
      ),
    );
    if (confirmar == true) {
      await BackupService.instance.restaurarBackup();
      if (context.mounted) {
        await context.read<LancamentosProvider>().recarregar();
        await context.read<MetasProvider>().recarregar();
        if (context.mounted) _snack(context, 'Backup restaurado!');
      }
    }
  }

  Future<void> _confirmarLimpeza(
      BuildContext context, ConfiguracoesProvider config) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Limpar dados'),
        content: const Text(
            'Esta ação remove TODOS os lançamentos e metas permanentemente.\n\nDeseja continuar?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmar == true && context.mounted) {
      await config.limparDados();
      if (context.mounted) {
        await context.read<LancamentosProvider>().recarregar();
        await context.read<MetasProvider>().recarregar();
        if (context.mounted) {
          _snack(context, 'Todos os dados foram removidos.', erro: true);
        }
      }
    }
  }

  void _snack(BuildContext context, String msg, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: erro ? Colors.red : null,
    ));
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
        ),
      );
}
