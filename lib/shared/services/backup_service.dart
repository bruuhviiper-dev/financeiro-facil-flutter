import 'dart:convert';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/database/database_helper.dart';
import '../models/lancamento.dart';
import '../models/meta.dart';

class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  static const _backupFileName = 'financeiro_facil_backup.json';

  // ── Exportar CSV ─────────────────────────────────────────────────────────────

  /// Gera um CSV com todos os lançamentos e abre o menu de compartilhamento.
  Future<void> exportarCsv() async {
    final lancamentos = await DatabaseHelper.instance.listarLancamentos();
    final df = DateFormat('dd/MM/yyyy');

    final buffer = StringBuffer();
    buffer.writeln('Data;Tipo;Categoria;Descrição;Valor');
    for (final l in lancamentos) {
      final desc = l.descricao.replaceAll(';', ',');
      final valor = l.valor.toStringAsFixed(2).replaceAll('.', ',');
      buffer.writeln(
          '${df.format(l.data)};${l.tipo.name};${l.categoria};$desc;$valor');
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/lancamentos.csv');
    await file.writeAsString(buffer.toString(), encoding: utf8);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Meus lançamentos — FinanceiroFácil',
    );
  }

  // ── Backup JSON ──────────────────────────────────────────────────────────────

  /// Salva um backup JSON na pasta de documentos do app e compartilha.
  Future<String> fazerBackup() async {
    final lancamentos = await DatabaseHelper.instance.listarLancamentos();
    final metas = await DatabaseHelper.instance.listarMetas();

    final payload = {
      'versao': 1,
      'gerado_em': DateTime.now().toIso8601String(),
      'lancamentos': lancamentos.map((l) => l.toMap()).toList(),
      'metas': metas.map((m) => m.toMap()).toList(),
    };

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_backupFileName');
    await file.writeAsString(jsonEncode(payload), encoding: utf8);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Backup do FinanceiroFácil',
    );
    return file.path;
  }

  // ── Restaurar JSON ───────────────────────────────────────────────────────────

  /// Restaura o backup salvo na pasta de documentos do app.
  /// Retorna false se não houver backup disponível.
  Future<bool> restaurarBackup() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_backupFileName');
    if (!await file.exists()) return false;

    final payload = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    final lancamentos = ((payload['lancamentos'] as List?) ?? [])
        .map((e) => Lancamento.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    final metas = ((payload['metas'] as List?) ?? [])
        .map((e) => Meta.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();

    await DatabaseHelper.instance.restaurar(lancamentos, metas);
    return true;
  }

  Future<bool> existeBackup() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_backupFileName').exists();
  }
}
