# FinanceiroFácil

App Flutter de controle financeiro pessoal, calculadoras de investimento e câmbio, monetizado com Google AdMob.

## Funcionalidades

| Área | Recursos |
|------|----------|
| **Dashboard** | Saldo do mês, score de Saúde Financeira (0–100), streak 🔥, sparkline da semana, próximas contas, banner topo + rodapé, FAB de lançamento rápido |
| **Lançamentos** | Receitas/despesas com ícones por categoria, busca, filtro por período/categoria, swipe para excluir, edição, foto do comprovante |
| **Calculadoras** | Juros compostos · Investimento mensal · CDI/Selic · Comparador (CDB/LCI/Tesouro/Poupança) · Aposentadoria — banner 300×250 após o cálculo |
| **Relatórios** | Pizza por categoria, linha de evolução do saldo (6 meses), barras receitas×despesas, filtro de período |
| **Metas** | Criar metas com prazo, barra de progresso, notificação 50%/100%, exemplo "Reserva de Emergência" |
| **Câmbio** | USD/EUR/GBP/BTC/ARS → BRL (API gratuita), atualização automática, histórico local |
| **Configurações** | Nome, salário mensal, tema claro/escuro, exportar CSV, backup/restore JSON, sobre |
| **Onboarding** | 3 telas de boas-vindas na primeira execução |
| **Notificações** | Diária às 20h, semanal (domingo 10h), alerta quando despesas passam de 80% da receita |

## Stack e pacotes

`google_mobile_ads` · `fl_chart` · `sqflite` · `shared_preferences` · `provider` ·
`intl` · `flutter_local_notifications` · `timezone` · `http` · `image_picker` ·
`permission_handler` · `share_plus` · `path_provider` · `package_info_plus`

## Como rodar

```bash
flutter pub get
flutter run                 # Android (dispositivo/emulador)
flutter run -d windows      # Windows (preview no PC; anúncios não aparecem no desktop)
```

> Os anúncios AdMob só carregam em **Android/iOS**. No Windows o app roda normalmente, apenas sem anúncios (há guarda de plataforma em `lib/core/utils/platform_utils.dart`).

---

## ⚠️ Configurar AdMob para produção

### 1. App ID — `android/app/src/main/AndroidManifest.xml`

```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX" /> <!-- seu App ID real -->
```

### 2. Ad Unit IDs — `lib/core/constants/ad_constants.dart`

Todas as unidades de anúncio ficam centralizadas neste arquivo, **uma constante por posição/tela** (para medir performance individualmente). Substitua cada uma pelo ID real:

| Constante | Posição |
|-----------|---------|
| `appOpenAdUnitId` | App Open (abertura/retomada) |
| `interstitialAdUnitId` | Intersticial (a cada 3 lançamentos, cap 5 min) |
| `dashboardTopBannerAdUnitId` / `dashboardBannerAdUnitId` | Banner topo / rodapé do Dashboard |
| `lancamentosBannerAdUnitId` | Banner de Lançamentos |
| `calculadorasBannerAdUnitId` | Banner de Calculadoras |
| `calculadorasMediumRectAdUnitId` | Retângulo 300×250 após cálculo |
| `relatoriosBannerAdUnitId` | Banner de Relatórios |
| `metasBannerAdUnitId` | Banner de Metas |
| `cambioBannerAdUnitId` | Banner de Câmbio |
| `configuracoesBannerAdUnitId` | Banner de Configurações |

> Os valores atuais são os **IDs de teste oficiais do Google**. Troque antes de publicar.

### Onde encontrar os IDs reais
1. [AdMob Console](https://admob.google.com) → seu app
2. **App ID**: Configurações do app
3. **Ad Unit IDs**: Blocos de anúncio → criar bloco (Banner, Intersticial, App Open, etc.)

---

## Estrutura de pastas

```
lib/
├── main.dart
├── core/
│   ├── theme/app_theme.dart
│   ├── constants/ad_constants.dart      ← IDs AdMob (um por tela)
│   ├── constants/app_constants.dart     ← categorias + ícones
│   ├── database/database_helper.dart    ← SQLite v2 (lançamentos + metas)
│   └── utils/platform_utils.dart        ← guarda de plataforma (ads)
├── features/
│   ├── onboarding/
│   ├── dashboard/
│   ├── lancamentos/
│   ├── calculadoras/   (juros, invest., CDI, comparador, aposentadoria)
│   ├── relatorios/
│   ├── metas/
│   ├── cambio/
│   └── configuracoes/  (config, perfil, mais)
└── shared/
    ├── models/         (lancamento, meta)
    ├── services/       (notificações, câmbio, backup, saúde financeira, ads)
    └── widgets/        (banner_ad_widget, medium_rectangle_ad_widget, app_bar_with_ad)
```

## Build para a Play Store

```bash
flutter build appbundle --release
# build/app/outputs/bundle/release/app-release.aab
```
