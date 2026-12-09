import 'package:flutter/material.dart';

/// Design tokens, matched to the reference videos:
/// near-black canvas, cyan primary, green success, amber/red accents.
class C {
  static const bg = Color(0xFF05070B);
  static const panel = Color(0xFF0A0F18);
  static const panel2 = Color(0xFF0E1522);
  static const line = Color(0xFF1B2638);
  static const cyan = Color(0xFF12B7FF);
  static const green = Color(0xFF1FD38A);
  static const red = Color(0xFFFF5470);
  static const amber = Color(0xFFFFB02E);
  static const violet = Color(0xFF8B7CFF);
  static const teal = Color(0xFF2EE6C5);
  static const pink = Color(0xFFFF7AB6);
  static const text = Color(0xFFF2F6FB);
  static const dim = Color(0xFF8A97AB);
  static const faint = Color(0xFF4A566A);
}

const monoFamily = <String>[
  'JetBrains Mono',
  'Menlo',
  'Consolas',
  'Courier New',
  'monospace',
  'NotoNaskhArabic',
];

TextStyle mono(
  double size, {
  Color color = C.text,
  FontWeight w = FontWeight.w500,
  double? h,
}) => TextStyle(
  fontFamilyFallback: monoFamily,
  fontSize: size,
  color: color,
  fontWeight: w,
  height: h,
);

/// Arabic-script text (Arabic: Amiri, Persian: Vazirmatn; both bundled).
/// Always pair with TextDirection.rtl.
TextStyle arabic(
  double size, {
  Color color = C.text,
  FontWeight w = FontWeight.w400,
  String lang = 'ar',
}) => TextStyle(
  fontFamily: lang == 'fa' ? 'Vazirmatn' : 'Amiri',
  fontSize: size,
  color: color,
  fontWeight: w,
  height: lang == 'fa' ? 1.6 : 1.7,
);

/// Urdu (Nastaliq). Used for meanings and explanations in the English course.
/// Pair with TextDirection.rtl (or [dirOf]).
TextStyle urdu(
  double size, {
  Color color = C.text,
  FontWeight w = FontWeight.w400,
  double h = 1.9,
}) => TextStyle(
  fontFamily: 'NotoNastaliqUrdu',
  fontFamilyFallback: const ['NotoNaskhArabic'],
  fontSize: size,
  color: color,
  fontWeight: w,
  height: h,
);

/// The phrase being learned: Latin for English, Arabic script otherwise.
TextStyle target(
  double size, {
  Color color = C.text,
  FontWeight w = FontWeight.w700,
  String lang = 'ar',
}) => lang == 'en'
    ? sans(size * .72, color: color, w: w, h: 1.25)
    : arabic(size, color: color, w: w, lang: lang);

final _arabicScript = RegExp(r'[؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿]');

/// True when [s] contains Arabic-script letters (Arabic, Persian, Urdu).
bool isArabicScript(String s) => _arabicScript.hasMatch(s);

/// Right to left for Arabic-script text, left to right otherwise.
TextDirection dirOf(String s) =>
    isArabicScript(s) ? TextDirection.rtl : TextDirection.ltr;

/// Direction of a language's own script.
TextDirection langDir(String lang) =>
    lang == 'en' ? TextDirection.ltr : TextDirection.rtl;

/// A gloss line (pronunciation or meaning): Urdu in Nastaliq, anything else in [latin].
TextStyle gloss(String s, TextStyle latin) => isArabicScript(s)
    ? urdu(
        (latin.fontSize ?? 14) * 1.12,
        color: latin.color ?? C.text,
        w: FontWeight.w400,
        h: 1.8,
      )
    : latin;

TextStyle sans(
  double size, {
  Color color = C.text,
  FontWeight w = FontWeight.w600,
  double? h,
  double? ls,
}) => TextStyle(
  fontFamilyFallback: const ['NotoNaskhArabic'],
  fontSize: size,
  color: color,
  fontWeight: w,
  height: h,
  letterSpacing: ls,
);

ThemeData buildTheme() => ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: C.bg,
  colorScheme: const ColorScheme.dark(
    primary: C.cyan,
    secondary: C.green,
    surface: C.panel,
  ),
  useMaterial3: true,
  splashFactory: NoSplash.splashFactory,
);

BoxDecoration glowCard({
  Color glow = C.cyan,
  bool active = false,
  double r = 16,
}) => BoxDecoration(
  color: C.panel,
  borderRadius: BorderRadius.circular(r),
  border: Border.all(color: active ? glow : C.line, width: active ? 1.6 : 1),
  boxShadow: active
      ? [
          BoxShadow(
            color: glow.withOpacity(.35),
            blurRadius: 22,
            spreadRadius: -2,
          ),
        ]
      : const [],
);
