# 🚀 Guia de Publicação na Google Play Store — FinanceiroFácil

Tudo que já foi preparado neste projeto e o passo a passo para publicar.

---

## ✅ Já configurado no projeto

| Item | Status |
|------|--------|
| `applicationId` definitivo (`com.financeirofacil.app`) | ✅ feito |
| Keystore de assinatura (`android/app/upload-keystore.jks`) | ✅ gerada |
| `key.properties` com as credenciais | ✅ criado |
| Assinatura de release no `build.gradle` | ✅ configurada |
| ProGuard/R8 (minify + shrink + regras) | ✅ ativado |
| Ícone do app (legacy + adaptativo) | ✅ gerado |
| `minSdk 23` (exigido pelo AdMob) | ✅ definido |
| Permissões no AndroidManifest | ✅ definidas |
| Política de privacidade (texto) | ✅ `PRIVACY_POLICY.md` |
| AdMob integrado (banner, intersticial, app open, 300×250) | ✅ feito |

---

## 🔑 1. Credenciais de assinatura (IMPORTANTE)

A keystore já foi gerada em `android/app/upload-keystore.jks` com:

```
storePassword = financeirofacil2026
keyPassword   = financeirofacil2026
keyAlias      = upload
```

> ⚠️ **GUARDE ESTE ARQUIVO E AS SENHAS EM LOCAL SEGURO.** Se perder a keystore,
> você **não conseguirá** publicar atualizações do app com a mesma identidade.
> Faça backup do `.jks` fora do projeto (ela está no `.gitignore` por segurança).
> Recomendado: trocar essas senhas por outras suas antes de publicar
> (gere uma nova keystore com `keytool` e atualize o `key.properties`).

---

## 📢 2. Trocar IDs do AdMob (teste → produção)

Os anúncios usam **IDs de teste do Google**. Antes de publicar:

1. Crie uma conta no [AdMob](https://admob.google.com) e cadastre o app.
2. Em `android/app/src/main/AndroidManifest.xml`, troque o `APPLICATION_ID`.
3. Em `lib/core/constants/ad_constants.dart`, troque todas as constantes pelos
   blocos de anúncio reais (veja `AD_SETUP.md`).

> Você pode publicar com os IDs de teste para validar, mas **não clique nos
> próprios anúncios reais** — isso viola as políticas do AdMob.

---

## 🏗️ 3. Gerar o App Bundle (.aab)

A Play Store exige o formato **.aab** (não .apk):

```bash
flutter build appbundle --release
```

Saída: `build/app/outputs/bundle/release/app-release.aab`

Para testar localmente um APK antes:
```bash
flutter build apk --release
```

---

## 📝 4. Criar o app no Play Console

1. Acesse [Play Console](https://play.google.com/console) (taxa única de US$ 25).
2. **Criar app** → nome "FinanceiroFácil", idioma português (Brasil), tipo
   "App", gratuito.
3. Preencha o **Painel de configuração**:
   - **Política de privacidade:** URL pública com o conteúdo de `PRIVACY_POLICY.md`.
   - **Acesso ao app:** sem login (todas as funções disponíveis).
   - **Classificação de conteúdo:** responda o questionário (finanças, com anúncios).
   - **Público-alvo:** 13+ (por causa dos anúncios).
   - **Anúncios:** marque "Sim, contém anúncios".
   - **Segurança de dados:** declare que os dados ficam no dispositivo e que o
     AdMob coleta o ID de publicidade (use `PRIVACY_POLICY.md` como base).

---

## 🖼️ 5. Ficha da loja (assets necessários)

Prepare e envie no Play Console:

| Asset | Especificação |
|-------|---------------|
| Ícone | 512×512 PNG (gerado a partir de `assets/icon/icon.png`) |
| Gráfico de destaque | 1024×500 PNG |
| Screenshots de celular | mín. 2, 16:9 ou 9:16 (use os prints do app) |
| Descrição curta | até 80 caracteres |
| Descrição completa | até 4000 caracteres |

Sugestão de descrição curta:
> "Controle gastos, simule investimentos e alcance suas metas financeiras."

---

## 🚢 6. Enviar para revisão

1. **Produção** → **Criar nova versão**.
2. Faça upload do `app-release.aab`.
3. Preencha as notas da versão.
4. **Revisar versão** → **Iniciar lançamento para produção**.

A revisão do Google leva de algumas horas a alguns dias.

---

## 🔄 7. Atualizações futuras

A cada nova versão, incremente em `pubspec.yaml`:
```yaml
version: 1.0.1+2   # versionName+versionCode (o build number deve sempre subir)
```
Depois `flutter build appbundle --release` e novo upload.
