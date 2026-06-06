import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../shared/services/cambio_service.dart';
import '../../shared/widgets/banner_ad_widget.dart';
import '../../core/constants/ad_constants.dart';

class CambioScreen extends StatefulWidget {
  const CambioScreen({super.key});

  @override
  State<CambioScreen> createState() => _CambioScreenState();
}

class _CambioScreenState extends State<CambioScreen> {
  final _valorCtrl = TextEditingController(text: '1');
  final _service = CambioService.instance;
  final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

  Map<String, double> _taxas = {};
  String _moeda = 'USD';
  bool _carregando = true;
  String? _erro;
  DateTime? _atualizadoEm;
  List<ConversaoHistorico> _historico = [];

  static const _nomes = {
    'USD': 'Dólar americano',
    'EUR': 'Euro',
    'GBP': 'Libra esterlina',
    'ARS': 'Peso argentino',
    'BTC': 'Bitcoin',
  };
  static const _bandeiras = {
    'USD': '🇺🇸',
    'EUR': '🇪🇺',
    'GBP': '🇬🇧',
    'ARS': '🇦🇷',
    'BTC': '₿',
  };

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _valorCtrl.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    final taxas = await _service.buscarTaxas();
    final hist = await _service.historico();
    if (!mounted) return;
    setState(() {
      _taxas = taxas;
      _historico = hist;
      _carregando = false;
      _atualizadoEm = DateTime.now();
      if (taxas.isEmpty) {
        _erro = 'Não foi possível atualizar as cotações. Verifique sua conexão.';
      } else if (!taxas.containsKey(_moeda)) {
        _moeda = taxas.keys.first;
      }
    });
  }

  double get _resultado {
    final valor = double.tryParse(_valorCtrl.text.replaceAll(',', '.')) ?? 0;
    final taxa = _taxas[_moeda] ?? 0;
    return valor * taxa;
  }

  Future<void> _salvarConversao() async {
    final valor = double.tryParse(_valorCtrl.text.replaceAll(',', '.')) ?? 0;
    if (valor <= 0 || !_taxas.containsKey(_moeda)) return;
    await _service.salvarConversao(ConversaoHistorico(
      moeda: _moeda,
      valorOrigem: valor,
      valorBrl: _resultado,
      data: DateTime.now(),
    ));
    _historico = await _service.historico();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Conversor de Câmbio'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Atualizar cotações',
                  onPressed: _carregando ? null : _carregar,
                ),
              ],
            ),
            body: _carregando
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_erro != null)
                        Card(
                          color: Colors.red.withOpacity(0.1),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(children: [
                              const Icon(Icons.wifi_off, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_erro!)),
                            ]),
                          ),
                        ),
                      _Conversor(
                        valorCtrl: _valorCtrl,
                        moeda: _moeda,
                        moedas: _taxas.keys.toList(),
                        nomes: _nomes,
                        bandeiras: _bandeiras,
                        onMoedaChanged: (m) => setState(() => _moeda = m),
                        onValorChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      _ResultadoCard(
                        moeda: _moeda,
                        bandeira: _bandeiras[_moeda] ?? '',
                        resultado: _currency.format(_resultado),
                        taxaUnitaria: _taxas[_moeda] ?? 0,
                        currency: _currency,
                        onSalvar: _salvarConversao,
                      ),
                      if (_atualizadoEm != null) ...[
                        const SizedBox(height: 8),
                        Center(
                          child: Text(
                            'Atualizado às ${DateFormat('HH:mm').format(_atualizadoEm!)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color: Theme.of(context).colorScheme.outline),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      if (_historico.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Últimas conversões',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold)),
                            TextButton(
                              onPressed: () async {
                                await _service.limparHistorico();
                                _historico = [];
                                setState(() {});
                              },
                              child: const Text('Limpar'),
                            ),
                          ],
                        ),
                        ..._historico.map((h) => _HistoricoTile(
                            h: h,
                            bandeira: _bandeiras[h.moeda] ?? '',
                            currency: _currency)),
                      ],
                    ],
                  ),
          ),
        ),
        const BannerAdWidget(adUnitId: AdConstants.cambioBannerAdUnitId),
      ],
    );
  }
}

class _Conversor extends StatelessWidget {
  const _Conversor({
    required this.valorCtrl,
    required this.moeda,
    required this.moedas,
    required this.nomes,
    required this.bandeiras,
    required this.onMoedaChanged,
    required this.onValorChanged,
  });

  final TextEditingController valorCtrl;
  final String moeda;
  final List<String> moedas;
  final Map<String, String> nomes;
  final Map<String, String> bandeiras;
  final ValueChanged<String> onMoedaChanged;
  final VoidCallback onValorChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: valorCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Valor a converter',
                prefixIcon: Icon(Icons.input),
              ),
              onChanged: (_) => onValorChanged(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: moedas.contains(moeda) ? moeda : null,
              decoration: const InputDecoration(
                labelText: 'Moeda de origem',
                prefixIcon: Icon(Icons.public),
              ),
              items: moedas
                  .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text('${bandeiras[m] ?? ''} $m — ${nomes[m] ?? m}'),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) onMoedaChanged(v);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultadoCard extends StatelessWidget {
  const _ResultadoCard({
    required this.moeda,
    required this.bandeira,
    required this.resultado,
    required this.taxaUnitaria,
    required this.currency,
    required this.onSalvar,
  });

  final String moeda;
  final String bandeira;
  final String resultado;
  final double taxaUnitaria;
  final NumberFormat currency;
  final VoidCallback onSalvar;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('$bandeira  Equivale a',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer)),
            const SizedBox(height: 8),
            Text(resultado,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    )),
            const SizedBox(height: 8),
            Text('1 $moeda = ${currency.format(taxaUnitaria)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onSalvar,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Salvar no histórico'),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoricoTile extends StatelessWidget {
  const _HistoricoTile(
      {required this.h, required this.bandeira, required this.currency});
  final ConversaoHistorico h;
  final String bandeira;
  final NumberFormat currency;

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('dd/MM HH:mm', 'pt_BR');
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: Text(bandeira, style: const TextStyle(fontSize: 24)),
        title: Text(
            '${h.valorOrigem.toStringAsFixed(2)} ${h.moeda} → ${currency.format(h.valorBrl)}'),
        subtitle: Text(df.format(h.data)),
      ),
    );
  }
}
