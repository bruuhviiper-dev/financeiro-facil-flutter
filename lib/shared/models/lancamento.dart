enum TipoLancamento { receita, despesa }

class Lancamento {
  Lancamento({
    this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    required this.data,
    this.fotoPath,
  });

  final int? id;
  final String descricao;
  final double valor;
  final TipoLancamento tipo;
  final String categoria;
  final DateTime data;

  /// Caminho local da foto do comprovante (opcional).
  final String? fotoPath;

  /// true se a data do lançamento ainda está no futuro (conta a pagar).
  bool get isFuturo => data.isAfter(DateTime.now());

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'descricao': descricao,
        'valor': valor,
        'tipo': tipo.name,
        'categoria': categoria,
        'data': data.toIso8601String(),
        'foto_path': fotoPath,
      };

  static Lancamento fromMap(Map<String, dynamic> m) => Lancamento(
        id: m['id'] as int?,
        descricao: m['descricao'] as String,
        valor: (m['valor'] as num).toDouble(),
        tipo: TipoLancamento.values.firstWhere((e) => e.name == m['tipo']),
        categoria: m['categoria'] as String,
        data: DateTime.parse(m['data'] as String),
        fotoPath: m['foto_path'] as String?,
      );

  Lancamento copyWith({
    int? id,
    String? descricao,
    double? valor,
    TipoLancamento? tipo,
    String? categoria,
    DateTime? data,
    String? fotoPath,
  }) =>
      Lancamento(
        id: id ?? this.id,
        descricao: descricao ?? this.descricao,
        valor: valor ?? this.valor,
        tipo: tipo ?? this.tipo,
        categoria: categoria ?? this.categoria,
        data: data ?? this.data,
        fotoPath: fotoPath ?? this.fotoPath,
      );
}
