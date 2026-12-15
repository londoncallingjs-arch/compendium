import 'dart:async';
import 'core/backup_validation.dart';
import 'core/archive_constants.dart';
import 'core/app_theme.dart';
import 'core/app_language.dart';
import 'data/archive_db.dart';
import 'data/repositories.dart';
import 'data/knowledge_repository.dart';
import 'data/festival_repository.dart';
import 'data/collection_repository.dart';
import 'data/media_recipe_service.dart';
import 'data/material_profiles.dart';
import 'data/library_repository.dart';
import 'data/on_device_translation_service.dart';
import 'data/compendium_widget_service.dart';
import 'package:home_widget/home_widget.dart';
import 'data/research_service.dart';
import 'core/lunar_phase.dart';
import 'ui/confirmations.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
part 'ui/widgets/botanical_teaching_plate.dart';
part 'ui/editors/observation_editor.dart';
part 'ui/editors/entry_editor.dart';
part 'ui/editors/recipe_editor.dart';
part 'ui/editors/source_editor.dart';
part 'ui/pages/inventory_pages.dart';
part 'ui/pages/nature_pages.dart';
part 'ui/pages/knowledge_pages.dart';
part 'ui/pages/research_pages.dart';
part 'ui/pages/diy_workshop_page.dart';
part 'ui/pages/knowledge_enrichment_page.dart';
part 'ui/pages/festival_pages.dart';
part 'ui/pages/collection_management_pages.dart';
part 'ui/pages/media_recipe_pages.dart';
part 'ui/pages/library_pages.dart';
part 'ui/pages/archive_pages.dart';
part 'ui/pages/recipe_detail_pages.dart';
part 'ui/app_shell.dart';
part 'ui/shared_widgets.dart';
part 'ui/home_page.dart';

final ValueNotifier<String?> compendiumPendingWidgetRoute = ValueNotifier<String?>(null);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ArchiveDb.instance.init();
  try { compendiumPendingWidgetRoute.value = (await HomeWidget.initiallyLaunchedFromHomeWidget())?.toString(); } catch (_) {}
  compendiumDarkMode.value = await ArchiveSettingsRepository.instance.loadDarkMode();
  compendiumLanguage.value = await ArchiveSettingsRepository.instance.getSetting('app_language').then((v)=>v=='en'?'en':'de');
  await CompendiumWidgetService.instance.refresh();
  runApp(const CompendiumApp());
}






class CompendiumApp extends StatelessWidget {
  const CompendiumApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: compendiumLanguage,
    builder: (context, language, _) => ValueListenableBuilder<bool>(
      valueListenable: compendiumDarkMode,
      builder: (context, isDark, _) => MaterialApp(
        title:'COMPENDIUM',
        debugShowCheckedModeBanner:false,
        builder:(context,child)=>SafeArea(top:false,bottom:true,child:Stack(fit:StackFit.expand,children:[
          child??const SizedBox.shrink(),
          IgnorePointer(child:CustomPaint(painter:GlobalGrimoireFramePainter())),
        ])),
        theme: _buildTheme(isDark),
        home: const Shell(),
      ),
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
          borderRadius:BorderRadius.circular(17),
          side:BorderSide(color:C.gold.withValues(alpha:.58),width:.9))),
      dividerTheme:DividerThemeData(color:C.gold.withValues(alpha:.25)),
      textTheme:TextTheme(
        headlineMedium:TextStyle(color:C.paleGold,fontSize:28,
          fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontWeight:FontWeight.w400,letterSpacing:1.2),
        titleLarge:TextStyle(color:C.paleGold,fontSize:20,
          fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontWeight:FontWeight.w500),
        titleMedium:TextStyle(color:C.cream,fontSize:16,fontFamily:'EB Garamond'),
        bodyLarge:TextStyle(color:C.cream,fontSize:15,fontFamily:'EB Garamond'),
        bodyMedium:TextStyle(color:C.muted,fontSize:13,fontFamily:'EB Garamond')),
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
        backgroundColor:C.navy,selectedColor:C.gold.withValues(alpha:.24),
        side:BorderSide(color:C.gold.withValues(alpha:.58),width:.8),
        labelStyle:TextStyle(color:C.cream,fontFamily:'EB Garamond',fontSize:13,fontWeight:FontWeight.w600)),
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
      dialogTheme:DialogThemeData(
        backgroundColor:C.panel,
        surfaceTintColor:Colors.transparent,
        titleTextStyle:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23),
        contentTextStyle:TextStyle(color:C.cream,fontSize:14),
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(19),
          side:BorderSide(color:C.gold.withValues(alpha:.55)))),
      popupMenuTheme:PopupMenuThemeData(
        color:C.panel,
        surfaceTintColor:Colors.transparent,
        textStyle:TextStyle(color:C.cream,fontSize:14),
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14),
          side:BorderSide(color:C.gold.withValues(alpha:.45)))),
      bottomSheetTheme:BottomSheetThemeData(
        backgroundColor:C.panel,
        surfaceTintColor:Colors.transparent,
        modalBackgroundColor:C.panel,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(20)))),
      progressIndicatorTheme:ProgressIndicatorThemeData(
        color:C.paleGold,
        linearTrackColor:C.blue.withValues(alpha:.2),
        circularTrackColor:C.blue.withValues(alpha:.2)),
      floatingActionButtonTheme:FloatingActionButtonThemeData(
        backgroundColor:C.gold,
        foregroundColor:isDark?C.black:Colors.white,
        elevation:3,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(17))),
    );
  }
}
