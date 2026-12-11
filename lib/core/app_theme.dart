import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final ValueNotifier<bool> compendiumDarkMode = ValueNotifier<bool>(true);

class C {
  static bool get dark => compendiumDarkMode.value;
  static Color get black => dark ? const Color(0xFF07090F) : const Color(0xFFF2E8D5);
  static Color get navy => dark ? const Color(0xFF101A2B) : const Color(0xFFE8D9BE);
  static Color get panel => dark ? const Color(0xFF121E31) : const Color(0xFFF8EFDF);
  static Color get blue => dark ? const Color(0xFF8C9EB5) : const Color(0xFF8B765B);
  static Color get gold => dark ? const Color(0xFFC9A86A) : const Color(0xFFA77B3E);
  static Color get paleGold => dark ? const Color(0xFFE2C88D) : const Color(0xFF795629);
  static Color get cream => dark ? const Color(0xFFF0E6D2) : const Color(0xFF3D3025);
  static Color get muted => dark ? const Color(0xFFB8AD9B) : const Color(0xFF786A58);
  static Color get gradientStart => dark ? const Color(0xFF1A2941) : const Color(0xFFF3E6CC);
  static Color get gradientEnd => dark ? const Color(0xFF080F1B) : const Color(0xFFE7D7B8);
  static Color get deepShadow => dark ? const Color(0xFF050A12) : const Color(0xFFD8C5A3);
  static Color get tileStart => dark ? const Color(0xFF1B2940) : const Color(0xFFF7EBD4);
  static Color get tileEnd => dark ? const Color(0xFF080F1D) : const Color(0xFFE9D9B9);
  static Color get nightTop => dark ? const Color(0xFF172943) : const Color(0xFFEADBBF);
  static Color get nightMiddle => dark ? const Color(0xFF080E19) : const Color(0xFFF5EAD6);
  static Color get nightBottom => dark ? const Color(0xFF05080F) : const Color(0xFFE4D1AE);
  static Color get moon => dark ? const Color(0xFFE7D5A5) : const Color(0xFFB78D4D);
  static Color get tree => dark ? const Color(0xFF07111B) : const Color(0xFF6D624B);
  static Color get house => dark ? const Color(0xFF101A27) : const Color(0xFF8D7656);
  static Color get warmGlow => dark ? const Color(0xFFE0A85B) : const Color(0xFFB67B37);
  static Color get cardStart => dark ? const Color(0xFF17243A) : const Color(0xFFF6EBD5);
  static Color get cardEnd => dark ? const Color(0xFF0B111D) : const Color(0xFFE9D9BD);
  static Color get cardDeep => dark ? const Color(0xFF090F1B) : const Color(0xFFF0E3CA);
  static Color get pageTop => dark ? const Color(0xFF0D1727) : const Color(0xFFF7EEDC);
  static String get headingFont => GoogleFonts.cormorantGaramond(fontStyle:FontStyle.italic).fontFamily ?? 'Cormorant Garamond';
  static List<Shadow> get headingGlow => [Shadow(color:gold.withValues(alpha:.62),blurRadius:7,offset:Offset.zero)];
}
