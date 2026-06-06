# ── Flutter ──────────────────────────────────────────────────────────────────
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.** { *; }

# ── Google Mobile Ads (AdMob) ────────────────────────────────────────────────
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.ads.** { *; }
-dontwarn com.google.android.gms.ads.**

# ── sqflite ──────────────────────────────────────────────────────────────────
-keep class com.tekartik.sqflite.** { *; }

# ── flutter_local_notifications ──────────────────────────────────────────────
-keep class com.dexterous.** { *; }
-keep class * extends com.dexterous.flutterlocalnotifications.** { *; }

# Mantém anotações usadas por GSON (flutter_local_notifications)
-keepattributes *Annotation*
-keepattributes Signature
-dontwarn javax.annotation.**

# ── image_picker / permission_handler ────────────────────────────────────────
-keep class androidx.lifecycle.** { *; }
