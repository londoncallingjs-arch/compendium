import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

// New installations open in warm parchment mode; saved user preference remains respected.
final ValueNotifier<bool> compendiumDarkMode = ValueNotifier<bool>(false);

class C {
  static bool get dark => compendiumDarkMode.value;
  // Warm watercolor herbarium palette.
  static Color get black => dark ? const Color(0xFF1B1512) : const Color(0xFFFBF3E4);
  static Color get navy => dark ? const Color(0xFF2A201A) : const Color(0xFFF4E6D0);
  static Color get panel => dark ? const Color(0xFF261C17) : const Color(0xFFFFF8EC);
  static Color get blue => dark ? const Color(0xFFD4B98D) : const Color(0xFF8A765F);
  static Color get gold => dark ? const Color(0xFFE8C37D) : const Color(0xFFB88A49);
  static Color get paleGold => dark ? const Color(0xFFF1D9A6) : const Color(0xFF9A6835);
  static Color get cream => dark ? const Color(0xFFFAF2E4) : const Color(0xFF3B291E);
  static Color get muted => dark ? const Color(0xFFC9BBA7) : const Color(0xFF786451);
  static Color get gradientStart => dark ? const Color(0xFF35271F) : const Color(0xFFFFF8EA);
  static Color get gradientEnd => dark ? const Color(0xFF1B1512) : const Color(0xFFF1DFC3);
  static Color get deepShadow => dark ? const Color(0xFF100B08) : const Color(0xFFD8C5A7);
  static Color get tileStart => dark ? const Color(0xFF3A2A20) : const Color(0xFFFFF7E9);
  static Color get tileEnd => dark ? const Color(0xFF241A15) : const Color(0xFFF0DFC5);
  static Color get nightTop => dark ? const Color(0xFF3A281D) : const Color(0xFFFFF8E9);
  static Color get nightMiddle => dark ? const Color(0xFF261B15) : const Color(0xFFFBF0DD);
  static Color get nightBottom => dark ? const Color(0xFF1B1512) : const Color(0xFFEED9B8);
  static Color get moon => dark ? const Color(0xFFE8C37D) : const Color(0xFFC18A49);
  static Color get tree => dark ? const Color(0xFF17120F) : const Color(0xFF77815C);
  static Color get house => dark ? const Color(0xFF33241B) : const Color(0xFF9B7650);
  static Color get warmGlow => dark ? const Color(0xFFE8C37D) : const Color(0xFFD39A56);
  static Color get cardStart => dark ? const Color(0xFF38281F) : const Color(0xFFFFF8EA);
  static Color get cardEnd => dark ? const Color(0xFF241A15) : const Color(0xFFF3E2C8);
  static Color get cardDeep => dark ? const Color(0xFF211813) : const Color(0xFFF7EBD8);
  static Color get pageTop => dark ? const Color(0xFF2A1F19) : const Color(0xFFFBF3E4);
  static String get headingFont => GoogleFonts.greatVibes().fontFamily ?? 'Great Vibes';
  static String get tileHeadingFont => GoogleFonts.courgette().fontFamily ?? 'Courgette';
  static String get bodyFont => GoogleFonts.lora().fontFamily ?? 'Lora';
  static List<Shadow> get headingGlow => [Shadow(color:gold.withValues(alpha:dark ? .36 : .22),blurRadius:dark?5:2,offset:Offset.zero)];
}
