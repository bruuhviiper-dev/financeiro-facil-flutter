/// Constantes de Ad Unit IDs do AdMob — uma por unidade de anúncio.
///
/// ⚠️  PRODUÇÃO: substitua CADA constante pelo ID real gerado no AdMob Console.
///    Crie um bloco de anúncio separado para cada posição para rastrear
///    performance individualmente (RPM e fill rate por tela).
///    Formato: ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX
class AdConstants {
  AdConstants._();

  // ── App Open ────────────────────────────────────────────────────────────────
  /// Exibido na abertura/retomada do app.
  /// PRODUÇÃO → App Open Ad no AdMob Console
  static const String appOpenAdUnitId =
      'ca-app-pub-3940256099942544/9257395921';

  // ── Interstitial ────────────────────────────────────────────────────────────
  /// Exibido após cada 3 lançamentos salvos.
  /// PRODUÇÃO → Interstitial no AdMob Console
  static const String interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  // ── Banners (rodapé de cada tela) ───────────────────────────────────────────
  /// PRODUÇÃO → Banner exclusivo para o Dashboard
  static const String dashboardBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// PRODUÇÃO → Banner exclusivo para Lançamentos
  static const String lancamentosBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// PRODUÇÃO → Banner exclusivo para Calculadoras
  static const String calculadorasBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// PRODUÇÃO → Banner exclusivo para Relatórios
  static const String relatoriosBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// PRODUÇÃO → Banner exclusivo para Configurações
  static const String configuracoesBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// PRODUÇÃO → Banner exclusivo para Comparador
  static const String comparadorBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// PRODUÇÃO → Banner exclusivo para Metas
  static const String metasBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// PRODUÇÃO → Banner exclusivo para Câmbio
  static const String cambioBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  /// PRODUÇÃO → Banner do TOPO do Dashboard (rodapé usa dashboardBannerAdUnitId)
  static const String dashboardTopBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';

  // ── Medium Rectangle 300×250 (resultado das calculadoras) ───────────────────
  /// Exibido inline após o resultado de cada calculadora.
  /// PRODUÇÃO → Banner 300×250 (Medium Rectangle) no AdMob Console
  static const String calculadorasMediumRectAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
}
