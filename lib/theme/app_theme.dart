import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Official Nachiyar Gold Finance brand palette matched to
/// https://nachiyargoldfinancepvtltd.com/
class NachiyarColors {
  NachiyarColors._();

  // Royal Sapphire Blue (Hero, Primary Cards, AppBars)
  static const Color royalBright = Color(0xFF2563EB);
  static const Color royalMid = Color(0xFF1D4ED8);
  static const Color royalDark = Color(0xFF1E40AF);
  static const Color royalDeep = Color(0xFF1E3A8A);
  static const Color royalHi = Color(0xFF3B82F6);

  // Deep Navy Chrome (Footer / Bottom Nav)
  static const Color navyDeep = Color(0xFF0B1739);
  static const Color navyMid = Color(0xFF12245A);
  static const Color navyLight = Color(0xFF172E6E);

  // Radiant Zari Gold (Header, Highlight Panels, CTA Buttons, Accents)
  static const Color goldCream = Color(0xFFFFE9A8);
  static const Color goldCard = Color(0xFFFFE3A3);
  static const Color goldBright = Color(0xFFFFD978);
  static const Color goldHi = Color(0xFFF5CF66);
  static const Color goldVibrant = Color(0xFFF8C64E);
  static const Color gold = Color(0xFFE5A823);
  static const Color goldDeep = Color(0xFFB8851C);
  static const Color goldText = Color(0xFF8A5F0B);
  static const Color goldInk = Color(0xFF5A3C00);

  // Vibrant Rani Magenta / Rose Accent (--x-acc)
  static const Color magentaHi = Color(0xFFEC4899);
  static const Color magenta = Color(0xFFBE185D);
  static const Color magentaDeep = Color(0xFF831843);
  static const Color magentaTint = Color(0xFFFDF2F8);
  static const Color magentaSoft = Color(0xFFFCE7F3);
  static const Color magentaLine = Color(0xFFF9A8D4);

  // Warm Ivory / Paper Surfaces & Ink
  static const Color paper = Color(0xFFFFFCF5);
  static const Color cream = Color(0xFFFFF9EA);
  static const Color paperWarm = Color(0xFFFFF8E1);
  static const Color paperMist = Color(0xFFF6EFE0);
  static const Color zariTint = Color(0xFFFFF3D6);
  static const Color line = Color(0xFFE3D7BE);
  static const Color goldBorder = Color(0xFFE5C77A);

  // Typography Ink
  static const Color ink = Color(0xFF1C1710);
  static const Color inkMuted = Color(0xFF4A4234);
  static const Color onDark = Color(0xFFFBF6EA);
  static const Color onDarkMuted = Color(0xFFDCE6FF);

  // Semantic
  static const Color success = Color(0xFF1E7E44);
  static const Color error = Color(0xFFB3261E);
}

class NachiyarGradients {
  NachiyarGradients._();

  static const LinearGradient pageBackground = LinearGradient(
    colors: [NachiyarColors.paper, NachiyarColors.paperWarm],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient royalHero = LinearGradient(
    colors: [
      NachiyarColors.royalDeep,
      NachiyarColors.royalMid,
      NachiyarColors.royalBright,
    ],
    stops: [0.0, 0.6, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient royalCard = LinearGradient(
    colors: [
      NachiyarColors.royalBright,
      NachiyarColors.royalMid,
      NachiyarColors.royalDark,
    ],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient navyChrome = LinearGradient(
    colors: [
      NachiyarColors.navyDeep,
      NachiyarColors.navyMid,
      NachiyarColors.navyLight,
    ],
    stops: [0.0, 0.6, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldHeader = LinearGradient(
    colors: [
      NachiyarColors.goldBright,
      NachiyarColors.goldVibrant,
      Color(0xFFEDB12F),
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient goldPanel = LinearGradient(
    colors: [
      NachiyarColors.goldCream,
      NachiyarColors.goldVibrant,
      Color(0xFFE9AE2C),
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldButton = LinearGradient(
    colors: [
      NachiyarColors.goldBright,
      NachiyarColors.goldVibrant,
      NachiyarColors.gold,
    ],
    stops: [0.0, 0.5, 1.0],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient magentaAccent = LinearGradient(
    colors: [
      NachiyarColors.magentaHi,
      NachiyarColors.magenta,
      NachiyarColors.magentaDeep,
    ],
    stops: [0.0, 0.55, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class NachiyarTheme {
  NachiyarTheme._();

  static ThemeData get themeData {
    final baseTextTheme = GoogleFonts.hindMaduraiTextTheme();
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: NachiyarColors.paper,
      primaryColor: NachiyarColors.royalMid,
      colorScheme: const ColorScheme.light(
        primary: NachiyarColors.royalMid,
        onPrimary: Colors.white,
        secondary: NachiyarColors.gold,
        onSecondary: NachiyarColors.ink,
        tertiary: NachiyarColors.magenta,
        onTertiary: Colors.white,
        surface: NachiyarColors.paper,
        onSurface: NachiyarColors.ink,
        error: NachiyarColors.error,
        onError: Colors.white,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: NachiyarColors.ink,
        displayColor: NachiyarColors.ink,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: NachiyarColors.royalDeep,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.marcellus(
          color: NachiyarColors.goldCard,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
        iconTheme: const IconThemeData(color: NachiyarColors.goldCard),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: NachiyarColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: NachiyarColors.goldBorder, width: 1.2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Royal Sapphire gradient AppBar with the signature Zari Gold bottom border.
  static PreferredSizeWidget appBar({
    required String title,
    bool centerTitle = false,
    Widget? leading,
    List<Widget>? actions,
    double? titleFontSize,
  }) {
    return AppBar(
      elevation: 0,
      centerTitle: centerTitle,
      leading: leading,
      actions: actions,
      foregroundColor: NachiyarColors.goldCard,
      backgroundColor: Colors.transparent,
      title: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: centerTitle ? Alignment.center : Alignment.centerLeft,
        child: Text(
          title,
          maxLines: 1,
          style: GoogleFonts.marcellus(
            color: NachiyarColors.goldCard,
            fontSize: titleFontSize ?? 20,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: NachiyarGradients.navyChrome,
          border: Border(
            bottom: BorderSide(color: NachiyarColors.gold, width: 2.5),
          ),
        ),
      ),
    );
  }
}

