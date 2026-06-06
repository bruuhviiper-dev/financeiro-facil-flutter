import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../configuracoes/perfil_provider.dart';
import '../lancamentos/lancamentos_provider.dart';
import '../../shared/models/lancamento.dart';

/// Fluxo de boas-vindas exibido apenas na primeira execução.
/// Ao concluir, marca o onboarding e o app passa para a tela principal.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  final _nomeCtrl = TextEditingController();
  final _salarioCtrl = TextEditingController();
  int _page = 0;
  bool _finalizando = false;

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nomeCtrl.dispose();
    _salarioCtrl.dispose();
    super.dispose();
  }

  Future<void> _finalizar() async {
    setState(() => _finalizando = true);
    final perfil = context.read<PerfilProvider>();
    final lancamentos = context.read<LancamentosProvider>();

    final nome = _nomeCtrl.text.trim();
    final salario =
        double.tryParse(_salarioCtrl.text.replaceAll(',', '.')) ?? 0;

    try {
      if (nome.isNotEmpty) await perfil.setNome(nome);
      if (salario > 0) await perfil.setSalario(salario);

      // Lançamento de exemplo para o usuário entender o app
      final hoje = DateTime.now();
      if (salario > 0) {
        await lancamentos.adicionar(Lancamento(
          descricao: 'Salário',
          valor: salario,
          tipo: TipoLancamento.receita,
          categoria: 'Salário',
          data: DateTime(hoje.year, hoje.month, 1),
        ));
      }
      await lancamentos.adicionar(Lancamento(
        descricao: 'Compras no mercado (exemplo)',
        valor: 150,
        tipo: TipoLancamento.despesa,
        categoria: 'Alimentação',
        data: hoje,
      ));
    } catch (e) {
      // Mesmo se a criação do exemplo falhar, não prende o usuário no loading.
      debugPrint('Erro ao criar dados de exemplo: $e');
    } finally {
      // Sempre conclui o onboarding — o root wrapper troca para MainScreen.
      await perfil.concluirOnboarding();
      if (mounted) setState(() => _finalizando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  const _SlideInfo(
                    icon: Icons.account_balance_wallet,
                    titulo: 'Bem-vindo ao FinanceiroFácil',
                    descricao:
                        'Controle suas receitas e despesas de forma simples e tenha o controle do seu dinheiro.',
                  ),
                  const _SlideInfo(
                    icon: Icons.insights,
                    titulo: 'Calculadoras e Relatórios',
                    descricao:
                        'Simule investimentos, compare CDB, LCI e Tesouro, e veja relatórios visuais dos seus gastos.',
                  ),
                  _SlidePerfil(
                    nomeCtrl: _nomeCtrl,
                    salarioCtrl: _salarioCtrl,
                  ),
                ],
              ),
            ),
            // Indicadores de página
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _page == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _page == i ? primary : primary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _finalizando
                      ? null
                      : () {
                          if (_page < 2) {
                            _pageCtrl.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOut);
                          } else {
                            _finalizar();
                          }
                        },
                  child: _finalizando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(_page < 2 ? 'Continuar' : 'Começar a usar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideInfo extends StatelessWidget {
  const _SlideInfo(
      {required this.icon, required this.titulo, required this.descricao});
  final IconData icon;
  final String titulo;
  final String descricao;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 96, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 32),
          Text(titulo,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(descricao,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.outline)),
        ],
      ),
    );
  }
}

class _SlidePerfil extends StatelessWidget {
  const _SlidePerfil({required this.nomeCtrl, required this.salarioCtrl});
  final TextEditingController nomeCtrl;
  final TextEditingController salarioCtrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_pin,
              size: 80, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text('Vamos te conhecer',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(
            controller: nomeCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
                labelText: 'Seu nome', prefixIcon: Icon(Icons.badge_outlined)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: salarioCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
                labelText: 'Salário mensal (R\$)',
                prefixIcon: Icon(Icons.attach_money),
                helperText: 'Usado para calcular o % de gastos (opcional)'),
          ),
        ],
      ),
    );
  }
}
