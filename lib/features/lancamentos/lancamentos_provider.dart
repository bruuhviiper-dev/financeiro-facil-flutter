import 'package:flutter/material.dart';
import '../../core/database/database_helper.dart';
import '../../shared/models/lancamento.dart';
import '../../shared/services/notification_service.dart';

class LancamentosProvider extends ChangeNotifier {
  List<Lancamento> _lancamentos = [];

  /// Lançamentos do mês atual (base para dashboard e relatórios rápidos).
  List<Lancamento> get lancamentos => _lancamentos;

  double get totalReceitas => _lancamentos
      .where((l) => l.tipo == TipoLancamento.receita)
      .fold(0, (s, l) => s + l.valor);

  double get totalDespesas => _lancamentos
      .where((l) => l.tipo == TipoLancamento.despesa)
      .fold(0, (s, l) => s + l.valor);

  double get saldo => totalReceitas - totalDespesas;

  Map<String, double> get despesasPorCategoria {
    final map = <String, double>{};
    for (final l in _lancamentos.where((l) => l.tipo == TipoLancamento.despesa)) {
      map[l.categoria] = (map[l.categoria] ?? 0) + l.valor;
    }
    return map;
  }

  Future<void> init() async => _carregarMesAtual();

  Future<void> _carregarMesAtual() async {
    final now = DateTime.now();
    _lancamentos =
        await DatabaseHelper.instance.listarPorMes(now.year, now.month);
    notifyListeners();
  }

  Future<void> adicionar(Lancamento lancamento) async {
    await DatabaseHelper.instance.inserirLancamento(lancamento);
    await _carregarMesAtual();
    // Dispara alerta se as despesas ultrapassarem 80% das receitas do mês
    await NotificationService.verificarAlertaGastos(totalReceitas, totalDespesas);
  }

  Future<void> atualizar(Lancamento lancamento) async {
    await DatabaseHelper.instance.atualizarLancamento(lancamento);
    await _carregarMesAtual();
  }

  Future<void> deletar(int id) async {
    await DatabaseHelper.instance.deletarLancamento(id);
    await _carregarMesAtual();
  }

  Future<void> recarregar() => _carregarMesAtual();

  /// Busca lançamentos aplicando filtros (usado na tela de Lançamentos).
  /// [inicio]/[fim] delimitam o período; [search] filtra por descrição;
  /// [categoria] (null = todas) filtra por categoria.
  Future<List<Lancamento>> buscar({
    required DateTime inicio,
    required DateTime fim,
    String search = '',
    String? categoria,
  }) async {
    var lista = await DatabaseHelper.instance.listarPorIntervalo(inicio, fim);
    if (categoria != null && categoria.isNotEmpty) {
      lista = lista.where((l) => l.categoria == categoria).toList();
    }
    if (search.trim().isNotEmpty) {
      final q = search.toLowerCase();
      lista = lista.where((l) => l.descricao.toLowerCase().contains(q)).toList();
    }
    return lista;
  }
}
