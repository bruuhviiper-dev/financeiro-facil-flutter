import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:financeiro_facil/main.dart';

/// Teste de fumaça: percorre todas as abas e abre uma tela secundária,
/// garantindo que nenhuma tela quebra (regressão do bug de localização)
/// e que a navegação possui botão de voltar.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('todas as abas renderizam e há botão de voltar', (tester) async {
    // Pula onboarding e a criação do exemplo de meta.
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'meta_exemplo_criada': true,
    });

    await tester.pumpWidget(const FinanceiroFacilApp());
    // Deixa os providers (DB/prefs) carregarem sem usar pumpAndSettle
    // (há indicadores de progresso que nunca "assentam").
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }

    // Saiu do gate e está na tela principal.
    expect(find.byType(NavigationBar), findsOneWidget);

    // Percorre cada aba e garante que nenhuma lança exceção ao renderizar.
    for (final label in ['Lançar', 'Calc', 'Metas', 'Relatórios', 'Mais', 'Início']) {
      await tester.tap(find.text(label).last);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(tester.takeException(), isNull, reason: 'Exceção na aba "$label"');
    }

    // Abre "Mais" → "Conversor de Câmbio" e confere o botão de voltar.
    await tester.tap(find.text('Mais').last);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Conversor de Câmbio'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(tester.takeException(), isNull, reason: 'Exceção ao abrir Câmbio');
    expect(find.byType(BackButton), findsOneWidget,
        reason: 'Tela secundária deve ter botão de voltar');

    // Volta para a tela principal.
    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
