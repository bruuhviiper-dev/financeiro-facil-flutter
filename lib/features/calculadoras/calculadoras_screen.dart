import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../../shared/widgets/medium_rectangle_ad_widget.dart';
import '../../core/constants/ad_constants.dart';
import 'comparador_tab.dart';

class CalculadorasScreen extends StatelessWidget {
  const CalculadorasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: DefaultTabController(
            length: 5,
            child: Scaffold(
              appBar: AppBar(
                title: const Text('Calculadoras'),
                bottom: const TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Juros Compostos'),
                    Tab(text: 'Invest. Mensal'),
                    Tab(text: 'CDI / Selic'),
                    Tab(text: 'Comparador'),
                    Tab(text: 'Aposentadoria'),
                  ],
                ),
              ),
              body: const TabBarView(
                children: [
                  _JurosCompostosTab(),
                  _InvestimentoMensalTab(),
                  _CdiSelicTab(),
                  ComparadorTab(),
                  _AposentadoriaTab(),
                ],
              ),
            ),
          ),
        ),
        const BannerAdWidget(adUnitId: AdConstants.calculadorasBannerAdUnitId),
      ],
    );
  }
}

// ── Juros Compostos ─────────────────────────────────────────────────────────

class _JurosCompostosTab extends StatefulWidget {
  const _JurosCompostosTab();

  @override
  State<_JurosCompostosTab> createState() => _JurosCompostosTabState();
}

class _JurosCompostosTabState extends State<_JurosCompostosTab> {
  final _capitalCtrl = TextEditingController();
  final _taxaCtrl = TextEditingController();
  final _periodosCtrl = TextEditingController();
  String _resultado = '';

  final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  void _calcular() {
    final capital =
        double.tryParse(_capitalCtrl.text.replaceAll(',', '.')) ?? 0;
    final taxaAnual =
        double.tryParse(_taxaCtrl.text.replaceAll(',', '.')) ?? 0;
    final periodos = int.tryParse(_periodosCtrl.text) ?? 0;

    if (capital <= 0 || taxaAnual <= 0 || periodos <= 0) {
      setState(() => _resultado = 'Preencha todos os campos corretamente.');
      return;
    }

    final taxaMensal = taxaAnual / 100 / 12;
    final montante = capital * pow(1 + taxaMensal, periodos);
    final juros = montante - capital;

    setState(() {
      _resultado = 'Montante final: ${_currency.format(montante)}\n'
          'Juros acumulados: ${_currency.format(juros)}\n'
          'Capital inicial: ${_currency.format(capital)}';
    });
  }

  @override
  void dispose() {
    _capitalCtrl.dispose();
    _taxaCtrl.dispose();
    _periodosCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _CalcLayout(
      titulo: 'Juros Compostos',
      descricao: 'Calcule o rendimento de um capital com juros compostos.',
      campos: [
        _CampoCalc(ctrl: _capitalCtrl, label: 'Capital inicial (R\$)', hint: 'ex: 10000'),
        _CampoCalc(ctrl: _taxaCtrl, label: 'Taxa de juros (% ao ano)', hint: 'ex: 12'),
        _CampoCalc(ctrl: _periodosCtrl, label: 'Período (meses)', hint: 'ex: 24'),
      ],
      resultado: _resultado,
      onCalcular: _calcular,
    );
  }
}

// ── Investimento Mensal ─────────────────────────────────────────────────────

class _InvestimentoMensalTab extends StatefulWidget {
  const _InvestimentoMensalTab();

  @override
  State<_InvestimentoMensalTab> createState() => _InvestimentoMensalTabState();
}

class _InvestimentoMensalTabState extends State<_InvestimentoMensalTab> {
  final _aporteCtrl = TextEditingController();
  final _taxaCtrl = TextEditingController();
  final _periodosCtrl = TextEditingController();
  final _capitalInicialCtrl = TextEditingController();
  String _resultado = '';

  final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  void _calcular() {
    final capitalInicial =
        double.tryParse(_capitalInicialCtrl.text.replaceAll(',', '.')) ?? 0;
    final aporte =
        double.tryParse(_aporteCtrl.text.replaceAll(',', '.')) ?? 0;
    final taxaAnual =
        double.tryParse(_taxaCtrl.text.replaceAll(',', '.')) ?? 0;
    final meses = int.tryParse(_periodosCtrl.text) ?? 0;

    if (aporte <= 0 || taxaAnual <= 0 || meses <= 0) {
      setState(() => _resultado = 'Preencha todos os campos corretamente.');
      return;
    }

    final taxaMensal = taxaAnual / 100 / 12;
    final fator = pow(1 + taxaMensal, meses);
    final montante =
        capitalInicial * fator + aporte * ((fator - 1) / taxaMensal);
    final totalInvestido = capitalInicial + aporte * meses;
    final juros = montante - totalInvestido;

    setState(() {
      _resultado = 'Montante final: ${_currency.format(montante)}\n'
          'Total investido: ${_currency.format(totalInvestido)}\n'
          'Juros acumulados: ${_currency.format(juros)}\n'
          'Rentabilidade: ${((montante / totalInvestido - 1) * 100).toStringAsFixed(2)}%';
    });
  }

  @override
  void dispose() {
    _aporteCtrl.dispose();
    _taxaCtrl.dispose();
    _periodosCtrl.dispose();
    _capitalInicialCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _CalcLayout(
      titulo: 'Simulador de Investimento Mensal',
      descricao: 'Simule aportes mensais com juros compostos.',
      campos: [
        _CampoCalc(
            ctrl: _capitalInicialCtrl,
            label: 'Capital inicial (R\$)',
            hint: 'ex: 5000 (opcional)'),
        _CampoCalc(ctrl: _aporteCtrl, label: 'Aporte mensal (R\$)', hint: 'ex: 500'),
        _CampoCalc(ctrl: _taxaCtrl, label: 'Taxa de juros (% ao ano)', hint: 'ex: 13'),
        _CampoCalc(ctrl: _periodosCtrl, label: 'Período (meses)', hint: 'ex: 60'),
      ],
      resultado: _resultado,
      onCalcular: _calcular,
    );
  }
}

// ── CDI / Selic ─────────────────────────────────────────────────────────────

class _CdiSelicTab extends StatefulWidget {
  const _CdiSelicTab();

  @override
  State<_CdiSelicTab> createState() => _CdiSelicTabState();
}

class _CdiSelicTabState extends State<_CdiSelicTab> {
  final _capitalCtrl = TextEditingController();
  final _taxaCtrl = TextEditingController();
  final _percentualCtrl = TextEditingController(text: '100');
  final _periodosCtrl = TextEditingController();
  String _resultado = '';

  final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  void _calcular() {
    final capital =
        double.tryParse(_capitalCtrl.text.replaceAll(',', '.')) ?? 0;
    final taxaAnual =
        double.tryParse(_taxaCtrl.text.replaceAll(',', '.')) ?? 0;
    final percentualCdi =
        double.tryParse(_percentualCtrl.text.replaceAll(',', '.')) ?? 100;
    final meses = int.tryParse(_periodosCtrl.text) ?? 0;

    if (capital <= 0 || taxaAnual <= 0 || meses <= 0) {
      setState(() => _resultado = 'Preencha todos os campos corretamente.');
      return;
    }

    final taxaEfetiva = (taxaAnual / 100) * (percentualCdi / 100);
    final taxaMensal = taxaEfetiva / 12;
    final montante = capital * pow(1 + taxaMensal, meses);
    final juros = montante - capital;

    double aliquotaIr;
    if (meses <= 6) {
      aliquotaIr = 0.225;
    } else if (meses <= 12) {
      aliquotaIr = 0.20;
    } else if (meses <= 24) {
      aliquotaIr = 0.175;
    } else {
      aliquotaIr = 0.15;
    }

    final ir = juros * aliquotaIr;
    final montanteLiquido = montante - ir;

    setState(() {
      _resultado = 'Montante bruto: ${_currency.format(montante)}\n'
          'IR (${(aliquotaIr * 100).toStringAsFixed(1)}%): -${_currency.format(ir)}\n'
          'Montante líquido: ${_currency.format(montanteLiquido)}\n'
          'Rendimento líquido: ${_currency.format(montanteLiquido - capital)}';
    });
  }

  @override
  void dispose() {
    _capitalCtrl.dispose();
    _taxaCtrl.dispose();
    _percentualCtrl.dispose();
    _periodosCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _CalcLayout(
      titulo: 'Calculadora CDI / Selic',
      descricao:
          'Simule rendimentos de CDB, LCI, LCA e Tesouro Direto com desconto de IR.',
      campos: [
        _CampoCalc(ctrl: _capitalCtrl, label: 'Capital a investir (R\$)', hint: 'ex: 10000'),
        _CampoCalc(
            ctrl: _taxaCtrl, label: 'CDI / Selic atual (% ao ano)', hint: 'ex: 13.75'),
        _CampoCalc(
            ctrl: _percentualCtrl,
            label: '% do CDI do produto',
            hint: 'ex: 100 = 100% do CDI'),
        _CampoCalc(ctrl: _periodosCtrl, label: 'Período (meses)', hint: 'ex: 12'),
      ],
      resultado: _resultado,
      onCalcular: _calcular,
    );
  }
}

// ── Simulador de Aposentadoria ───────────────────────────────────────────────

class _AposentadoriaTab extends StatefulWidget {
  const _AposentadoriaTab();

  @override
  State<_AposentadoriaTab> createState() => _AposentadoriaTabState();
}

class _AposentadoriaTabState extends State<_AposentadoriaTab> {
  final _idadeAtualCtrl = TextEditingController();
  final _idadeAlvoCtrl = TextEditingController();
  final _aporteCtrl = TextEditingController();
  final _taxaCtrl = TextEditingController(text: '8');
  final _inicialCtrl = TextEditingController(text: '0');
  String _resultado = '';

  final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  void _calcular() {
    final idadeAtual = int.tryParse(_idadeAtualCtrl.text) ?? 0;
    final idadeAlvo = int.tryParse(_idadeAlvoCtrl.text) ?? 0;
    final aporte = double.tryParse(_aporteCtrl.text.replaceAll(',', '.')) ?? 0;
    final taxaAnual = double.tryParse(_taxaCtrl.text.replaceAll(',', '.')) ?? 0;
    final inicial = double.tryParse(_inicialCtrl.text.replaceAll(',', '.')) ?? 0;

    if (idadeAtual <= 0 || idadeAlvo <= idadeAtual || aporte <= 0 || taxaAnual <= 0) {
      setState(() => _resultado = 'Preencha os campos corretamente '
          '(idade alvo maior que a atual).');
      return;
    }

    final anos = idadeAlvo - idadeAtual;
    final meses = anos * 12;
    final i = taxaAnual / 100 / 12;
    final fator = pow(1 + i, meses);
    final montante = inicial * fator + aporte * ((fator - 1) / i);
    final totalInvestido = inicial + aporte * meses;
    final juros = montante - totalInvestido;

    // Renda mensal estimada vivendo só dos juros (regra dos juros reais ~0,4% a.m.)
    final rendaMensal = montante * (taxaAnual / 100 / 12);

    setState(() {
      _resultado = 'Em $anos anos (aos $idadeAlvo) você terá:\n'
          'Patrimônio: ${_currency.format(montante)}\n'
          'Total investido: ${_currency.format(totalInvestido)}\n'
          'Rendimento: ${_currency.format(juros)}\n\n'
          'Renda mensal vivendo dos juros: ${_currency.format(rendaMensal)}';
    });
  }

  @override
  void dispose() {
    _idadeAtualCtrl.dispose();
    _idadeAlvoCtrl.dispose();
    _aporteCtrl.dispose();
    _taxaCtrl.dispose();
    _inicialCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _CalcLayout(
      titulo: 'Simulador de Aposentadoria',
      descricao:
          'Descubra quanto você terá acumulado e a renda mensal ao se aposentar.',
      campos: [
        _CampoCalc(ctrl: _idadeAtualCtrl, label: 'Idade atual', hint: 'ex: 30'),
        _CampoCalc(ctrl: _idadeAlvoCtrl, label: 'Idade desejada', hint: 'ex: 60'),
        _CampoCalc(ctrl: _inicialCtrl, label: 'Valor já investido (R\$)', hint: 'ex: 0'),
        _CampoCalc(ctrl: _aporteCtrl, label: 'Aporte mensal (R\$)', hint: 'ex: 800'),
        _CampoCalc(ctrl: _taxaCtrl, label: 'Rentabilidade (% ao ano)', hint: 'ex: 8'),
      ],
      resultado: _resultado,
      onCalcular: _calcular,
    );
  }
}

// ── Layout compartilhado ─────────────────────────────────────────────────────

class _CalcLayout extends StatelessWidget {
  const _CalcLayout({
    required this.titulo,
    required this.descricao,
    required this.campos,
    required this.resultado,
    required this.onCalcular,
  });

  final String titulo;
  final String descricao;
  final List<Widget> campos;
  final String resultado;
  final VoidCallback onCalcular;

  @override
  Widget build(BuildContext context) {
    final hasResult = resultado.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(titulo,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(descricao,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline)),
        const SizedBox(height: 16),
        ...campos.map(
            (c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)),
        const SizedBox(height: 4),
        ElevatedButton.icon(
          onPressed: onCalcular,
          icon: const Icon(Icons.calculate),
          label: const Text('Calcular'),
        ),
        if (hasResult) ...[
          const SizedBox(height: 16),
          // ── Resultado ────────────────────────────────────────────────────
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Resultado',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          )),
                  const SizedBox(height: 8),
                  Text(resultado,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                            height: 1.6,
                          )),
                ],
              ),
            ),
          ),
          // ── Medium Rectangle 300×250 após resultado ──────────────────────
          const MediumRectangleAdWidget(),
        ],
      ],
    );
  }
}

class _CampoCalc extends StatelessWidget {
  const _CampoCalc({required this.ctrl, required this.label, this.hint = ''});

  final TextEditingController ctrl;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: const Icon(Icons.edit_outlined),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
    );
  }
}
