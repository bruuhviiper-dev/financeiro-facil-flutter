import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/database/database_helper.dart';
import '../../shared/models/meta.dart';
import '../../shared/services/notification_service.dart';

class MetasProvider extends ChangeNotifier {
  List<Meta> _metas = [];
  List<Meta> get metas => _metas;

  int get quantidade => _metas.length;

  Future<void> init() async {
    await _criarExemploSeNecessario();
    await _carregar();
  }

  Future<void> _carregar() async {
    _metas = await DatabaseHelper.instance.listarMetas();
    notifyListeners();
  }

  /// Cria a meta "Reserva de Emergência" na primeira execução.
  Future<void> _criarExemploSeNecessario() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('meta_exemplo_criada') == true) return;

    final total = await DatabaseHelper.instance.contarMetas();
    if (total == 0) {
      await DatabaseHelper.instance.inserirMeta(Meta(
        nome: 'Reserva de Emergência',
        valorAlvo: 5000,
        valorAtual: 0,
        prazo: DateTime.now().add(const Duration(days: 180)),
      ));
    }
    await prefs.setBool('meta_exemplo_criada', true);
  }

  Future<void> adicionar(Meta m) async {
    await DatabaseHelper.instance.inserirMeta(m);
    await _carregar();
  }

  Future<void> deletar(int id) async {
    await DatabaseHelper.instance.deletarMeta(id);
    await _carregar();
  }

  /// Adiciona um valor à meta e dispara notificação de marco (50%/100%).
  Future<void> adicionarValor(Meta m, double valor) async {
    final novoValor = (m.valorAtual + valor).clamp(0.0, double.infinity);
    var atualizada = m.copyWith(valorAtual: novoValor);

    final pct = atualizada.percentual;

    if (pct >= 100 && !m.notificou100) {
      await NotificationService.notificarMeta(m.nome, 100);
      atualizada = atualizada.copyWith(notificou100: true, notificou50: true);
    } else if (pct >= 50 && !m.notificou50) {
      await NotificationService.notificarMeta(m.nome, 50);
      atualizada = atualizada.copyWith(notificou50: true);
    }

    await DatabaseHelper.instance.atualizarMeta(atualizada);
    await _carregar();
  }

  Future<void> recarregar() => _carregar();
}
