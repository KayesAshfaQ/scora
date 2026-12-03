import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Scora supporting Dark (default) and Light modes.
class ScoraColors extends ThemeExtension<ScoraColors> {
  final Color background;
  final Color card;
  final Color cardLight;
  final Color accentBlue;
  final Color accentGreen;
  final Color liveRed;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color divider;

  const ScoraColors({
    required this.background,
    required this.card,
    required this.cardLight,
    required this.accentBlue,
    required this.accentGreen,
    required this.liveRed,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.divider,
  });

  static const ScoraColors dark = ScoraColors(
    background: Color(0xFF0F1424),
    card: Color(0xFF1B2238),
    cardLight: Color(0xFF242C47),
    accentBlue: Color(0xFF3B82F6),
    accentGreen: Color(0xFF10B981),
    liveRed: Color(0xFFEF4444),
    textPrimary: Color(0xFFF9FAFB),
    textSecondary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF6B7280),
    divider: Color(0xFF2D3748),
  );

  static const ScoraColors light = ScoraColors(
    background: Color(0xFFF3F6FB),
    card: Color(0xFFFFFFFF),
    cardLight: Color(0xFFE8EEF7),
    accentBlue: Color(0xFF2563EB),
    accentGreen: Color(0xFF059669),
    liveRed: Color(0xFFDC2626),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    divider: Color(0xFFE2E8F0),
  );

  @override
  ScoraColors copyWith({
    Color? background,
    Color? card,
    Color? cardLight,
    Color? accentBlue,
    Color? accentGreen,
    Color? liveRed,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? divider,
  }) {
    return ScoraColors(
      background: background ?? this.background,
      card: card ?? this.card,
      cardLight: cardLight ?? this.cardLight,
      accentBlue: accentBlue ?? this.accentBlue,
      accentGreen: accentGreen ?? this.accentGreen,
      liveRed: liveRed ?? this.liveRed,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      divider: divider ?? this.divider,
    );
  }

  @override
  ScoraColors lerp(ThemeExtension<ScoraColors>? other, double t) {
    if (other is! ScoraColors) return this;
    return ScoraColors(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardLight: Color.lerp(cardLight, other.cardLight, t)!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
      accentGreen: Color.lerp(accentGreen, other.accentGreen, t)!,
      liveRed: Color.lerp(liveRed, other.liveRed, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
    );
  }
}

extension ScoraThemeContext on BuildContext {
  ScoraColors get scoraColors =>
      Theme.of(this).extension<ScoraColors>() ?? ScoraColors.dark;
}

class AppTheme {
  static ThemeData get darkTheme => _buildTheme(
        brightness: Brightness.dark,
        colors: ScoraColors.dark,
      );

  static ThemeData get lightTheme => _buildTheme(
        brightness: Brightness.light,
        colors: ScoraColors.light,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ScoraColors colors,
  }) {
    final isDark = brightness == Brightness.dark;
    final base = isDark ? ThemeData.dark() : ThemeData.light();

    return base.copyWith(
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.accentBlue,
        onPrimary: Colors.white,
        secondary: colors.accentGreen,
        onSecondary: Colors.white,
        error: colors.liveRed,
        onError: Colors.white,
        surface: colors.card,
        onSurface: colors.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: colors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        elevation: isDark ? 0 : 0.5,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: isDark
              ? BorderSide.none
              : BorderSide(color: colors.divider.withValues(alpha: 0.8)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.card,
        selectedColor: colors.accentBlue,
        disabledColor: colors.card,
        labelStyle: TextStyle(color: colors.textPrimary, fontSize: 13),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontSize: 13),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.accentBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      extensions: [colors],
    );
  }
}
