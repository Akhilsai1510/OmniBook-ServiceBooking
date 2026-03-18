import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Palette ──────────────────────────────────────────────────────
  static const Color bg         = Color(0xFF0A0A0A);
  static const Color surface    = Color(0xFF141414);
  static const Color card       = Color(0xFF1E1E1E);
  static const Color cardHover  = Color(0xFF252525);
  static const Color gold       = Color(0xFFD4A853);
  static const Color goldLight  = Color(0xFFF0C97A);
  static const Color goldDark   = Color(0xFF9A7535);
  static const Color goldFaint  = Color(0x1AD4A853);
  static const Color border     = Color(0xFF2C2C2C);
  static const Color borderGold = Color(0x4DD4A853);
  static const Color textPri    = Color(0xFFF5F5F5);
  static const Color textSec    = Color(0xFF9A9A9A);
  static const Color textHint   = Color(0xFF5A5A5A);
  static const Color success    = Color(0xFF4CAF7D);
  static const Color error      = Color(0xFFE05454);

  // ── Gradients ────────────────────────────────────────────────────
  static const LinearGradient goldGradient = LinearGradient(
    colors: [goldDark, gold, goldLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF0A0A0A), Color(0xFF121212)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ── Shadows ──────────────────────────────────────────────────────
  static List<BoxShadow> get goldShadow => [
        BoxShadow(
          color: gold.withOpacity(0.25),
          blurRadius: 20,
          spreadRadius: 0,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.4),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  // ── Decorations ──────────────────────────────────────────────────
  static BoxDecoration cardDecor({double radius = 16}) => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
      );

  static BoxDecoration goldCardDecor({double radius = 16}) => BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderGold, width: 1.5),
        boxShadow: goldShadow,
      );

  static BoxDecoration goldButtonDecor({double radius = 14}) => BoxDecoration(
        gradient: goldGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: goldShadow,
      );

  // ── Text Styles ───────────────────────────────────────────────────
  static const TextStyle display = TextStyle(
    color: textPri,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    height: 1.2,
  );
  static const TextStyle h1 = TextStyle(
    color: textPri,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );
  static const TextStyle h2 = TextStyle(
    color: textPri,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle h3 = TextStyle(
    color: textPri,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle body = TextStyle(
    color: textSec,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static const TextStyle caption = TextStyle(
    color: textHint,
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );
  static const TextStyle goldLabel = TextStyle(
    color: gold,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
  );
  static const TextStyle buttonText = TextStyle(
    color: Colors.black,
    fontSize: 15,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.3,
  );
}