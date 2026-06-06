import 'package:flutter/material.dart';

// IDs AdMob ficam em ad_constants.dart

/// Categorias de receitas e despesas, com ícone e emoji associados.
class AppCategorias {
  AppCategorias._();

  static const List<String> despesas = [
    'Alimentação',
    'Transporte',
    'Moradia',
    'Saúde',
    'Educação',
    'Lazer',
    'Vestuário',
    'Assinaturas',
    'Outros',
  ];

  static const List<String> receitas = [
    'Salário',
    'Freelance',
    'Investimentos',
    'Vendas',
    'Outros',
  ];

  /// Ícone Material associado a cada categoria (usado nos avatares).
  static IconData icone(String categoria) {
    switch (categoria) {
      case 'Alimentação':
        return Icons.restaurant;
      case 'Transporte':
        return Icons.directions_car;
      case 'Moradia':
        return Icons.home;
      case 'Saúde':
        return Icons.local_hospital;
      case 'Educação':
        return Icons.school;
      case 'Lazer':
        return Icons.sports_esports;
      case 'Vestuário':
        return Icons.checkroom;
      case 'Assinaturas':
        return Icons.subscriptions;
      case 'Salário':
        return Icons.payments;
      case 'Freelance':
        return Icons.work;
      case 'Investimentos':
      case 'Investimento':
        return Icons.trending_up;
      case 'Vendas':
        return Icons.sell;
      default:
        return Icons.category;
    }
  }

  /// Emoji associado a cada categoria (usado em textos/labels).
  static String emoji(String categoria) {
    switch (categoria) {
      case 'Alimentação':
        return '🍔';
      case 'Transporte':
        return '🚗';
      case 'Moradia':
        return '🏠';
      case 'Saúde':
        return '💊';
      case 'Educação':
        return '🎓';
      case 'Lazer':
        return '🎮';
      case 'Vestuário':
        return '👕';
      case 'Assinaturas':
        return '📺';
      case 'Salário':
        return '💰';
      case 'Freelance':
        return '💼';
      case 'Investimentos':
      case 'Investimento':
        return '📈';
      case 'Vendas':
        return '🏷️';
      default:
        return '📦';
    }
  }

  /// Cor estável por categoria (para gráficos e avatares).
  static Color cor(String categoria) {
    final paleta = [
      const Color(0xFF2E7D32),
      const Color(0xFF1565C0),
      const Color(0xFFC62828),
      const Color(0xFFF57F17),
      const Color(0xFF6A1B9A),
      const Color(0xFF00838F),
      const Color(0xFF558B2F),
      const Color(0xFF4E342E),
      const Color(0xFF37474F),
      const Color(0xFFAD1457),
    ];
    return paleta[categoria.hashCode.abs() % paleta.length];
  }
}

/// Chaves usadas no SharedPreferences (perfil, onboarding etc.).
class PrefKeys {
  PrefKeys._();
  static const onboardingDone = 'onboarding_done';
  static const userName = 'user_name';
  static const salarioMensal = 'salario_mensal';
  static const darkMode = 'dark_mode';
}
