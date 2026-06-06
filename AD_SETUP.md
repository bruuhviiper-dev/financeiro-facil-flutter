# 📢 Configuração de Anúncios — AdMob

> **AdMob é o veículo de anúncios para apps mobile do Google.**
> O AdSense é apenas para **sites** e não funciona em apps Android/iOS — por
> isso este app usa o AdMob (pacote `google_mobile_ads`).

## Formatos já implementados

| Formato | Onde aparece | Arquivo |
|---------|--------------|---------|
| **Banner 320×50** | Rodapé de todas as telas | `lib/shared/widgets/banner_ad_widget.dart` |
| **Banner topo** | Topo do Dashboard | `dashboard_screen.dart` |
| **Medium Rectangle 300×250** | Após o resultado das calculadoras | `lib/shared/widgets/medium_rectangle_ad_widget.dart` |
| **Intersticial** | A cada 3 lançamentos (cap de 5 min) | `lib/shared/services/interstitial_ad_service.dart` |
| **App Open** | Ao abrir/retomar o app | `lib/shared/services/app_open_ad_service.dart` |

Todas as unidades têm **IDs separados por tela** em
`lib/core/constants/ad_constants.dart` (boa prática para medir desempenho).

---

## Exemplo de uso do banner (já aplicado nas telas)

```dart
import '../../shared/widgets/banner_ad_widget.dart';
import '../../core/constants/ad_constants.dart';

// No rodapé de uma tela:
Column(
  children: [
    Expanded(child: /* conteúdo da tela */),
    const BannerAdWidget(adUnitId: AdConstants.dashboardBannerAdUnitId),
  ],
)
```

Retângulo 300×250 (após um resultado):
```dart
import '../../shared/widgets/medium_rectangle_ad_widget.dart';
// ...
if (temResultado) const MediumRectangleAdWidget(),
```

---

## 🔁 Trocar IDs de teste por produção

### 1. App ID — `android/app/src/main/AndroidManifest.xml`
```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-XXXXXXXXXXXXXXXX~XXXXXXXXXX" /> <!-- seu App ID -->
```

### 2. Ad Units — `lib/core/constants/ad_constants.dart`
```dart
// ANTES (teste)
static const String dashboardBannerAdUnitId =
    'ca-app-pub-3940256099942544/6300978111';

// DEPOIS (produção — gere um bloco por posição no AdMob)
static const String dashboardBannerAdUnitId =
    'ca-app-pub-SEUID/SEUBLOCO';
```

### IDs de teste oficiais (mantidos por enquanto)
| Formato | ID de teste |
|---------|-------------|
| App ID | `ca-app-pub-3940256099942544~3347511713` |
| Banner | `ca-app-pub-3940256099942544/6300978111` |
| Intersticial | `ca-app-pub-3940256099942544/1033173712` |
| App Open | `ca-app-pub-3940256099942544/9257395921` |

---

## ⚠️ Regras importantes do AdMob

1. **Nunca clique nos próprios anúncios reais** — gera banimento.
2. Durante o desenvolvimento, use **sempre IDs de teste** (já configurados).
3. Para testar com seu dispositivo real sem risco, registre-o como
   *test device* no `MobileAds.instance.updateRequestConfiguration(...)`.
4. Anúncios podem demorar algumas horas para começar a ser exibidos após a
   criação dos blocos novos.
