import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../shared/models/lancamento.dart';
import '../../shared/models/meta.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'financeiro_facil.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE lancamentos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        descricao TEXT NOT NULL,
        valor REAL NOT NULL,
        tipo TEXT NOT NULL,
        categoria TEXT NOT NULL,
        data TEXT NOT NULL,
        foto_path TEXT
      )
    ''');
    await _criarTabelaMetas(db);
  }

  /// Migração incremental preservando dados existentes (v1 → v2).
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE lancamentos ADD COLUMN foto_path TEXT');
      await _criarTabelaMetas(db);
    }
  }

  Future<void> _criarTabelaMetas(Database db) async {
    await db.execute('''
      CREATE TABLE metas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        valor_alvo REAL NOT NULL,
        valor_atual REAL NOT NULL,
        prazo TEXT NOT NULL,
        notificou_50 INTEGER NOT NULL DEFAULT 0,
        notificou_100 INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ── Lançamentos ────────────────────────────────────────────────────────────

  Future<int> inserirLancamento(Lancamento l) async {
    final db = await database;
    return db.insert('lancamentos', l.toMap());
  }

  Future<int> atualizarLancamento(Lancamento l) async {
    final db = await database;
    return db.update('lancamentos', l.toMap(),
        where: 'id = ?', whereArgs: [l.id]);
  }

  Future<List<Lancamento>> listarLancamentos() async {
    final db = await database;
    final maps = await db.query('lancamentos', orderBy: 'data DESC');
    return maps.map(Lancamento.fromMap).toList();
  }

  Future<List<Lancamento>> listarPorMes(int ano, int mes) async {
    final db = await database;
    final inicio = DateTime(ano, mes, 1).toIso8601String();
    final fim = DateTime(ano, mes + 1, 0, 23, 59, 59).toIso8601String();
    final maps = await db.query(
      'lancamentos',
      where: 'data >= ? AND data <= ?',
      whereArgs: [inicio, fim],
      orderBy: 'data DESC',
    );
    return maps.map(Lancamento.fromMap).toList();
  }

  /// Lançamentos entre duas datas (para filtros de período e gráficos).
  Future<List<Lancamento>> listarPorIntervalo(
      DateTime inicio, DateTime fim) async {
    final db = await database;
    final maps = await db.query(
      'lancamentos',
      where: 'data >= ? AND data <= ?',
      whereArgs: [inicio.toIso8601String(), fim.toIso8601String()],
      orderBy: 'data DESC',
    );
    return maps.map(Lancamento.fromMap).toList();
  }

  /// Lançamentos futuros (contas a pagar/receber agendadas).
  Future<List<Lancamento>> listarFuturos() async {
    final db = await database;
    final maps = await db.query(
      'lancamentos',
      where: 'data > ?',
      whereArgs: [DateTime.now().toIso8601String()],
      orderBy: 'data ASC',
    );
    return maps.map(Lancamento.fromMap).toList();
  }

  Future<int> deletarLancamento(int id) async {
    final db = await database;
    return db.delete('lancamentos', where: 'id = ?', whereArgs: [id]);
  }

  // ── Metas ──────────────────────────────────────────────────────────────────

  Future<int> inserirMeta(Meta m) async {
    final db = await database;
    return db.insert('metas', m.toMap());
  }

  Future<int> atualizarMeta(Meta m) async {
    final db = await database;
    return db.update('metas', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
  }

  Future<List<Meta>> listarMetas() async {
    final db = await database;
    final maps = await db.query('metas', orderBy: 'prazo ASC');
    return maps.map(Meta.fromMap).toList();
  }

  Future<int> deletarMeta(int id) async {
    final db = await database;
    return db.delete('metas', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> contarMetas() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) AS c FROM metas');
    return (r.first['c'] as int?) ?? 0;
  }

  // ── Manutenção ───────────────────────────────────────────────────────────────

  Future<void> limparTudo() async {
    final db = await database;
    await db.delete('lancamentos');
    await db.delete('metas');
  }

  /// Substitui todos os dados (usado na restauração de backup).
  Future<void> restaurar(
      List<Lancamento> lancamentos, List<Meta> metas) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('lancamentos');
      await txn.delete('metas');
      for (final l in lancamentos) {
        await txn.insert('lancamentos', l.toMap()..remove('id'));
      }
      for (final m in metas) {
        await txn.insert('metas', m.toMap()..remove('id'));
      }
    });
  }
}
