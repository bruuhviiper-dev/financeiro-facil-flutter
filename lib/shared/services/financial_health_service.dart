import 'package:flutter/material.dart';

class SaudeFinanceira {
  SaudeFinanceira({
    required this.score,
    required this.classificacao,
    required this.cor,
    required this.dica,
  });

  final int score;
  final String classificacao;
  final Color cor;
  final String dica;
}

/// Calcula um "score de saúde financeira" de 0 a 100 com base em:
/// - Taxa de poupança (gasta menos que ganha) — até 50 pts
/// - Possui metas financeiras — até 25 pts
/// - Constância de uso (streak) — até 25 pts
class FinancialHealthService {
  FinancialHealthService._();

  static SaudeFinanceira calcular({
    required double receitas,
    required double despesas,
    required int qtdMetas,
    required int streakDias,
  }) {
    // 1) Taxa de poupança (até 50)
    double pontosPoupanca;
    if (receitas <= 0) {
      pontosPoupanca = despesas > 0 ? 0 : 15; // sem receita registrada
    } else {
      final taxa = (receitas - despesas) / receitas; // pode ser negativa
      // taxa >= 0.30 → 50 pts; taxa <= -0.20 → 0 pts (linear entre)
      final norm = ((taxa + 0.20) / 0.50).clamp(0.0, 1.0);
      pontosPoupanca = norm * 50;
    }

    // 2) Metas (até 25)
    final pontosMetas = qtdMetas >= 2 ? 25.0 : (qtdMetas == 1 ? 15.0 : 0.0);

    // 3) Constância / streak (até 25)
    final pontosStreak = (streakDias / 7 * 25).clamp(0.0, 25.0);

    final score = (pontosPoupanca + pontosMetas + pontosStreak).round();

    String classificacao;
    Color cor;
    String dica;
    if (score >= 80) {
      classificacao = 'Excelente';
      cor = const Color(0xFF2E7D32);
      dica = 'Suas finanças estão saudáveis. Continue investindo!';
    } else if (score >= 60) {
      classificacao = 'Boa';
      cor = const Color(0xFF689F38);
      dica = 'Bom caminho! Tente aumentar sua taxa de poupança.';
    } else if (score >= 40) {
      classificacao = 'Regular';
      cor = const Color(0xFFF9A825);
      dica = 'Crie metas e registre seus gastos com constância.';
    } else {
      classificacao = 'Atenção';
      cor = const Color(0xFFC62828);
      dica = 'Gaste menos que ganha e defina uma reserva de emergência.';
    }

    return SaudeFinanceira(
      score: score,
      classificacao: classificacao,
      cor: cor,
      dica: dica,
    );
  }
}
