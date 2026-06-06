import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../lancamentos/lancamentos_provider.dart';
import '../../shared/models/lancamento.dart';
import '../../core/constants/app_constants.dart';
import '../../shared/services/interstitial_ad_service.dart';

/// Formulário de criação E edição de lançamento.
/// Passe [existente] para editar; deixe nulo para criar.
class LancamentoFormScreen extends StatefulWidget {
  const LancamentoFormScreen({super.key, this.existente});
  final Lancamento? existente;

  @override
  State<LancamentoFormScreen> createState() => _LancamentoFormScreenState();
}

class _LancamentoFormScreenState extends State<LancamentoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _valorController = TextEditingController();

  TipoLancamento _tipo = TipoLancamento.despesa;
  late String _categoria;
  DateTime _data = DateTime.now();
  String? _fotoPath;
  bool _salvando = false;

  bool get _editando => widget.existente != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existente;
    if (e != null) {
      _descricaoController.text = e.descricao;
      _valorController.text = e.valor.toStringAsFixed(2).replaceAll('.', ',');
      _tipo = e.tipo;
      _categoria = e.categoria;
      _data = e.data;
      _fotoPath = e.fotoPath;
    } else {
      _categoria = AppCategorias.despesas.first;
    }
  }

  @override
  void dispose() {
    _descricaoController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  List<String> get _categorias => _tipo == TipoLancamento.despesa
      ? AppCategorias.despesas
      : AppCategorias.receitas;

  Future<void> _escolherFoto() async {
    // image_picker não tem suporte a câmera no desktop; usa galeria/arquivo.
    final picker = ImagePicker();
    final source = (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
        ? await _perguntarOrigem()
        : ImageSource.gallery;
    if (source == null) return;
    final XFile? img = await picker.pickImage(source: source, imageQuality: 70);
    if (img != null) setState(() => _fotoPath = img.path);
  }

  Future<ImageSource?> _perguntarOrigem() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tirar foto'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da galeria'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);

    final valor =
        double.tryParse(_valorController.text.replaceAll(',', '.')) ?? 0;
    final provider = context.read<LancamentosProvider>();

    if (_editando) {
      await provider.atualizar(widget.existente!.copyWith(
        descricao: _descricaoController.text.trim(),
        valor: valor,
        tipo: _tipo,
        categoria: _categoria,
        data: _data,
        fotoPath: _fotoPath,
      ));
    } else {
      await provider.adicionar(Lancamento(
        descricao: _descricaoController.text.trim(),
        valor: valor,
        tipo: _tipo,
        categoria: _categoria,
        data: _data,
        fotoPath: _fotoPath,
      ));
      // Interstitial após cada 3 lançamentos (cap de 5 min)
      await InterstitialAdService.instance.onLancamentoSaved();
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      // Permite datas futuras (contas a pagar agendadas)
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null) setState(() => _data = picked);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy', 'pt_BR');

    return Scaffold(
      appBar: AppBar(
          title: Text(_editando ? 'Editar Lançamento' : 'Novo Lançamento')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: _TipoButton(
                        label: 'Despesa',
                        icon: Icons.trending_down,
                        selected: _tipo == TipoLancamento.despesa,
                        color: Colors.red,
                        onTap: () => setState(() {
                          _tipo = TipoLancamento.despesa;
                          _categoria = AppCategorias.despesas.first;
                        }),
                      ),
                    ),
                    Expanded(
                      child: _TipoButton(
                        label: 'Receita',
                        icon: Icons.trending_up,
                        selected: _tipo == TipoLancamento.receita,
                        color: Colors.green,
                        onTap: () => setState(() {
                          _tipo = TipoLancamento.receita;
                          _categoria = AppCategorias.receitas.first;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descricaoController,
              decoration: const InputDecoration(
                  labelText: 'Descrição',
                  prefixIcon: Icon(Icons.description_outlined)),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe a descrição' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _valorController,
              decoration: const InputDecoration(
                  labelText: 'Valor (R\$)',
                  prefixIcon: Icon(Icons.attach_money),
                  hintText: '0,00'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Informe o valor';
                final n = double.tryParse(v.replaceAll(',', '.'));
                if (n == null || n <= 0) return 'Valor inválido';
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _categoria,
              decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined)),
              items: _categorias
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Row(children: [
                          Icon(AppCategorias.icone(c), size: 20),
                          const SizedBox(width: 8),
                          Text(c),
                        ]),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _categoria = v!),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _selecionarData,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Data',
                    prefixIcon: Icon(Icons.calendar_today_outlined)),
                child: Text(dateFormat.format(_data)),
              ),
            ),
            const SizedBox(height: 16),
            // ── Foto do comprovante ──────────────────────────────────────────
            _CampoFoto(
              fotoPath: _fotoPath,
              onEscolher: _escolherFoto,
              onRemover: () => setState(() => _fotoPath = null),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save),
              label: Text(_salvando
                  ? 'Salvando...'
                  : (_editando ? 'Salvar alterações' : 'Salvar Lançamento')),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampoFoto extends StatelessWidget {
  const _CampoFoto(
      {required this.fotoPath,
      required this.onEscolher,
      required this.onRemover});
  final String? fotoPath;
  final VoidCallback onEscolher;
  final VoidCallback onRemover;

  @override
  Widget build(BuildContext context) {
    if (fotoPath == null) {
      return OutlinedButton.icon(
        onPressed: onEscolher,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Anexar comprovante'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Comprovante', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(File(fotoPath!),
                  height: 160, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                        height: 160,
                        color: Colors.black12,
                        child: const Center(child: Icon(Icons.broken_image)),
                      )),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                radius: 16,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 16, color: Colors.white),
                  onPressed: onRemover,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TipoButton extends StatelessWidget {
  const _TipoButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? color : Colors.grey, size: 20),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  color: selected ? color : Colors.grey,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                )),
          ],
        ),
      ),
    );
  }
}
