import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

final ValueNotifier<bool> compendiumDarkMode = ValueNotifier<bool>(true);

class C {
  static bool get dark => compendiumDarkMode.value;
  // Dark botanical night-grimoire palette.
  static Color get black => dark ? const Color(0xFF070A10) : const Color(0xFFF2E8D5);
  static Color get navy => dark ? const Color(0xFF101A2B) : const Color(0xFFE7D7B9);
  static Color get panel => dark ? const Color(0xFF121E31) : const Color(0xFFFAF1E1);
  static Color get blue => dark ? const Color(0xFF9AABC0) : const Color(0xFF89765E);
  static Color get gold => dark ? const Color(0xFFC9A86A) : const Color(0xFFA8753F);
  static Color get paleGold => dark ? const Color(0xFFE7D09B) : const Color(0xFF704B2B);
  static Color get cream => dark ? const Color(0xFFF1E8D8) : const Color(0xFF382D22);
  static Color get muted => dark ? const Color(0xFFB8AD9B) : const Color(0xFF796A57);
  static Color get gradientStart => dark ? const Color(0xFF1A2941) : const Color(0xFFF8EBD4);
  static Color get gradientEnd => dark ? const Color(0xFF080F1B) : const Color(0xFFE6D3B1);
  static Color get deepShadow => dark ? const Color(0xFF050A12) : const Color(0xFFD4BE98);
  static Color get tileStart => dark ? const Color(0xFF1B2940) : const Color(0xFFFFF3DF);
  static Color get tileEnd => dark ? const Color(0xFF080F1D) : const Color(0xFFEAD8B8);
  static Color get nightTop => dark ? const Color(0xFF172943) : const Color(0xFFF0E1C5);
  static Color get nightMiddle => dark ? const Color(0xFF080E19) : const Color(0xFFF8EFDF);
  static Color get nightBottom => dark ? const Color(0xFF05080F) : const Color(0xFFE4D1AE);
  static Color get moon => dark ? const Color(0xFFE7D5A5) : const Color(0xFFB77D42);
  static Color get tree => dark ? const Color(0xFF07111B) : const Color(0xFF6D624D);
  static Color get house => dark ? const Color(0xFF101A27) : const Color(0xFF8D7656);
  static Color get warmGlow => dark ? const Color(0xFFE0A85B) : const Color(0xFFB8753D);
  static Color get cardStart => dark ? const Color(0xFF17243A) : const Color(0xFFFFF2DD);
  static Color get cardEnd => dark ? const Color(0xFF0B111D) : const Color(0xFFE8D6B7);
  static Color get cardDeep => dark ? const Color(0xFF090F1B) : const Color(0xFFF0E3CA);
  static Color get pageTop => dark ? const Color(0xFF0D1727) : const Color(0xFFF7EEDC);
  static String get headingFont => GoogleFonts.cormorantGaramond(fontStyle:FontStyle.italic).fontFamily ?? 'Cormorant Garamond';
  static List<Shadow> get headingGlow => [Shadow(color:gold.withValues(alpha:dark ? .62 : .28),blurRadius:dark?7:2,offset:Offset.zero)];
}
