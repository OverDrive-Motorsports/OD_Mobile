/*
 ##
 ## OverDrive 2026
 ## All Technical rights reserved
 ##
 ## app_theme.dart - Centralized app theme, colors, and text styles.
 ##
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color gold = Color(0xFFC9A84C);
  static const Color red = Color(0xFFE8002D);
  static const Color blue = Color(0xFF0A84FF);
  static const Color green = Color(0xFF32D74B);

  static const Color grayOpaque = Color(0xFF262628);
  static const Color graySurface = Color(0xFF161616);
  static const Color grayText = Color(0x8CFFFFFF);

  static const Color background = black;
  static const Color surface = graySurface;
  static const Color surfaceElevated = grayOpaque;
  static const Color inputSurface = grayOpaque;
  static const Color toastSurface = grayOpaque;
  static const Color handle = grayText;
  static const Color divider = Color(0x14FFFFFF);
  static const Color border = Color(0x1FFFFFFF);
  static const Color overlay = Color(0x99000000);
  static const Color scrim = Color(0x1F000000);

  static const Color textPrimary = white;
  static const Color textSecondary = grayText;
  static const Color textMuted = Color(0xA8FFFFFF);

  static const Color accent = gold;
  static const Color surfaceBorder = border;
  static const Color error = red;

  // Design 2026

  static const Color goldPrimary = Color(0xFFD6B05C);
  static const Color goldGradientTop = Color(0xFFE7CA85);
  static const Color goldGradientBottom = Color(0xFFD6B05C);
  static const Color goldLink = Color(0xFFC9A03A);
  static const Color goldFocus = Color(0xFFF0C75E);
  static const Color onGold = Color(0xFF1A1A18);

  static const Color perfRecord = Color(0xFFB55CFF);
  static const Color perfWarning = Color(0xFFFF9D0A);
  static const Color perfWorse = Color(0xFFFF4433);

  static const Color dangerBackground = Color(0x2BFF5C50);

  static const Color devBackground = Color(0xFF0B0B0A);
  static const Color devText = Color(0xFFDADAD3);
  static const Color devTextMuted = Color(0xFFBDBDB5);
  static const Color devHttpError = Color(0xFFFF6A5C);
  static const Color devAppError = Color(0xFFFFA72B);
  static const Color devAccent = Color(0xFFE3C06E);
}

// Colors that change between dark and light mode.
// Usage: context.palette.background
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.card,
    required this.cardGradient,
    required this.surface2,
    required this.well,
    required this.thumb,
    required this.sheet,
    required this.bar,
    required this.greyButton,
    required this.greyButtonHighlight,
    required this.greyButtonShadows,
    required this.danger,
    required this.textPrimary,
    required this.textSecondary,
    required this.hairline,
    required this.line,
    required this.edge,
    required this.goldText,
    required this.perfBetter,
    required this.tabSelected,
  });

  final Color background;
  final Color card;
  final List<Color> cardGradient;
  final Color surface2;
  final Color well;
  final Color thumb;
  final Color sheet;
  final Color bar;
  final Color greyButton;
  final Color greyButtonHighlight;
  final List<BoxShadow> greyButtonShadows;
  final Color danger;
  final Color textPrimary;
  final Color textSecondary;
  final Color hairline;
  final Color line;
  final Color edge;
  final Color goldText;
  final Color perfBetter;
  final Color tabSelected;

  static const dark = AppPalette(
    background: Color(0xFF161615),
    card: Color(0xFF262624),
    cardGradient: [Color(0xFF292926), Color(0xFF232321)],
    surface2: Color(0xFF34342F),
    well: Color(0xFF222220),
    thumb: Color(0xFF46463F),
    sheet: Color(0xFF1D1D1B),
    bar: Color(0xC72A2A27),
    greyButton: Color(0x1CFFFFFF),
    greyButtonHighlight: Color(0x1AFFFFFF),
    greyButtonShadows: [],
    danger: Color(0xFFFF5647),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA9A9A1),
    hairline: Color(0x12FFFFFF),
    line: Color(0x1FFFFFFF),
    edge: Color(0x29FFFFFF),
    goldText: Color(0xFFD9B45F),
    perfBetter: Color(0xFF1FE37C),
    tabSelected: Color(0x1FFFFFFF),
  );

  static const light = AppPalette(
    background: Color(0xFFF2F1ED),
    card: Color(0xFFFFFFFF),
    cardGradient: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    surface2: Color(0xFFE4E3DC),
    well: Color(0xFFE3E2DB),
    thumb: Color(0xFFFFFFFF),
    sheet: Color(0xFFF2F1ED),
    bar: Color(0xCCFFFFFF),
    greyButton: Color(0xFFFFFFFF),
    greyButtonHighlight: Color(0x00FFFFFF),
    greyButtonShadows: [
      BoxShadow(color: Color(0x1F1E1E1C), blurRadius: 2, offset: Offset(0, 1)),
      BoxShadow(color: Color(0x0F1E1E1C), blurRadius: 14, offset: Offset(0, 4)),
    ],
    danger: Color(0xFFD11507),
    textPrimary: Color(0xFF1E1E1C),
    textSecondary: Color(0xFF5E5E57),
    hairline: Color(0x141E1E1C),
    line: Color(0x211E1E1C),
    edge: Color(0x1F1E1E1C),
    goldText: Color(0xFF7A5C14),
    perfBetter: Color(0xFF007A35),
    tabSelected: Color(0x141E1E1C),
  );

  static AppPalette of(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return theme.extension<AppPalette>() ?? (isLight ? light : dark);
  }

  @override
  AppPalette copyWith({
    Color? background,
    Color? card,
    List<Color>? cardGradient,
    Color? surface2,
    Color? well,
    Color? thumb,
    Color? sheet,
    Color? bar,
    Color? greyButton,
    Color? greyButtonHighlight,
    List<BoxShadow>? greyButtonShadows,
    Color? danger,
    Color? textPrimary,
    Color? textSecondary,
    Color? hairline,
    Color? line,
    Color? edge,
    Color? goldText,
    Color? perfBetter,
    Color? tabSelected,
  }) {
    return AppPalette(
      background: background ?? this.background,
      card: card ?? this.card,
      cardGradient: cardGradient ?? this.cardGradient,
      surface2: surface2 ?? this.surface2,
      well: well ?? this.well,
      thumb: thumb ?? this.thumb,
      sheet: sheet ?? this.sheet,
      bar: bar ?? this.bar,
      greyButton: greyButton ?? this.greyButton,
      greyButtonHighlight: greyButtonHighlight ?? this.greyButtonHighlight,
      greyButtonShadows: greyButtonShadows ?? this.greyButtonShadows,
      danger: danger ?? this.danger,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      hairline: hairline ?? this.hairline,
      line: line ?? this.line,
      edge: edge ?? this.edge,
      goldText: goldText ?? this.goldText,
      perfBetter: perfBetter ?? this.perfBetter,
      tabSelected: tabSelected ?? this.tabSelected,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;

    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;

    return AppPalette(
      background: mix(background, other.background),
      card: mix(card, other.card),
      cardGradient: [
        mix(cardGradient[0], other.cardGradient[0]),
        mix(cardGradient[1], other.cardGradient[1]),
      ],
      surface2: mix(surface2, other.surface2),
      well: mix(well, other.well),
      thumb: mix(thumb, other.thumb),
      sheet: mix(sheet, other.sheet),
      bar: mix(bar, other.bar),
      greyButton: mix(greyButton, other.greyButton),
      greyButtonHighlight: mix(greyButtonHighlight, other.greyButtonHighlight),
      greyButtonShadows: BoxShadow.lerpList(
        greyButtonShadows,
        other.greyButtonShadows,
        t,
      )!,
      danger: mix(danger, other.danger),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      hairline: mix(hairline, other.hairline),
      line: mix(line, other.line),
      edge: mix(edge, other.edge),
      goldText: mix(goldText, other.goldText),
      perfBetter: mix(perfBetter, other.perfBetter),
      tabSelected: mix(tabSelected, other.tabSelected),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => AppPalette.of(this);
}

// App text styles. Pass a context.palette color to follow the theme.
class AppTextStyles {
  AppTextStyles._();

  // Orbitron display title, kept for the current screens.
  static TextStyle display({Color color = AppColors.textPrimary}) =>
      GoogleFonts.orbitron(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: -0.5,
      );

  static const TextStyle _baseText = TextStyle(
    fontFamilyFallback: ['Helvetica Neue', 'Helvetica'],
  );

  // Default body text, readable size for most content.
  static TextStyle body({Color color = AppColors.textPrimary}) => _baseText
      .copyWith(fontSize: 15, fontWeight: FontWeight.w400, color: color);

  // Bold body text, to stress a value inside body text.
  static TextStyle bodyBold({Color color = AppColors.textPrimary}) => _baseText
      .copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: color);

  // Small grey text for details that are not needed to act.
  static TextStyle caption({Color color = AppColors.textSecondary}) => _baseText
      .copyWith(fontSize: 13, fontWeight: FontWeight.w400, color: color);

  // Small spaced label, to name a value without taking room.
  static TextStyle label({Color color = AppColors.textMuted}) =>
      _baseText.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
        letterSpacing: 0.8,
      );

  static const List<FontFeature> _tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  // Race name on a race screen. Serif makes the race name easy to recognize.
  static TextStyle raceTitle({
    double fontSize = 52,
    Color color = AppColors.textPrimary,
  }) => GoogleFonts.sourceSerif4(
    fontSize: fontSize,
    fontWeight: FontWeight.w600,
    height: 1.05,
    color: color,
  );

  // Race name in lists and cards. Same serif voice as the big race title.
  static TextStyle raceTitleSmall({
    double fontSize = 20,
    Color color = AppColors.textPrimary,
  }) => GoogleFonts.sourceSerif4(
    fontSize: fontSize,
    fontWeight: FontWeight.w600,
    color: color,
  );

  // Title of a screen that is not about one race (Calendar, Profile).
  static TextStyle screenTitle({Color color = AppColors.textPrimary}) =>
      _baseText.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color,
      );

  // Title of a group of cards or rows, often with a gold link on the right.
  static TextStyle sectionTitle({Color color = AppColors.textPrimary}) =>
      _baseText.copyWith(
        fontSize: 21,
        fontWeight: FontWeight.w700,
        color: color,
      );

  // Title inside a card, only when the card needs a name.
  static TextStyle cardTitle({Color color = AppColors.textPrimary}) => _baseText
      .copyWith(fontSize: 19, fontWeight: FontWeight.w700, color: color);

  // Main text of a list row. Bolder when followed so the user finds their car.
  static TextStyle rowTitle({
    bool followed = false,
    Color color = AppColors.textPrimary,
  }) => _baseText.copyWith(
    fontSize: 16.5,
    fontWeight: followed ? FontWeight.w700 : FontWeight.w600,
    color: color,
  );

  // Secondary row text (team, place, time). Grey so the main text stands out.
  static TextStyle rowSubtitle({Color color = AppColors.textSecondary}) =>
      _baseText.copyWith(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        color: color,
      );

  // Explanations in sheets and panels. Tall line height for easy reading.
  static TextStyle paragraph({Color color = AppColors.textPrimary}) =>
      _baseText.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color,
      );

  // The one number to read at a glance, even from the TV. Only one per card.
  static TextStyle bigNumber({
    double fontSize = 64,
    Color color = AppColors.textPrimary,
  }) => _baseText.copyWith(
    fontSize: fontSize,
    fontWeight: FontWeight.w600,
    height: 1,
    fontFeatures: _tabularFigures,
    color: color,
  );

  // Gaps, times, points. Fixed-width digits keep columns aligned.
  static TextStyle tableNumber({Color color = AppColors.textPrimary}) =>
      _baseText.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w500,
        fontFeatures: _tabularFigures,
        color: color,
      );

  // Text of a large button. Dark by default to read on gold.
  static TextStyle buttonLabel({Color color = AppColors.onGold}) => _baseText
      .copyWith(fontSize: 17, fontWeight: FontWeight.w700, color: color);

  // Text of a compact button inside a card, bar or row.
  static TextStyle buttonLabelCompact({Color color = AppColors.textPrimary}) =>
      _baseText.copyWith(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        color: color,
      );

  // Gold link next to a section title, to open the rest of the section.
  static TextStyle link({Color color = AppColors.goldLink}) => _baseText
      .copyWith(fontSize: 16, fontWeight: FontWeight.w600, color: color);

  // Label under a tab bar icon. Smallest text size of the app.
  static TextStyle tabLabel({Color color = AppColors.textPrimary}) => _baseText
      .copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: color);

  // Code text in debug error panels. Monospace so it never looks like the app.
  static TextStyle devCode({Color color = AppColors.devText}) => TextStyle(
    fontFamily: 'Menlo',
    fontFamilyFallback: const ['Courier', 'monospace'],
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: color,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.black,
      surface: AppColors.surface,
      error: AppColors.red,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.black,
      extensions: const [AppPalette.dark],
      dividerTheme: const DividerThemeData(
        thickness: 0.5,
        color: AppColors.divider,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface,
        contentTextStyle: AppTextStyles.body(),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: AppColors.black,
          elevation: 0,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
    );
  }
}
