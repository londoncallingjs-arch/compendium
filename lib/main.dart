import 'dart:async';
import 'core/backup_validation.dart';
import 'data/archive_db.dart';
import 'data/repositories.dart';
import 'core/lunar_phase.dart';
import 'ui/confirmations.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
part 'ui/editors/observation_editor.dart';
part 'ui/editors/entry_editor.dart';
part 'ui/editors/recipe_editor.dart';
part 'ui/editors/source_editor.dart';
part 'ui/pages/inventory_pages.dart';
part 'ui/pages/nature_pages.dart';
part 'ui/pages/knowledge_pages.dart';
part 'ui/pages/research_pages.dart';
part 'ui/pages/archive_pages.dart';
part 'ui/app_shell.dart';
part 'ui/shared_widgets.dart';
part 'ui/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ArchiveDb.instance.init();
  compendiumDarkMode.value = await ArchiveSettingsRepository.instance.loadDarkMode();
  runApp(const CompendiumApp());
}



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
const kinds=['Ritual','Material','Öl / Flüssigkeit','DIY / Projekt','Wissen','Import','Journal'];
const inventoryStates=['Unbekannt','Besitze ich','Teilweise vorhanden','Aufgebraucht','Möchte ich haben'];
const entryStatuses=['Gesammelt','Zu prüfen','Ausgearbeitet','Ins Grimoire übertragen','Durchgeführt','Geplant','In Arbeit','Abgeschlossen'];
const materialGroups=['Pflanzen & Kräuter','Gewürze & Samen','Blüten, Wurzeln & Rinden','Harze, Moose & Pilze','Bäume, Hölzer & Rinden','Kerzen, Wachs & Dochte','Kerzenfarben','Steine & Mineralien','Heilsteine & Kristalle','Metalle & Fundstücke','Erde, Sand & Ton','Friedhofserde & besondere Erden','Wasserarten & Ritualwasser','Asche, Kohle & Rauch','Öle & Ölmischungen','Salze & Salzmischungen','Räucherwerk & Räuchermischungen','Spelljars & Zaubergläser','Spinnen & Spinnennetze','Spinnweben & Spinnennetze','Insekten & Häutungen','Tote Insekten & Spinnen','Federn, Eier & Nester','Knochen, Zähne & Geweih','Fell, Haare & Häute','Krallen, Schuppen & Panzer','Körperflüssigkeiten','Blut & Menstruationsblut','Speichel, Tränen & Schweiß','Urin & weitere Ausscheidungen','Haare, Nägel & persönliche Rückstände','Stoffe, Fäden & Papier','Persönliche Gegenstände','Wetter & Naturphänomene','Sonstiges'];

class CompendiumApp extends StatelessWidget {
  const CompendiumApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: compendiumDarkMode,
    builder: (context, isDark, _) => MaterialApp(
      title:'COMPENDIUM',
      debugShowCheckedModeBanner:false,
      theme: _buildTheme(isDark),
      home: const Shell(),
    ),
  );

  ThemeData _buildTheme(bool isDark) {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: C.gold, onPrimary: isDark ? C.black : Colors.white,
      secondary: C.blue, onSecondary: C.black,
      error: isDark ? Color(0xFFFF8A80) : const Color(0xFF9B2C20),
      onError: Colors.white,
      surface: C.panel, onSurface: C.cream,
    );
    return ThemeData(
      brightness: brightness,
      useMaterial3:true,
      colorScheme:scheme,
      scaffoldBackgroundColor:C.black,
      appBarTheme:AppBarTheme(
        backgroundColor:C.black,foregroundColor:C.cream,
        centerTitle:false,elevation:0,
        titleTextStyle:TextStyle(color:C.paleGold,fontSize:21,
          fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontWeight:FontWeight.w500,letterSpacing:1.1)),
      cardTheme:CardThemeData(
        color:C.panel,elevation:0,
        shape:RoundedRectangleBorder(
          borderRadius:BorderRadius.circular(15),
          side:BorderSide(color:C.gold.withValues(alpha:.48),width:.8))),
      dividerTheme:DividerThemeData(color:C.gold.withValues(alpha:.25)),
      textTheme:GoogleFonts.ebGaramondTextTheme(TextTheme(
        headlineMedium:TextStyle(color:C.paleGold,fontSize:28,
          fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontWeight:FontWeight.w400,letterSpacing:1.2),
        titleLarge:TextStyle(color:C.paleGold,fontSize:20,
          fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontWeight:FontWeight.w500),
        titleMedium:TextStyle(color:C.cream,fontSize:16),
        bodyLarge:TextStyle(color:C.cream,fontSize:15),
        bodyMedium:TextStyle(color:C.muted,fontSize:13))),
      inputDecorationTheme:InputDecorationTheme(
        filled:true,fillColor:C.navy,
        labelStyle:TextStyle(color:C.paleGold),
        hintStyle:TextStyle(color:C.blue.withValues(alpha:.8)),
        prefixIconColor:C.gold,
        contentPadding:EdgeInsets.symmetric(horizontal:15,vertical:14),
        enabledBorder:OutlineInputBorder(
          borderRadius:BorderRadius.circular(13),
          borderSide:BorderSide(color:C.gold.withValues(alpha:.35))),
        focusedBorder:OutlineInputBorder(
          borderRadius:BorderRadius.circular(13),
          borderSide:BorderSide(color:C.gold,width:1.2)),
        border:OutlineInputBorder(borderRadius:BorderRadius.circular(13))),
      navigationBarTheme:NavigationBarThemeData(
        backgroundColor:C.navy,
        indicatorColor:C.gold.withValues(alpha:.16),
        labelTextStyle:WidgetStatePropertyAll(
          TextStyle(color:C.cream,fontSize:11,fontWeight:FontWeight.w500)),
        iconTheme:WidgetStateProperty.resolveWith((states)=>
          IconThemeData(color:states.contains(WidgetState.selected)?C.paleGold:C.blue,size:22))),
      chipTheme:ChipThemeData(
        backgroundColor:C.navy,selectedColor:C.gold.withValues(alpha:.2),
        side:BorderSide(color:C.gold.withValues(alpha:.4)),
        labelStyle:TextStyle(color:C.cream)),
      snackBarTheme:SnackBarThemeData(
        backgroundColor:C.panel,contentTextStyle:TextStyle(color:C.cream)),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(
        backgroundColor:C.gold,foregroundColor:isDark?C.black:Colors.white,
        textStyle:GoogleFonts.montserrat(fontWeight:FontWeight.w600),
        padding:EdgeInsets.symmetric(horizontal:20,vertical:14),
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)))),
      outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(
        foregroundColor:C.paleGold,textStyle:GoogleFonts.montserrat(fontWeight:FontWeight.w500),side:BorderSide(color:C.gold),
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)))),
    );
  }
}
