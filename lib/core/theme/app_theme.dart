import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tema do FinanceiroFácil — visual moderno de app de finanças.
/// Foco em contraste correto (modo claro) e hierarquia visual limpa.
class AppTheme {
  AppTheme._();

  // ── Paleta ───────────────────────────────────────────────────────────────────
  static const Color _primary = Color(0xFF1B7A4B); // verde esmeralda
  static const Color _primaryDark = Color(0xFF14613B);
  static const Color _accent = Color(0xFF22C55E);

  static const Color _bgLight = Color(0xFFF5F7F8);
  static const Color _surfaceLight = Colors.white;
  static const Color _textPrimaryLight = Color(0xFF1A1C1E);
  static const Color _textSecondaryLight = Color(0xFF5A6068);
  static const Color _outlineLight = Color(0xFFE2E6EA);

  static const Color _bgDark = Color(0xFF0F1413);
  static const Color _surfaceDark = Color(0xFF1A211E);
  static const Color _surfaceDark2 = Color(0xFF222A27);
  static const Color _textPrimaryDark = Color(0xFFE6E9E7);
  static const Color _textSecondaryDark = Color(0xFF9BA4A0);

  static const Color _positive = Color(0xFF16A34A);
  static const Color _negative = Color(0xFFE0483B);

  // ── Tema Claro ───────────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final scheme = const ColorScheme.light(
      primary: _primary,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD7F0E1),
      onPrimaryContainer: Color(0xFF0C3D24),
      secondary: _accent,
      onSecondary: Colors.white,
      surface: _surfaceLight,
      onSurface: _textPrimaryLight,
      surfaceContainerHighest: Color(0xFFEDF1F3),
      outline: _outlineLight,
      outlineVariant: _outlineLight,
      error: _negative,
    );

    return _base(
      scheme: scheme,
      brightness: Brightness.light,
      scaffoldBg: _bgLight,
      surface: _surfaceLight,
      textPrimary: _textPrimaryLight,
      textSecondary: _textSecondaryLight,
      outline: _outlineLight,
      navBg: Colors.white,
      inputFill: const Color(0xFFF1F4F6),
      statusBarIconBrightness: Brightness.dark,
    );
  }

  // ── Tema Escuro ──────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final scheme = const ColorScheme.dark(
      primary: _accent,
      onPrimary: Color(0xFF062314),
      primaryContainer: Color(0xFF1E4D34),
      onPrimaryContainer: Color(0xFFCDEFD9),
      secondary: _primary,
      onSecondary: Colors.white,
      surface: _surfaceDark,
      onSurface: _textPrimaryDark,
      surfaceContainerHighest: _surfaceDark2,
      outline: Color(0xFF323B37),
      outlineVariant: Color(0xFF323B37),
      error: Color(0xFFFF6B5E),
    );

    return _base(
      scheme: scheme,
      brightness: Brightness.dark,
      scaffoldBg: _bgDark,
      surface: _surfaceDark,
      textPrimary: _textPrimaryDark,
      textSecondary: _textSecondaryDark,
      outline: const Color(0xFF323B37),
      navBg: _surfaceDark,
      inputFill: _surfaceDark2,
      statusBarIconBrightness: Brightness.light,
    );
  }

  // ── Base compartilhada ───────────────────────────────────────────────────────
  static ThemeData _base({
    required ColorScheme scheme,
    required Brightness brightness,
    required Color scaffoldBg,
    required Color surface,
    required Color textPrimary,
    required Color textSecondary,
    required Color outline,
    required Color navBg,
    required Color inputFill,
    required Brightness statusBarIconBrightness,
  }) {
    final isLight = brightness == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      splashFactory: InkSparkle.splashFactory,

      // AppBar limpo (branco/superfície com título escuro) — visual bancário moderno
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: statusBarIconBrightness,
          statusBarBrightness: brightness,
        ),
      ),

      // NavigationBar (M3) — ESTE é o tema realmente usado pelo menu inferior.
      // Define cores explícitas para garantir contraste no modo claro.
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: navBg,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        indicatorColor: _primary.withOpacity(isLight ? 0.14 : 0.26),
        indicatorShape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isLight ? _primaryDark : _accent)
                : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? (isLight ? _primaryDark : _accent) : textSecondary,
          );
        }),
      ),

      // TabBar (usado nas Calculadoras)
      tabBarTheme: TabBarThemeData(
        labelColor: isLight ? _primaryDark : _accent,
        unselectedLabelColor: textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: isLight ? _primary : _accent, width: 2.5),
          insets: const EdgeInsets.symmetric(horizontal: 4),
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: outline, width: 1),
        ),
      ),

      // Inputs preenchidos e arredondados
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: textSecondary.withOpacity(0.8)),
        labelStyle: TextStyle(color: textSecondary),
        floatingLabelStyle: TextStyle(color: isLight ? _primary : _accent),
        prefixIconColor: textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: isLight ? _primary : _accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isLight ? _primaryDark : _accent,
          minimumSize: const Size(0, 50),
          side: BorderSide(color: isLight ? _primary : _accent, width: 1.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
          textStyle:
              const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isLight ? _primaryDark : _accent,
          textStyle:
              const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: isLight ? const Color(0xFFEDF1F3) : _surfaceDark2,
        selectedColor: _primary.withOpacity(isLight ? 0.16 : 0.3),
        side: BorderSide.none,
        labelStyle: TextStyle(
            color: textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
        secondaryLabelStyle: TextStyle(color: isLight ? _primaryDark : _accent),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        titleTextStyle: TextStyle(
            color: textPrimary, fontSize: 15, fontWeight: FontWeight.w600),
        subtitleTextStyle: TextStyle(color: textSecondary, fontSize: 13),
      ),

      dividerTheme: DividerThemeData(color: outline, thickness: 1, space: 1),

      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      progressIndicatorTheme:
          ProgressIndicatorThemeData(color: isLight ? _primary : _accent),

      textTheme: _textTheme(textPrimary, textSecondary),

      extensions: const [
        AppColors(positive: _positive, negative: _negative),
      ],
    );
  }

  static TextTheme _textTheme(Color primary, Color secondary) {
    return TextTheme(
      headlineMedium: TextStyle(
          color: primary, fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineSmall: TextStyle(
          color: primary, fontWeight: FontWeight.w700, letterSpacing: -0.3),
      titleLarge: TextStyle(
          color: primary, fontWeight: FontWeight.w700, letterSpacing: -0.2),
      titleMedium: TextStyle(color: primary, fontWeight: FontWeight.w700),
      titleSmall: TextStyle(color: primary, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(color: primary),
      bodyMedium: TextStyle(color: primary),
      bodySmall: TextStyle(color: secondary),
      labelLarge: TextStyle(color: primary, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(color: secondary),
    );
  }
}

/// Cores semânticas (receita/despesa) acessíveis via Theme.of(context).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.positive, required this.negative});

  final Color positive;
  final Color negative;

  @override
  AppColors copyWith({Color? positive, Color? negative}) =>
      AppColors(positive: positive ?? this.positive, negative: negative ?? this.negative);

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
    );
  }
}
