import 'package:flutter/material.dart';

/// Tokens du style "Boudoir sombre".
/// Inspirations : éclairage de boudoir XIXᵉ, dorures patinées, soie froissée,
/// flamme de bougie, photographie clair-obscur. Jamais clair. Jamais criard.
class AppColors {
  AppColors._();

  // ── Fonds ──────────────────────────────────────────────────────────────
  static const Color bgBase = Color(0xFF0A0606); // noir profond
  static const Color surface = Color(0xFF1A0F12);
  static const Color surfaceElev = Color(0xFF2D151C); // bordeaux nuit
  static const Color bordeauxNight = Color(0xFF2D151C);

  // ── Or vieilli ─────────────────────────────────────────────────────────
  static const Color goldPrimary = Color(0xFFC9A961);
  static const Color goldHighlight = Color(0xFFE8C77E);
  static const Color goldPale = Color(0xFFA8946C);

  // ── Rouge sang ─────────────────────────────────────────────────────────
  static const Color bloodRed = Color(0xFF8B1A1A);

  // ── Texte ──────────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFF5E6D3); // crème chaude
  static const Color textSecondary = Color(0xFFA8946C);
  // rgba(245,230,211,0.7) — alpha ≈ 0xB3
  static const Color textMuted = Color(0xB3F5E6D3);

  // ── Glassmorphism ──────────────────────────────────────────────────────
  // rgba(245,230,211,0.15) — alpha ≈ 0x26
  static const Color glassFill = Color(0x26F5E6D3);
  // rgba(201,169,97,0.30) — alpha ≈ 0x4D
  static const Color glassBorder = Color(0x4DC9A961);

  // ── Compat — alias historiques (mappés aux nouveaux tokens) ────────────
  // Permet à toute l'app de basculer sans casser les références existantes.
  static const Color background = bgBase;
  static const Color backgroundDeep = bgBase;
  static const Color surfaceTinted = surfaceElev;
  static const Color elevated = surfaceElev;

  static const Color primary = goldPrimary;
  static const Color primaryDark = goldPale;
  static const Color primaryLight = goldHighlight;
  static const Color secondary = bloodRed;
  static const Color secondaryDark = Color(0xFF5A0F0F);
  static const Color secondaryLight = Color(0xFFB13838);
  static const Color accent = goldHighlight;
  static const Color accentSoft = Color(0xFFE0C895);

  // Truth = noir profond bordé d'or. Dare = rouge sang.
  static const Color truth = surfaceElev;
  static const Color truthLight = Color(0xFF3F1F28);
  static const Color truthDark = Color(0xFF180A0E);
  static const Color dare = bloodRed;
  static const Color dareLight = Color(0xFFB13838);
  static const Color dareDark = Color(0xFF5A0F0F);

  // Difficultés en nuances dorées/sang.
  static const Color easy = goldPale;
  static const Color easyDark = Color(0xFF6E5E3C);
  static const Color medium = goldPrimary;
  static const Color mediumDark = Color(0xFF8C7440);
  static const Color hard = bloodRed;
  static const Color hardDark = Color(0xFF5A0F0F);

  static const Color textDisabled = Color(0xFF5C4F45);

  // Catégories — toutes en or et nuances pour rester cohérent.
  static const Color softCategory = goldPale;
  static const Color partyCategory = goldPrimary;
  static const Color coupleCategory = bloodRed;
  static const Color familyCategory = Color(0xFF8C7440);

  // ── Gradients ──────────────────────────────────────────────────────────
  static const RadialGradient meshBackground = RadialGradient(
    colors: [Color(0xFF2D151C), Color(0xFF0A0606)],
    center: Alignment(0, -0.25),
    radius: 1.2,
  );

  static const LinearGradient brandGradient = LinearGradient(
    colors: [goldPale, goldPrimary, goldHighlight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [bloodRed, bordeauxNight, goldPrimary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient nightGradient = LinearGradient(
    colors: [Color(0xFF0A0606), Color(0xFF1A0F12), Color(0xFF2D151C)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient truthGradient = LinearGradient(
    colors: [Color(0xFF180A0E), Color(0xFF2D151C), Color(0xFF3F1F28)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient dareGradient = LinearGradient(
    colors: [Color(0xFF5A0F0F), Color(0xFF8B1A1A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Palette de la roue : alternance bordeaux profond / or vieilli /
  // bordeaux sang. Lisible mais cohérente avec le registre intime.
  static const List<Color> wheelPalette = [
    Color(0xFF2D151C),
    Color(0xFFC9A961),
    Color(0xFF1A0F12),
    Color(0xFF8B1A1A),
    Color(0xFF3F1F28),
    Color(0xFFA8946C),
    Color(0xFF180A0E),
    Color(0xFF5A0F0F),
  ];
}

/// Durées et courbes du style boudoir : lentes, respirantes, jamais brusques.
class AppMotion {
  AppMotion._();
  static const Duration fast = Duration(milliseconds: 300);
  static const Duration normal = Duration(milliseconds: 500);
  static const Duration slow = Duration(milliseconds: 800);
  static const Duration reveal = Duration(milliseconds: 1500);
  static const Duration breath = Duration(seconds: 6);

  /// easeOutCubic — cubic-bezier(0.33, 1, 0.68, 1)
  static const Cubic curve = Cubic(0.33, 1, 0.68, 1);
}

class AppRadii {
  AppRadii._();
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}
