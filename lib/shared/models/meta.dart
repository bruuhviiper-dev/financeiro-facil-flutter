class Meta {
  Meta({
    this.id,
    required this.nome,
    required this.valorAlvo,
    required this.valorAtual,
    required this.prazo,
    this.notificou50 = false,
    this.notificou100 = false,
  });

  final int? id;
  final String nome;
  final double valorAlvo;
  final double valorAtual;
  final DateTime prazo;

  /// Controle para não repetir notificação de marco.
  final bool notificou50;
  final bool notificou100;

  /// Progresso de 0.0 a 1.0.
  double get progresso =>
      valorAlvo <= 0 ? 0 : (valorAtual / valorAlvo).clamp(0.0, 1.0);

  double get percentual => progresso * 100;

  bool get concluida => valorAtual >= valorAlvo;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'nome': nome,
        'valor_alvo': valorAlvo,
        'valor_atual': valorAtual,
        'prazo': prazo.toIso8601String(),
        'notificou_50': notificou50 ? 1 : 0,
        'notificou_100': notificou100 ? 1 : 0,
      };

  static Meta fromMap(Map<String, dynamic> m) => Meta(
        id: m['id'] as int?,
        nome: m['nome'] as String,
        valorAlvo: (m['valor_alvo'] as num).toDouble(),
        valorAtual: (m['valor_atual'] as num).toDouble(),
        prazo: DateTime.parse(m['prazo'] as String),
        notificou50: (m['notificou_50'] as int? ?? 0) == 1,
        notificou100: (m['notificou_100'] as int? ?? 0) == 1,
      );

  Meta copyWith({
    int? id,
    String? nome,
    double? valorAlvo,
    double? valorAtual,
    DateTime? prazo,
    bool? notificou50,
    bool? notificou100,
  }) =>
      Meta(
        id: id ?? this.id,
        nome: nome ?? this.nome,
        valorAlvo: valorAlvo ?? this.valorAlvo,
        valorAtual: valorAtual ?? this.valorAtual,
        prazo: prazo ?? this.prazo,
        notificou50: notificou50 ?? this.notificou50,
        notificou100: notificou100 ?? this.notificou100,
      );
}
