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
class Shell extends StatefulWidget { const Shell({super.key}); @override State<Shell> createState()=>_ShellState(); }
class _ShellState extends State<Shell> {
  int tab=0;
  @override Widget build(BuildContext context)=>Scaffold(
    body:SafeArea(child:IndexedStack(index:tab,children:[
      HomePage(),const CollectionPage(),const ImportPage(),const JournalPage(),const SettingsPage()])),
    bottomNavigationBar:NavigationBar(
      height:72,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),
      backgroundColor:C.navy,indicatorColor:C.gold.withValues(alpha:.17),
      destinations:const[
        NavigationDestination(icon:Icon(Icons.nightlight_round),label:'Start'),
        NavigationDestination(icon:Icon(Icons.menu_book),label:'Sammlung'),
        NavigationDestination(icon:Icon(Icons.download),label:'Import'),
        NavigationDestination(icon:Icon(Icons.edit_note),label:'Journal'),
        NavigationDestination(icon:Icon(Icons.settings),label:'Mehr')]));
}

class OrnamentalDivider extends StatelessWidget {
  OrnamentalDivider({super.key});
  @override Widget build(BuildContext context)=>Row(children:[
    Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.45))),
    Padding(padding:EdgeInsets.symmetric(horizontal:10),
      child:Text('✦  ☾  ✦',style:TextStyle(color:C.gold,fontSize:13,letterSpacing:2))),
    Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.45))),
  ]);
}

class MoonPhaseCard extends StatefulWidget {
  const MoonPhaseCard({super.key});
  @override State<MoonPhaseCard> createState()=>_MoonPhaseCardState();
}
class _MoonPhaseCardState extends State<MoonPhaseCard> {
  late LunarPhaseData phase=LunarPhaseData.now(); Timer? timer;
  @override void initState(){super.initState();timer=Timer.periodic(Duration(minutes:15),(_){if(mounted)setState(()=>phase=LunarPhaseData.now());});}
  @override void dispose(){timer?.cancel();super.dispose();}
  @override Widget build(BuildContext context){
    final percent=(phase.illumination*100).round();
    return Container(margin:EdgeInsets.only(bottom:19),padding:const EdgeInsets.fromLTRB(16,14,16,14),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(19),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.gradientStart,C.gradientEnd]),border:Border.all(color:C.gold.withValues(alpha:.68),width:1.1)),
      child:Row(children:[
        SizedBox(width:76,height:76,child:CustomPaint(painter:MoonDiskPainter(elongation:phase.elongation))),
        SizedBox(width:15),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('DER MOND HEUTE',style:TextStyle(color:C.blue,fontSize:10,letterSpacing:1.8,fontWeight:FontWeight.w600)),
          SizedBox(height:3),
          Text(phase.name,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),
          SizedBox(height:2),
          Text('$percent % beleuchtet · ${phase.waxing?'zunehmend':'abnehmend'}',style:TextStyle(color:C.cream,fontSize:12)),
          SizedBox(height:7),
          ClipRRect(borderRadius:BorderRadius.circular(5),child:LinearProgressIndicator(value:phase.illumination,minHeight:5,backgroundColor:C.blue.withValues(alpha:.22),valueColor:AlwaysStoppedAnimation<Color>(C.paleGold))),
          SizedBox(height:4),
          Text('Mondalter: ${phase.ageDays.toStringAsFixed(1)} Tage',style:TextStyle(color:C.blue,fontSize:10)),
        ])),SizedBox(width:4),Text('✧',style:TextStyle(color:C.gold,fontSize:18)),
      ]));
  }
}
class MoonDiskPainter extends CustomPainter {
  final double elongation; MoonDiskPainter({required this.elongation});
  @override void paint(Canvas canvas,Size size){
    final r=math.min(size.width,size.height)/2-3,center=Offset(size.width/2,size.height/2);
    canvas.drawCircle(center,r,Paint()..color=C.deepShadow);
    final e=elongation*math.pi/180,tx=center.dx+r*(elongation<=180?math.cos(e):-math.cos(e));
    final lit=Path()..moveTo(center.dx,center.dy-r)..cubicTo(tx,center.dy-r*.55,tx,center.dy+r*.55,center.dx,center.dy+r);
    if(elongation<=180){lit.cubicTo(center.dx+r,center.dy+r*.72,center.dx+r,center.dy-r*.72,center.dx,center.dy-r);}
    else{lit.cubicTo(center.dx-r,center.dy+r*.72,center.dx-r,center.dy-r*.72,center.dx,center.dy-r);}
    canvas.save();canvas.clipPath(Path()..addOval(Rect.fromCircle(center:center,radius:r)));
    canvas.drawPath(lit,Paint()..color=C.moon);canvas.restore();
    canvas.drawCircle(center,r,Paint()..color=C.gold.withValues(alpha:.8)..style=PaintingStyle.stroke..strokeWidth=1.1);
  }
  @override bool shouldRepaint(covariant MoonDiskPainter old)=>old.elongation!=elongation;
}

class GrimoireTile extends StatelessWidget {
  final String title; final IconData icon; final VoidCallback onTap;
  const GrimoireTile({super.key,required this.title,required this.icon,required this.onTap});
  @override Widget build(BuildContext context)=>Material(
    color:Colors.transparent,
    child:InkWell(
      borderRadius:BorderRadius.circular(17),onTap:onTap,
      child:Container(
        decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(17),
          gradient:LinearGradient(
            begin:Alignment.topLeft,end:Alignment.bottomRight,
            colors:[C.tileStart,C.tileEnd]),
          border:Border.all(color:C.gold.withValues(alpha:.8),width:1.15),
          boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.35),blurRadius:12,offset:Offset(0,5))]),
        child:Stack(children:[
          Positioned.fill(child:CustomPaint(painter:TileFiligreePainter())),
          Positioned(top:7,left:0,right:0,child:Center(
            child:Text('✧  ❧  ✧',style:TextStyle(color:C.gold.withValues(alpha:.72),fontSize:11)))),
          Center(child:Padding(
            padding:EdgeInsets.symmetric(horizontal:6,vertical:18),
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              Icon(icon,color:C.paleGold,size:32),
              SizedBox(height:12),
              Text(title,textAlign:TextAlign.center,
                style:TextStyle(color:C.cream,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:14,
                  height:1.18,fontWeight:FontWeight.w500)),
            ]))),
          Positioned(bottom:5,left:0,right:0,child:Center(
            child:Text('✦',style:TextStyle(color:C.gold.withValues(alpha:.8),fontSize:10)))),
        ]),
      ),
    ),
  );
}

class TileFiligreePainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size) {
    final p=Paint()..color=C.gold.withValues(alpha:.62)..style=PaintingStyle.stroke..strokeWidth=1;
    final path=Path()
      ..moveTo(8,28)..cubicTo(8,10,20,8,28,8)
      ..moveTo(size.width-8,28)..cubicTo(size.width-8,10,size.width-20,8,size.width-28,8)
      ..moveTo(8,size.height-28)..cubicTo(8,size.height-10,20,size.height-8,28,size.height-8)
      ..moveTo(size.width-8,size.height-28)..cubicTo(size.width-8,size.height-10,size.width-20,size.height-8,size.width-28,size.height-8);
    canvas.drawPath(path,p);
    final dot=Paint()..color=C.gold.withValues(alpha:.8);
    canvas.drawCircle(Offset(10,10),1.6,dot);
    canvas.drawCircle(Offset(size.width-10,10),1.6,dot);
    canvas.drawCircle(Offset(10,size.height-10),1.6,dot);
    canvas.drawCircle(Offset(size.width-10,size.height-10),1.6,dot);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class NightGardenPainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size) {
    final rect=Offset.zero&size;
    canvas.drawRect(rect,Paint()..shader=LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[C.nightTop,C.nightMiddle,C.nightBottom]).createShader(rect));
    final moon=Paint()..color=C.moon.withValues(alpha:.9);
    canvas.drawCircle(Offset(size.width*.78,size.height*.23),27,moon);
    canvas.drawCircle(Offset(size.width*.80,size.height*.20),25,Paint()..color=C.cardStart);
    final stars=Paint()..color=C.paleGold.withValues(alpha:.9);
    for(final pt in [Offset(.12,.18),Offset(.25,.12),Offset(.44,.2),Offset(.61,.1),Offset(.91,.17),Offset(.86,.34),Offset(.2,.34)]) {
      final c=Offset(size.width*pt.dx,size.height*pt.dy);
      canvas.drawCircle(c,1.7,stars);
      canvas.drawLine(c-Offset(4,0),c+const Offset(4,0),stars..strokeWidth=.7);
      canvas.drawLine(c-Offset(0,4),c+const Offset(0,4),stars);
    }
    final trees=Paint()..color=C.tree;
    void tree(double x,double y,double h) {
      final w=h*.42;
      final path=Path()..moveTo(x,y-h)..lineTo(x-w*.55,y-h*.55)..lineTo(x-w*.24,y-h*.55)
        ..lineTo(x-w*.8,y-h*.12)..lineTo(x-w*.3,y-h*.12)..lineTo(x-w,y)
        ..lineTo(x+w,y)..lineTo(x+w*.3,y-h*.12)..lineTo(x+w*.8,y-h*.12)
        ..lineTo(x+w*.24,y-h*.55)..lineTo(x+w*.55,y-h*.55)..close();
      canvas.drawPath(path,trees);
    }
    for(var i=0;i<8;i++){tree(size.width*(i/7),size.height*.58,55+(i%3)*17);}
    final house=Paint()..color=C.house;
    final hx=size.width*.38, hy=size.height*.43;
    canvas.drawRect(Rect.fromLTWH(hx,hy,88,68),house);
    final roof=Path()..moveTo(hx-12,hy+5)..lineTo(hx+44,hy-38)..lineTo(hx+101,hy+5)..close();
    canvas.drawPath(roof,Paint()..color=C.deepShadow);
    final glow=Paint()..color=C.warmGlow.withValues(alpha:.85);
    canvas.drawRect(Rect.fromLTWH(hx+15,hy+23,13,19),glow);
    canvas.drawRect(Rect.fromLTWH(hx+58,hy+23,13,19),glow);
    // Warm lantern and a small seated cat silhouette in the moonlit garden.
    final lanternX=size.width*.13, lanternY=size.height*.43;
    canvas.drawCircle(Offset(lanternX,lanternY+14),24,
      Paint()..color=Color(0xFFE3A64D).withValues(alpha:.12)..maskFilter=const MaskFilter.blur(BlurStyle.normal,13));
    final lantern=Paint()..color=Color(0xFF172235);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(lanternX-12,lanternY,24,31),Radius.circular(5)),lantern);
    canvas.drawRect(Rect.fromLTWH(lanternX-9,lanternY+6,18,18),glow);
    final lanternLine=Paint()..color=C.gold..style=PaintingStyle.stroke..strokeWidth=1.5;
    canvas.drawArc(Rect.fromLTWH(lanternX-8,lanternY-10,16,16),math.pi,math.pi, false,lanternLine);
    canvas.drawLine(Offset(lanternX-15,lanternY+32),Offset(lanternX+15,lanternY+32),lanternLine);
    final cat=Paint()..color=const Color(0xFF050911);
    final cx=size.width*.67, cy=size.height*.56;
    canvas.drawOval(Rect.fromCenter(center:Offset(cx,cy+14),width:38,height:31),cat);
    canvas.drawCircle(Offset(cx,cy-5),15,cat);
    final ears=Path()..moveTo(cx-13,cy-13)..lineTo(cx-11,cy-31)..lineTo(cx-1,cy-18)
      ..moveTo(cx+2,cy-18)..lineTo(cx+13,cy-31)..lineTo(cx+14,cy-11);
    canvas.drawPath(ears,cat);
    final tail=Path()..moveTo(cx+14,cy+20)..cubicTo(cx+39,cy+20,cx+33,cy-4,cx+23,cy+2);
    canvas.drawPath(tail,Paint()..color=const Color(0xFF050911)..style=PaintingStyle.stroke..strokeWidth=5..strokeCap=StrokeCap.round);
    final flower=Paint()..color=Color(0xFF8F72A9).withValues(alpha:.85);
    for(var i=0;i<5;i++){
      final x=size.width*(.08+i*.035), y=size.height*(.62+(i%2)*.025);
      canvas.drawCircle(Offset(x,y),2.5,flower);
      canvas.drawCircle(Offset(x+3,y-3),2,flower);
    }
    final gold=Paint()..color=C.gold.withValues(alpha:.8)..style=PaintingStyle.stroke..strokeWidth=1;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(1,1,size.width-2,size.height-2),Radius.circular(20)),gold);
    final vines=Paint()..color=C.gold.withValues(alpha:.75)..style=PaintingStyle.stroke..strokeWidth:1.5;
    for(final side in [0.0,1.0]){
      final x=side==0?12.0:size.width-12;
      final path=Path()..moveTo(x,size.height*.15)..quadraticBezierTo(x+(side==0?18:-18),size.height*.24,x,size.height*.34)
        ..quadraticBezierTo(x+(side==0?18:-18),size.height*.43,x,size.height*.52);
      canvas.drawPath(path,vines);
      for(var i=0;i<3;i++){
        final y=size.height*(.2+i*.13);
        canvas.drawOval(Rect.fromCenter(center:Offset(x+(side==0?8:-8),y),width:8,height:15),
          Paint()..color=C.gold.withValues(alpha:.58));
      }
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage> {
  final search=TextEditingController();
  @override void dispose(){search.dispose();super.dispose();}
  void openSearch(){
    Navigator.push(context,MaterialPageRoute(
      builder:(_)=>CollectionPage(initialQuery:search.text.trim())));
  }
  @override Widget build(BuildContext context)=>ListView(
    padding:EdgeInsets.fromLTRB(15,14,15,24),
    children:[
      Container(
        height:245,
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),
          boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.08),blurRadius:22)]),
        clipBehavior:Clip.antiAlias,
        child:CustomPaint(painter:NightGardenPainter(),child:Padding(
          padding:EdgeInsets.fromLTRB(16,16,16,15),
          child:Column(children:[
            Text('☾  ✦  ☽',style:TextStyle(color:C.paleGold,fontSize:18,letterSpacing:6)),
            Spacer(),
            Text('Mein Grimoire',textAlign:TextAlign.center,
              style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,
                fontSize:34)),
            SizedBox(height:5),
            Text('ARCANA · NATURA · FOLKLORE',
              style:TextStyle(color:C.cream,fontSize:10,letterSpacing:2.1)),
            const Spacer(),
            TextField(
              controller:search,textInputAction:TextInputAction.search,
              onSubmitted:(_)=>openSearch(),
              decoration:InputDecoration(
                filled:true,fillColor:C.panel.withValues(alpha:.94),
                hintText:'Suche in deinem Grimoire ...',
                prefixIcon:const Icon(Icons.search),
                suffixIcon:IconButton(tooltip:'Archiv durchsuchen',onPressed:openSearch,
                  icon:const Icon(Icons.tune)))),
          ]),
        )),
      ),
      SizedBox(height:16),
      MoonPhaseCard(),
      SizedBox(height:20),
      Row(children:[
        Expanded(child:Text('DEIN PERSÖNLICHES ARCHIV',
          style:TextStyle(color:C.paleGold,fontSize:12,letterSpacing:1.7,fontWeight:FontWeight.w600))),
        Text('✧  ☾  ✧',style:TextStyle(color:C.gold.withValues(alpha:.9),fontSize:17)),
      ]),
      const SizedBox(height:12),
      GridView.count(
        crossAxisCount:3,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
        crossAxisSpacing:10,mainAxisSpacing:12,childAspectRatio:.83,
        children:[
          GrimoireTile(title:'Ritual-\nbibliothek',icon:Icons.auto_awesome,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'Ritual')))),
          GrimoireTile(title:'Material-\nlexikon',icon:Icons.eco,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const MaterialLexiconPage()))),
          GrimoireTile(title:'Rezept-\nverwaltung',icon:Icons.receipt_long,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const RecipePage()))),
          GrimoireTile(title:'Werkstatt &\nDIY-Projekte',icon:Icons.handyman,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'DIY / Projekt')))),
          GrimoireTile(title:'Wissen',icon:Icons.menu_book,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'Wissen')))),
          GrimoireTile(title:'Magisches\nJournal',icon:Icons.edit_note,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const JournalPage()))),
          GrimoireTile(title:'Quellen- &\nÜberlieferungsarchiv',icon:Icons.library_books,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SourceArchivePage()))),
          GrimoireTile(title:'Online-\nRecherche',icon:Icons.travel_explore,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const OnlineResearchPage()))),
        ],
      ),
      const SizedBox(height:14),
      Row(children:[
        Expanded(child:OutlinedButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ObservationDiaryPage())),
          icon:const Icon(Icons.nature_people_outlined,size:17),label:const Text('Sammel- & Beobachtungstagebuch'))),
      ]),
      const SizedBox(height:10),
      Row(children:[
        Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const StockOverviewPage())),icon:const Icon(Icons.inventory_2_outlined,size:17),label:const Text('Vorratsübersicht'))),
        const SizedBox(width:9),
        Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ReplenishmentPage())),icon:const Icon(Icons.shopping_basket_outlined,size:17),label:const Text('Nachfüllliste'))),
      ]),
      const SizedBox(height:17),
      const OrnamentalDivider(),
      const SizedBox(height:15),
      Row(children:[
        Expanded(child:OutlinedButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage())),
          icon:const Icon(Icons.collections_bookmark_outlined,size:17),label:const Text('Meine Sammlung'))),
        const SizedBox(width:10),
        Expanded(child:FilledButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage())),
          icon:Icon(Icons.add,size:18),label:const Text('Neuer Eintrag'))),
      ]),
      SizedBox(height:13),
      Center(child:Text('✦  Bewahre Wissen. Entdecke Zusammenhänge.  ✦',
        textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:10,letterSpacing:.5))),
    ],
  );
}

class MaterialUsagePage extends StatefulWidget {
  final int entryId; final String title;
  const MaterialUsagePage({super.key,required this.entryId,required this.title});
  @override State<MaterialUsagePage> createState()=>_MaterialUsagePageState();
}
class _MaterialUsagePageState extends State<MaterialUsagePage> {
  final amount=TextEditingController(),note=TextEditingController();
  DateTime usedAt=DateTime.now();
  late Future<List<Map<String,Object?>>> future;
  @override void initState(){super.initState();future=MaterialUsageRepository.instance.usageForEntry(widget.entryId);}
  @override void dispose(){amount.dispose();note.dispose();super.dispose();}
  Future<void> refresh()async{setState(()=>future=MaterialUsageRepository.instance.usageForEntry(widget.entryId));}
  Future<void> add()async{
    if(amount.text.trim().isEmpty&&note.text.trim().isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte Menge oder Notiz eintragen.')));return;
    }
    await MaterialUsageRepository.instance.addUsage(widget.entryId,amount:amount.text.trim(),note:note.text.trim(),usedAt:usedAt.toIso8601String());
    amount.clear();note.clear();await refresh();
  }
  String dateLabel(String raw){final d=DateTime.tryParse(raw)?.toLocal();if(d==null)return raw;return '${d.day.toString().padLeft(2,'0')}.${d.month.toString().padLeft(2,'0')}.${d.year}';}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Verbrauchshistorie')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.all(15),children:[
        Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(widget.title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
            const SizedBox(height:5),Text('Halte fest, wann und wie viel du verbrauchst.',style:TextStyle(color:C.blue,fontSize:12)),
          ])),
        const SizedBox(height:14),
        Text('Verbrauch eintragen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
        TextField(controller:amount,decoration:const InputDecoration(labelText:'Verbrauchte Menge (z. B. 10 g, 2 Stück, ein Glas)')),
        const SizedBox(height:9),
        OutlinedButton.icon(onPressed:()async{final picked=await showDatePicker(context:context,initialDate:usedAt,firstDate:DateTime(2000),lastDate:DateTime.now().add(const Duration(days:365)));if(picked!=null&&mounted)setState(()=>usedAt=picked);},icon:const Icon(Icons.calendar_today),label:Text('Datum: ${dateLabel(usedAt.toIso8601String())}')),
        const SizedBox(height:9),
        TextField(controller:note,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Notiz (optional)',hintText:'Wofür verwendet? Besonderheiten?')),
        const SizedBox(height:10),
        FilledButton.icon(onPressed:add,icon:const Icon(Icons.add),label:const Text('Verbrauch speichern')),
        const SizedBox(height:20),const OrnamentalDivider(),const SizedBox(height:12),
        Text('Bisheriger Verbrauch',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
        FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
          if(snapshot.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.all(16),child:Center(child:CircularProgressIndicator()));
          if(snapshot.hasError)return Text('Verlauf konnte nicht geladen werden: ${snapshot.error}');
          final rows=snapshot.data??[];
          if(rows.isEmpty)return Padding(padding:const EdgeInsets.symmetric(vertical:18),child:Text('Noch kein Verbrauch dokumentiert.',style:TextStyle(color:C.blue)));
          return Column(children:rows.map((row)=>Card(child:ListTile(
            leading:Icon(Icons.remove_circle_outline,color:C.paleGold),
            title:Text((row['amount'] as String? ?? '').trim().isEmpty?'Verbrauch':row['amount'] as String,style:TextStyle(color:C.paleGold)),
            subtitle:Text('${dateLabel(row['used_at'] as String)}${(row['note'] as String? ?? '').trim().isEmpty?'':' · ${row['note']}'}',style:TextStyle(color:C.blue,fontSize:12)),
            trailing:IconButton(tooltip:'Verbrauchseintrag löschen',icon:const Icon(Icons.delete_outline),onPressed:()async{
              final confirmed=await confirmPermanentDelete(context,title:'Verbrauch löschen?',message:'Dieser Eintrag wird dauerhaft aus deinem Verbrauchsverlauf entfernt.');
              if(!confirmed||!mounted)return;
              await MaterialUsageRepository.instance.deleteUsage(row['id'] as int);
              if(mounted)await refresh();
            }),
          ))).toList());
        })
      ])
    )
  );
}

class StockOverviewPage extends StatefulWidget {
  const StockOverviewPage({super.key});
  @override State<StockOverviewPage> createState()=>_StockOverviewPageState();
}
class _StockOverviewPageState extends State<StockOverviewPage> {
  late Future<List<Map<String,Object?>>> future;
  @override void initState(){super.initState();future=_load();}
  Future<List<Map<String,Object?>>> _load() async {
    final rows=await EntryRepository.instance.all(kind:'Material');
    return rows;
  }
  Future<void> refresh()async{setState(()=>future=_load());}
  Widget group(String title,String subtitle,IconData icon,List<Map<String,Object?>> rows) {
    return Container(margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(13),
      decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.35))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Icon(icon,color:C.paleGold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
          Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
        ])),Text('${rows.length}',style:TextStyle(color:C.gold,fontSize:20,fontWeight:FontWeight.w600))]),
        if(rows.isEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text('Keine Einträge in diesem Bereich.',style:TextStyle(color:C.muted,fontSize:12)))
        else ...[
          const Divider(),
          ...rows.map((row)=>ListTile(
            contentPadding:EdgeInsets.zero,
            title:Text(row['title'] as String? ?? 'Ohne Titel',style:TextStyle(color:C.cream)),
            subtitle:Text([
              if((row['category'] as String? ?? '').trim().isNotEmpty)row['category'] as String,
              if((row['quantity'] as String? ?? '').trim().isNotEmpty)'Menge: ${row['quantity']}',
              if((row['reorder_note'] as String? ?? '').trim().isNotEmpty)'Nachfüllen: ${row['reorder_note']}',
            ].join(' · '),style:TextStyle(color:C.blue,fontSize:11)),
            trailing:const Icon(Icons.chevron_right,color:C.muted),
            onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));if(mounted)await refresh();},
          ))
        ]
      ])
    );
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Vorratsübersicht'),actions:[IconButton(tooltip:'Aktualisieren',onPressed:refresh,icon:const Icon(Icons.refresh))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(snapshot.hasError)return Center(child:Text('Vorrat konnte nicht geladen werden: ${snapshot.error}'));
        final all=snapshot.data??[];
        final depleted=all.where((e)=>e['inventory']=='Aufgebraucht').toList();
        final low=all.where((e)=>e['inventory']=='Teilweise vorhanden').toList();
        final refill=all.where((e)=>(e['reorder_needed'] as int? ?? 0)==1).toList();
        final owned=all.where((e)=>e['inventory']=='Besitze ich').toList();
        return ListView(padding:const EdgeInsets.all(14),children:[
          Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.5))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('Dein Materialvorrat',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:24)),
              const SizedBox(height:4),Text('${all.length} Materialien im Lexikon',style:TextStyle(color:C.blue,fontSize:12)),
              const SizedBox(height:13),
              Wrap(spacing:8,runSpacing:8,children:[
                _stockCount('Aufgebraucht',depleted.length,Icons.remove_shopping_cart_outlined),
                _stockCount('Teilweise',low.length,Icons.inventory_2_outlined),
                _stockCount('Vorhanden',owned.length,Icons.check_circle_outline),
                _stockCount('Nachfüllen',refill.length,Icons.shopping_basket_outlined),
              ])
            ])
          ),
          const SizedBox(height:14),
          group('Aufgebraucht','Materialien, die aktuell nicht mehr vorhanden sind',Icons.remove_shopping_cart_outlined,depleted),
          group('Knapp / teilweise vorhanden','Materialien, bei denen du den Bestand als teilweise vorhanden markiert hast',Icons.inventory_2_outlined,low),
          group('Zum Nachfüllen oder Sammeln','Alle manuell markierten Positionen',Icons.shopping_basket_outlined,refill),
          group('Vorhanden','Materialien, die du als vorhanden markiert hast',Icons.check_circle_outline,owned),
          Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Text('Hinweis: „Knapp“ wird über deinen Status „Teilweise vorhanden“ abgebildet. COMPENDIUM schätzt Mengen nicht automatisch, da die Vorratsangaben unterschiedliche Einheiten haben können.',textAlign:TextAlign.center,style:TextStyle(color:C.muted,fontSize:11))),
        ]);
      })
    )
  );
  Widget _stockCount(String label,int count,IconData icon)=>Container(
    padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),
    decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(12),border:Border.all(color:C.gold.withValues(alpha:.25))),
    child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,color:C.paleGold,size:16),const SizedBox(width:6),Text('$count $label',style:TextStyle(color:C.cream,fontSize:11))])
  );
}

class ReplenishmentPage extends StatefulWidget {
  const ReplenishmentPage({super.key});
  @override State<ReplenishmentPage> createState()=>_ReplenishmentPageState();
}
class _ReplenishmentPageState extends State<ReplenishmentPage> {
  late Future<List<Map<String,Object?>>> future;
  @override void initState(){super.initState();future=_load();}
  Future<List<Map<String,Object?>>> _load() async {
    final rows=await EntryRepository.instance.all();
    return rows.where((row)=>(row['reorder_needed'] as int? ?? 0)==1).toList();
  }
  Future<void> _refresh() async {setState(()=>future=_load());}
  Future<void> _markDone(Map<String,Object?> row) async {
    await EntryRepository.instance.save({'reorder_needed':0,'inventory':'Besitze ich'},id:row['id'] as int);
    await _refresh();
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("${row['title']??'Material'}: als vorhanden markiert.")));
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Nachfüll- & Sammelliste'),actions:[
      IconButton(tooltip:'Aktualisieren',onPressed:_refresh,icon:const Icon(Icons.refresh))
    ]),
    body:Container(
      decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(snapshot.hasError)return Center(child:Text('Die Liste konnte nicht geladen werden: ${snapshot.error}'));
        final rows=snapshot.data??[];
        if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
          Icon(Icons.inventory_2_outlined,color:C.gold,size:48),
          const SizedBox(height:12),
          Text('Alles auf Vorrat?',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
          const SizedBox(height:6),
          Text('Hier erscheinen Materialien, die du im Eintrag auf deine Nachfüll- oder Sammelliste gesetzt hast.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:13)),
        ])));
        return ListView(padding:const EdgeInsets.all(14),children:[
          Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),child:Row(children:[
            Icon(Icons.shopping_basket_outlined,color:C.paleGold,size:28),const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('${rows.length} offene ${rows.length==1?'Position':'Positionen'}',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
              Text('Materialien zum Nachfüllen oder Sammeln',style:TextStyle(color:C.blue,fontSize:11)),
            ]))
          ])),
          const SizedBox(height:12),
          ...rows.map((row)=>Card(child:ListTile(
            contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:5),
            leading:Checkbox(value:false,onChanged:(_)=>_markDone(row),activeColor:C.gold),
            title:Text(row['title'] as String? ?? 'Ohne Titel',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
            subtitle:Text([
              if((row['category'] as String? ?? '').trim().isNotEmpty)row['category'] as String,
              if((row['quantity'] as String? ?? '').trim().isNotEmpty)'Vorrat: ${row['quantity']}',
              if((row['reorder_note'] as String? ?? '').trim().isNotEmpty)'Nachfüllen: ${row['reorder_note']}',
              if((row['storage_location'] as String? ?? '').trim().isNotEmpty)'Ort: ${row['storage_location']}',
            ].join(' · '),style:TextStyle(color:C.blue,fontSize:12)),
            trailing:Icon(Icons.edit_outlined,color:C.muted),
            onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));if(mounted)await _refresh();},
          ))),
          const SizedBox(height:8),
          Text('Zum Erledigen das Kästchen antippen. Der Eintrag bleibt im Lexikon erhalten.',textAlign:TextAlign.center,style:TextStyle(color:C.muted,fontSize:11)),
        ]);
      }),
    ),
  );
}

class CollectionPage extends StatefulWidget {
  final String? filter; final String initialQuery;
  const CollectionPage({super.key,this.filter,this.initialQuery=''});
  @override State<CollectionPage> createState()=>_CollectionPageState();
}
class _CollectionPageState extends State<CollectionPage>{
  late String? kind=widget.filter;
  late final q=TextEditingController(text:widget.initialQuery);
  bool favoritesOnly=false,ownedOnly=false,wantedOnly=false,transferredOnly=false;
  @override void dispose(){q.dispose();super.dispose();}
  Widget heading(String title,String subtitle,IconData icon)=>Container(
    margin:EdgeInsets.fromLTRB(14,14,14,8),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
      gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
      border:Border.all(color:C.gold.withValues(alpha:.58))),
    child:Row(children:[Icon(icon,color:C.paleGold,size:28),SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),
        Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
      ])),Text('✧  ☾  ✧',style:TextStyle(color:C.gold,fontSize:16))]));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text('Meine Sammlung'),actions:[IconButton(tooltip:'Wissenslandkarte',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const KnowledgeMapPage())),icon:const Icon(Icons.hub)),IconButton(onPressed:_new,icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[C.pageTop,C.black])),
      child:Column(children:[
        heading('Das Archiv','Alle gesammelten Einträge an einem Ort',Icons.menu_book),
        Padding(padding:EdgeInsets.fromLTRB(14,4,14,12),child:Container(
          padding:EdgeInsets.all(12),
          decoration:BoxDecoration(color:C.panel.withValues(alpha:.8),
            borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.35))),
          child:Column(children:[
            TextField(controller:q,onChanged:(_)=>setState((){}),
              decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Archiv durchsuchen')),
            const SizedBox(height:8),
            Wrap(spacing:6,runSpacing:4,children:[
              FilterChip(label:const Text('Favoriten'),selected:favoritesOnly,onSelected:(v)=>setState(()=>favoritesOnly=v)),
              FilterChip(label:const Text('Besitze ich'),selected:ownedOnly,onSelected:(v)=>setState(()=>ownedOnly=v)),
              FilterChip(label:const Text('Wunschliste'),selected:wantedOnly,onSelected:(v)=>setState(()=>wantedOnly=v)),
              FilterChip(label:const Text('Im Grimoire'),selected:transferredOnly,onSelected:(v)=>setState(()=>transferredOnly=v)),
            ]),
            const SizedBox(height:7),
            DropdownButtonFormField<String?>(initialValue:kind,decoration:const InputDecoration(labelText:'Bereich'),
              items:[const DropdownMenuItem(value:null,child:Text('Alle Bereiche')),...kinds.map((k)=>DropdownMenuItem(value:k,child:Text(k)))],
              onChanged:(v)=>setState(()=>kind=v)),
          ]))),
        Expanded(child:FutureBuilder(future:EntryRepository.instance.all(kind:kind,query:q.text),builder:(context,s){
          if(!s.hasData)return const Center(child:CircularProgressIndicator());
          final filtered=s.data!.where((r)=>
            (!favoritesOnly || (r['favorite'] as int? ?? 0)==1) &&
            (!ownedOnly || r['inventory']=='Besitze ich') &&
            (!wantedOnly || r['inventory']=='Möchte ich haben') &&
            (!transferredOnly || (r['transferred'] as int? ?? 0)==1)).toList();
          if(filtered.isEmpty)return Center(child:Padding(padding:EdgeInsets.all(28),
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              Icon(Icons.auto_stories,color:C.gold,size:42),SizedBox(height:12),
              Text('Noch keine passenden Einträge',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:18)),
              SizedBox(height:6),const Text('Passe deine Filter an oder lege einen neuen Eintrag an.',
                textAlign:TextAlign.center,style:TextStyle(color:C.blue)),
            ])));
          return ListView(padding:EdgeInsets.fromLTRB(14,0,14,18),
            children:filtered.map((r)=>Container(
              margin:EdgeInsets.only(bottom:9),
              decoration:BoxDecoration(borderRadius:BorderRadius.circular(15),
                gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
                border:Border.all(color:C.gold.withValues(alpha:.42))),
              child:ListTile(
                contentPadding:EdgeInsets.symmetric(horizontal:13,vertical:5),
                leading:Icon((r['favorite'] as int? ?? 0)==1?Icons.star:Icons.menu_book,color:C.paleGold,size:25),
                title:Text(r['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:17)),
                subtitle:Text('\${r['kind']} · \${r['category']??''} · \${r['status']??'Gesammelt'}',
                  style:TextStyle(color:C.blue,fontSize:11)),
                onTap:()=>_edit(r),
                trailing:IconButton(icon:Icon(Icons.delete_outline,color:C.muted),onPressed:()async{
                  final confirmed=await confirmPermanentDelete(context,title:'Eintrag löschen?',message:'„${r['title']}“ und seine zugehörigen Verknüpfungen werden dauerhaft gelöscht. Beobachtungsnotizen bleiben erhalten.');
                  if(!confirmed||!mounted)return;
                  await EntryRepository.instance.delete(r['id'] as int);
                  if(mounted)setState((){});
                }),
              ))).toList());
        })),
      ])),
  );
  Future<void> _new()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage()));setState((){});}
  Future<void> _edit(Map<String,Object?> r)async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:r)));setState((){});}
}

Widget archivePanel(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
  margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.fromLTRB(14,13,14,15),
  decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.cardStart,C.cardEnd]),border:Border.all(color:C.gold.withValues(alpha:.5))),
  child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Icon(icon,color:C.paleGold,size:21),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:19)),
      Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))
    ])),Text('✧',style:TextStyle(color:C.gold,fontSize:18))]),
    const SizedBox(height:8),Divider(color:C.gold.withValues(alpha:.25),height:12),...children
  ])
);

class ObservationDiaryPage extends StatefulWidget {
  const ObservationDiaryPage({super.key});
  @override State<ObservationDiaryPage> createState()=>_ObservationDiaryPageState();
}
class _ObservationDiaryPageState extends State<ObservationDiaryPage> {
  final search=TextEditingController();
  String filter='Alle';
  late Future<List<Map<String,Object?>>> future=ObservationRepository.instance.observations();
  void reload()=>setState(()=>future=ObservationRepository.instance.observations(query:search.text));
  Future<void> open([Map<String,Object?>? row])async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>ObservationEditorPage(row:row)));
    reload();
  }
  List<String> photoPaths(Map<String,Object?> row){
    try{return (jsonDecode((row['photos'] as String?)??'[]') as List).whereType<String>().toList();}
    catch(_){return <String>[];}
  }
  String monthLabel(String raw){
    final date=DateTime.tryParse(raw);
    if(date==null)return 'Ohne Datumsangabe';
    const months=['Januar','Februar','März','April','Mai','Juni','Juli','August','September','Oktober','November','Dezember'];
    return '${months[date.month-1]} ${date.year}';
  }
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Sammel- & Beobachtungstagebuch'),actions:[
      IconButton(tooltip:'Neuer Fund',onPressed:()=>open(),icon:const Icon(Icons.add))
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final all=snapshot.data!;
        final withPhotos=all.where((r)=>photoPaths(r).isNotEmpty).length;
        final linked=all.where((r)=>r['plant_entry_id'] is int).length;
        final rows=all.where((row){
          final photos=photoPaths(row);
          final hasLink=row['plant_entry_id'] is int;
          final matchesFilter=filter=='Alle'||(filter=='Mit Fotos'&&photos.isNotEmpty)||(filter=='Verknüpft'&&hasLink)||(filter=='Nicht verknüpft'&&!hasLink);
          return matchesFilter;
        }).toList()
          ..sort((a,b)=>((b['observed_at'] as String?)??'').compareTo((a['observed_at'] as String?)??''));
        final grouped=<String,List<Map<String,Object?>>>{};
        for(final row in rows){final key=monthLabel((row['observed_at'] as String?)??'');grouped.putIfAbsent(key,()=>[]).add(row);}
        return ListView(padding:const EdgeInsets.fromLTRB(14,14,14,26),children:[
          Container(padding:const EdgeInsets.all(15),margin:const EdgeInsets.only(bottom:13),
            decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),
            child:Row(children:[
              Icon(Icons.nature,color:C.paleGold,size:29),const SizedBox(width:11),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Deine Naturchronik',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
                Text('${all.length} Treffer · $withPhotos mit Fotos · $linked verknüpft',style:TextStyle(color:C.blue,fontSize:11))
              ]))
            ])),
          TextField(controller:search,onChanged:(_)=>reload(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Fundort, Wetter, Beschreibung suchen ...')),
          const SizedBox(height:9),
          Wrap(spacing:7,runSpacing:5,children:[
            for(final item in ['Alle','Mit Fotos','Verknüpft','Nicht verknüpft'])
              ChoiceChip(label:Text(item),selected:filter==item,onSelected:(_)=>setState(()=>filter=item))
          ]),
          const SizedBox(height:10),
          if(rows.isEmpty)Padding(padding:const EdgeInsets.symmetric(vertical:38),child:Column(children:[
            Icon(Icons.filter_list_off,color:C.gold,size:38),
            const SizedBox(height:9),
            Text(all.isEmpty?'Dein Sammel- und Beobachtungstagebuch beginnt hier':'Keine passenden Einträge gefunden',
              style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
            const SizedBox(height:6),
            Text(all.isEmpty?'Halte Pflanzenfunde, Materialien, Fundorte und Beobachtungen fest.':'Ändere den Suchbegriff oder wähle einen anderen Filter.',
              textAlign:TextAlign.center,style:TextStyle(color:C.blue)),
            if(all.isEmpty)Padding(padding:const EdgeInsets.only(top:14),child:FilledButton.icon(onPressed:()=>open(),icon:const Icon(Icons.add),label:const Text('Ersten Fund dokumentieren')))
          ])),
          for(final group in grouped.entries)...[
            Padding(padding:const EdgeInsets.fromLTRB(2,13,2,8),child:Row(children:[
              Text(group.key.toUpperCase(),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,letterSpacing:1.1,fontSize:16)),
              const SizedBox(width:9),Expanded(child:Divider(color:C.gold.withValues(alpha:.35)))
            ])),
            for(final row in group.value)
              Builder(builder:(context){
                final paths=photoPaths(row);
                final rawDate=(row['observed_at'] as String?)??'';
                final date=DateTime.tryParse(rawDate);
                final dateLabel=date==null?rawDate:'${date.day.toString().padLeft(2,'0')}.${date.month.toString().padLeft(2,'0')}.${date.year}';
                final place=(row['place'] as String?)?.trim()??'';
                final condition=(row['condition'] as String?)?.trim()??'';
                final weather=(row['weather'] as String?)?.trim()??'';
                return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(14),border:Border.all(color:C.gold.withValues(alpha:.38))),
                  child:ListTile(
                    contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:5),
                    leading:paths.isNotEmpty?ClipRRect(borderRadius:BorderRadius.circular(9),child:Image.file(File(paths.first),width:58,height:58,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Icon(Icons.eco,color:C.gold))):Icon(Icons.eco_outlined,color:C.paleGold,size:29),
                    title:Text(place.isNotEmpty?place:'Fund ohne Ortsangabe',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18)),
                    subtitle:Text([dateLabel,if(weather.isNotEmpty)weather,if(condition.isNotEmpty)condition].join(' · '),maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),
                    trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                      const Icon(Icons.chevron_right,color:C.gold),
                      if(row['plant_entry_id'] is int)Icon(Icons.link,color:C.blue,size:14)
                    ]),
                    onTap:()=>open(row)
                  ));
              })
          ]
        ]);
      })),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>open(),backgroundColor:C.gold,foregroundColor:C.black,icon:const Icon(Icons.add),label:const Text('Fund festhalten')),
  );
}



class MaterialLexiconPage extends StatefulWidget {
  const MaterialLexiconPage({super.key});
  @override State<MaterialLexiconPage> createState()=>_MaterialLexiconPageState();
}
class _MaterialLexiconPageState extends State<MaterialLexiconPage> {
  final search=TextEditingController();
  String? selectedGroup;
  late Future<List<Map<String,Object?>>> future=EntryRepository.instance.all(kind:'Material');
  @override void dispose(){search.dispose();super.dispose();}
  void reload()=>setState(()=>future=EntryRepository.instance.all(kind:'Material',query:search.text));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Natur- & Materiallexikon'),actions:[
      IconButton(tooltip:'Neuer Lexikon-Eintrag',onPressed:_create,icon:const Icon(Icons.add))
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:Column(children:[
        Container(margin:const EdgeInsets.fromLTRB(14,14,14,10),padding:const EdgeInsets.all(15),
          decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
            borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.55))),
          child:Row(children:[
            Icon(Icons.local_florist,color:C.paleGold,size:30),const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('NATURA · MATERIA',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),
              Text('Pflanzen · Gewürze · Steine · Kerzenfarben und Naturmaterialien',style:TextStyle(color:C.blue,fontSize:11))
            ]))
          ])),
        Padding(padding:const EdgeInsets.fromLTRB(14,0,14,8),child:TextField(
          controller:search,onChanged:(_)=>reload(),
          decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Lexikon durchsuchen ...'))),
        SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12),
          children:[_groupChip('Alle',null),...materialGroups.map((g)=>_groupChip(g,g))])),
        Expanded(child:FutureBuilder<List<Map<String,Object?>>>(
          future:future,builder:(context,snapshot){
            if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
            final rows=snapshot.data!.where((e)=>selectedGroup==null||e['category']==selectedGroup).toList();
            if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),
              child:Column(mainAxisSize:MainAxisSize.min,children:[
                Icon(Icons.spa_outlined,color:C.gold,size:44),const SizedBox(height:12),
                Text(search.text.isEmpty?'Dein Lexikon ist noch leer':'Keine passenden Einträge gefunden',
                  textAlign:TextAlign.center,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
                const SizedBox(height:6),
                Text('Lege Pflanzen, Kräuter, Steine oder andere Materialien an und sammle dein Wissen an einem Ort.',
                  textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),
                const SizedBox(height:14),
                FilledButton.icon(onPressed:_create,icon:const Icon(Icons.add),label:const Text('Ersten Eintrag anlegen'))
              ])));
            return ListView.builder(padding:const EdgeInsets.fromLTRB(14,4,14,20),itemCount:rows.length,
              itemBuilder:(context,index){
                final row=rows[index];
                final subtitle=[row['category'],row['botanical_name'],row['habitat']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · ');
                return Container(margin:const EdgeInsets.only(bottom:9),
                  decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
                    borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),
                  child:ListTile(
                    leading:Icon(Icons.eco_outlined,color:C.paleGold,size:26),
                    title:Text(row['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:18)),
                    subtitle:Text(subtitle.isEmpty?'Noch keine Kurzdetails':subtitle,style:TextStyle(color:C.blue,fontSize:11),maxLines:2,overflow:TextOverflow.ellipsis),
                    trailing:Icon(Icons.chevron_right,color:C.gold),
                    onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row))).then((_)=>reload()),
                  ));
              });
          })),
      ])),
    floatingActionButton:FloatingActionButton.extended(onPressed:_create,backgroundColor:C.gold,foregroundColor:C.black,
      icon:const Icon(Icons.add),label:const Text('Eintrag')),
  );
  Widget _groupChip(String label,String? value)=>Padding(padding:const EdgeInsets.only(right:6),
    child:ChoiceChip(label:Text(label),selected:selectedGroup==value,onSelected:(_)=>setState(()=>selectedGroup=value)));
  Future<void> _create()async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage(initialKind:'Material')));
    reload();
  }
}

class KnowledgeMapPage extends StatefulWidget {
  const KnowledgeMapPage({super.key});
  @override State<KnowledgeMapPage> createState()=>_KnowledgeMapPageState();
}
class _KnowledgeMapPageState extends State<KnowledgeMapPage> {
  late Future<List<Map<String,Object?>>> _entries=EntryRepository.instance.all();
  late Future<List<Map<String,Object?>>> _links=EntryRepository.instance.allLinks();
  final search=TextEditingController();
  String selectedKind='Alle';
  void _reload(){setState((){_entries=EntryRepository.instance.all();_links=EntryRepository.instance.allLinks();});}
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Wissenslandkarte'),actions:[IconButton(onPressed:_reload,icon:const Icon(Icons.refresh))]),
    body:FutureBuilder<List<Map<String,Object?>>>(
      future:_entries,builder:(context,entrySnap){
        if(!entrySnap.hasData)return const Center(child:CircularProgressIndicator());
        final allEntries=entrySnap.data!;
        final entries=allEntries.where((e)=>(selectedKind=='Alle'||e['kind']==selectedKind)&&
          (search.text.trim().isEmpty||['title','category','kind','tags'].any((k)=>(e[k] as String? ?? '').toLowerCase().contains(search.text.trim().toLowerCase())))).toList();
        return FutureBuilder<List<Map<String,Object?>>>(
          future:_links,builder:(context,linkSnap){
            if(!linkSnap.hasData)return const Center(child:CircularProgressIndicator());
            final links=linkSnap.data!;
            final ids=entries.map((e)=>e['id'] as int).toSet();
            final visibleLinks=links.where((l)=>ids.contains(l['source_id'])&&ids.contains(l['target_id'])).toList();
            final positions=<int,Offset>{};
            for(var i=0;i<entries.length;i++){
              final angle=(2*math.pi*i/math.max(1,entries.length))-math.pi/2;
              final radius=entries.length<=1?0.0:math.min(132.0,45.0+entries.length*5.0).toDouble();
              positions[entries[i]['id'] as int]=Offset(math.cos(angle)*radius,math.sin(angle)*radius);
            }
            return Column(children:[
              Padding(padding:const EdgeInsets.fromLTRB(13,10,13,7),child:TextField(
                controller:search,onChanged:(_)=>setState((){}),
                decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Wissensnetz durchsuchen ...'))),
              SizedBox(height:42,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12),
                children:['Alle',...kinds.where((k)=>k!='Import'&&k!='Journal')].map((k)=>Padding(
                  padding:const EdgeInsets.only(right:6),
                  child:ChoiceChip(label:Text(k),selected:selectedKind==k,onSelected:(_)=>setState(()=>selectedKind=k)))).toList())),
              Expanded(child:LayoutBuilder(builder:(context,constraints){
                final size=Size(constraints.maxWidth,constraints.maxHeight);
                final c=Offset(size.width/2,size.height/2);
                if(entries.isEmpty)return Center(child:Text('Keine passenden Einträge im Wissensnetz.',style:TextStyle(color:C.blue)));
                return InteractiveViewer(minScale:.65,maxScale:2.8,boundaryMargin:const EdgeInsets.all(180),
                  child:SizedBox(width:size.width,height:size.height,child:Stack(children:[
                    Positioned.fill(child:CustomPaint(painter:KnowledgeLinksPainter(
                      positions:positions,links:visibleLinks,center:c,color:C.gold))),
                    for(final entry in entries)
                      Builder(builder:(context){
                        final id=entry['id'] as int;
                        final pos=positions[id]!;
                        final connected=visibleLinks.where((l)=>l['source_id']==id||l['target_id']==id).length;
                        final x=(c.dx+pos.dx-57).clamp(0.0,math.max(0.0,size.width-114)).toDouble();
                        final y=(c.dy+pos.dy-35).clamp(0.0,math.max(0.0,size.height-70)).toDouble();
                        return Positioned(left:x,top:y,width:114,height:70,child:GestureDetector(
                          onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:entry))).then((_)=>_reload()),
                          child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:5),
                            decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(13),
                              border:Border.all(color:C.gold.withValues(alpha:.75)),
                              boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.35),blurRadius:8)]),
                            child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                              Icon(entry['kind']=='Material'?Icons.eco_outlined:Icons.auto_awesome,color:C.paleGold,size:16),
                              Text(entry['title'] as String,maxLines:2,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,
                                style:TextStyle(color:C.cream,fontSize:10,fontWeight:FontWeight.w600)),
                              Text('$connected Verknüpfungen',style:TextStyle(color:C.blue,fontSize:8))
                            ]))));
                      }),
                    if(visibleLinks.isEmpty)Positioned(left:12,right:12,bottom:15,child:Container(padding:const EdgeInsets.all(12),
                      decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(12),border:Border.all(color:C.gold.withValues(alpha:.4))),
                      child:Text('Tippe einen Eintrag an und verbinde ihn im Abschnitt „Wissensnetz“ mit anderen Einträgen.',
                        textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12))))
                  ])));
              })),
              Container(width:double.infinity,padding:const EdgeInsets.fromLTRB(14,9,14,12),decoration:BoxDecoration(
                color:C.panel,border:Border(top:BorderSide(color:C.gold.withValues(alpha:.35)))),
                child:Text('${entries.length} Einträge · ${visibleLinks.length} Verbindungen sichtbar · Zum Zoomen auseinanderziehen',
                  style:TextStyle(color:C.blue,fontSize:11),textAlign:TextAlign.center)),
            ]);
          });
      }),
  );
}

class KnowledgeLinksPainter extends CustomPainter {
  final Map<int,Offset> positions;
  final List<Map<String,Object?>> links;
  final Offset center;
  final Color color;
  KnowledgeLinksPainter({required this.positions,required this.links,required this.center,required this.color});
  @override void paint(Canvas canvas,Size size){
    final paint=Paint()..color=color.withValues(alpha:.7)..strokeWidth=1.5..style=PaintingStyle.stroke;
    for(final link in links){
      final a=positions[link['source_id'] as int],b=positions[link['target_id'] as int];
      if(a==null||b==null)continue;
      canvas.drawLine(center+a,center+b,paint);
      final mid=center+(a+b)/2;
      canvas.drawCircle(mid,2.4,Paint()..color=color);
    }
  }
  @override bool shouldRepaint(covariant KnowledgeLinksPainter old)=>old.positions!=positions||old.links!=links||old.center!=center||old.color!=color;
}



class OnlineResearchPage extends StatefulWidget {
  const OnlineResearchPage({super.key});
  @override State<OnlineResearchPage> createState()=>_OnlineResearchPageState();
}
class _OnlineResearchPageState extends State<OnlineResearchPage> {
  final query=TextEditingController();
  String topic='Rituale',language='Deutsch';
  bool searching=false;
  String error='';
  List<Map<String,String>> results=[];
  static const topics=['Rituale','Flüche','Spelljars','Zauber & Sprüche','Schutz','Reinigung','Liebe & Bindung','Glück & Wohlstand','Öle & Salze','Räucherwerk','Kräuter & Materialien','Folklore & Überlieferungen'];
  @override void dispose(){query.dispose();super.dispose();}
  String get topicHint {
    switch(topic){
      case 'Flüche': return 'z. B. historischer Fluch, Überlieferung, Bannspruch';
      case 'Spelljars': return 'z. B. Schutz-Spelljar, Zutaten, Schichtaufbau';
      case 'Rituale': return 'z. B. Schutzritual, Jahreskreis, Vollmond';
      case 'Folklore & Überlieferungen': return 'z. B. regionale Bräuche, Volksglaube';
      default: return 'Wonach möchtest du suchen?';
    }
  }
  String _resultUrl(String href){
    if(href.startsWith('//'))href='https:$href';
    final parsed=Uri.tryParse(href);
    if(parsed==null)return '';
    final value=parsed.queryParameters['uddg']??href;
    final uri=Uri.tryParse(value);
    return uri!=null&&(uri.scheme=='http'||uri.scheme=='https')&&uri.host.isNotEmpty?uri.toString():'';
  }
  Future<void> searchOnline()async{
    final term=query.text.trim();
    if(term.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Gib zuerst einen Suchbegriff ein.')));return;}
    setState(() { searching=true; error=''; results=[]; });
    final lang=language=='Deutsch'?'German':'English';
    final fullQuery='$topic $term witchcraft folklore magical practice $lang';
    try{
      final uri=Uri.https('html.duckduckgo.com','/html/',{'q':fullQuery});
      final response=await http.get(uri,headers:{
        'User-Agent':'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
        'Accept':'text/html,application/xhtml+xml'
      }).timeout(const Duration(seconds:20));
      if(response.statusCode!=200)throw Exception('Suchdienst antwortet mit HTTP ${response.statusCode}.');
      final document=html_parser.parse(response.body);
      final found=<Map<String,String>>[];
      for(final anchor in document.querySelectorAll('a.result__a')){
        final title=anchor.text.trim();
        final href=_resultUrl(anchor.attributes['href']??'');
        final container=anchor.parent?.parent;
        final snippet=(container?.querySelector('.result__snippet')?.text??'').trim();
        if(title.isNotEmpty&&href.isNotEmpty&&!found.any((e)=>e['url']==href)){
          found.add({'title':title,'url':href,'snippet':snippet});
        }
      }
      if(!mounted)return;
      setState(()=>results=found);
      if(found.isEmpty)setState(()=>error='Keine Treffer erhalten. Der Suchdienst kann die Anfrage begrenzen. Versuche einen anderen Suchbegriff.');
    }catch(e){
      if(mounted)setState(()=>error='Die Suche hat nicht funktioniert: $e');
    }finally{if(mounted)setState(()=>searching=false);}
  }
  Future<void> saveResult(Map<String,String> result)async{
    final url=result['url']??'';
    final existing=await SourceRepository.instance.sources(query:url);
    if(existing.any((e)=>e['url']==url)){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Diese Quelle ist bereits im Quellenarchiv.')));
      return;
    }
    await SourceRepository.instance.saveSource({'title':result['title']??'Online-Fundstück','source_type':'Webseite','url':url,'tradition':topic,'locator':'Online-Recherche','notes':result['snippet']??'','original_text':result['snippet']??''});
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Fundstück im Quellenarchiv gespeichert.')));
  }
  Future<void> openResult(Map<String,String> result)async{
    final url=result['url']??'';
    if(url.isEmpty)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>WebResearchReader(title:result['title']??'Fundstück',url:url,topic:topic,snippet:result['snippet']??'')));
  }
  Future<void> quickSearch(String term)async{query.text=term;await searchOnline();}
  Widget panel(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.4))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:C.paleGold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
        Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))
      ]))]),const Divider(),...children
    ]));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Online-Recherche')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.all(14),children:[
        Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),borderRadius:BorderRadius.circular(18),border:Border.all(color:C.gold.withValues(alpha:.55))),
          child:Column(children:[
            Icon(Icons.travel_explore,color:C.paleGold,size:34),const SizedBox(height:8),
            Text('Wissen aus dem Netz entdecken',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
            const SizedBox(height:5),
            Text('Suchergebnisse erscheinen direkt hier. Öffne Fundstücke in der integrierten Leseseite und speichere interessante Quellen in deinem Archiv.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12,height:1.4))
          ])),
        const SizedBox(height:14),
        panel('Deine Suche','Wähle einen Bereich und gib einen Begriff ein.',Icons.search,[
          DropdownButtonFormField<String>(initialValue:topic,decoration:const InputDecoration(labelText:'Themenbereich'),items:topics.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>topic=v??topic)),
          const SizedBox(height:10),
          TextField(controller:query,textInputAction:TextInputAction.search,onSubmitted:(_)=>searchOnline(),decoration:InputDecoration(labelText:'Suchbegriff',hintText:topicHint,prefixIcon:const Icon(Icons.auto_awesome))),
          const SizedBox(height:12),
          DropdownButtonFormField<String>(initialValue:language,decoration:const InputDecoration(labelText:'Sprache'),items:const [DropdownMenuItem(value:'Deutsch',child:Text('Deutsch')),DropdownMenuItem(value:'English',child:Text('English'))],onChanged:(v)=>setState(()=>language=v??language)),
          const SizedBox(height:12),
          SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:searching?null:searchOnline,icon:searching?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.search),label:Text(searching?'Suche läuft ...':'Im Archivnetz suchen')))
        ]),
        if(searching)const Padding(padding:EdgeInsets.all(18),child:Center(child:CircularProgressIndicator())),
        if(error.isNotEmpty)Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(12)),child:Text(error,style:TextStyle(color:C.cream,fontSize:12))),
        if(results.isNotEmpty)...[
          Text('${results.length} Fundstücke',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
          const SizedBox(height:8),
          ...results.map((result)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(13),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(14),border:Border.all(color:C.gold.withValues(alpha:.32))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(result['title']??'',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
            const SizedBox(height:5),
            if((result['snippet']??'').isNotEmpty)Text(result['snippet']!,maxLines:4,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.cream,fontSize:12,height:1.35)),
            const SizedBox(height:8),
            Text(Uri.parse(result['url']!).host,style:TextStyle(color:C.blue,fontSize:10)),
            const SizedBox(height:5),
            Row(children:[
              Expanded(child:OutlinedButton.icon(onPressed:()=>openResult(result),icon:const Icon(Icons.chrome_reader_mode_outlined),label:const Text('Lesen'))),
              const SizedBox(width:8),
              IconButton(tooltip:'Im Quellenarchiv speichern',onPressed:()=>saveResult(result),icon:Icon(Icons.bookmark_add_outlined,color:C.paleGold))
            ])
          ])))
        ],
        panel('Schnellzugriff','Ein Thema antippen und direkt suchen.',Icons.auto_awesome,[
          Wrap(spacing:7,runSpacing:7,children:['Schutzritual','Reinigungsritual','Liebeszauber','Bannspruch','Fluch Überlieferung','Schutz-Spelljar','Glücksritual','Mondritual','Räuchermischung'].map((v)=>ActionChip(label:Text(v),onPressed:searching?null:()=>quickSearch(v))).toList())
        ]),
        Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(13),border:Border.all(color:C.gold.withValues(alpha:.25))),
          child:Text('Die Suche nutzt DuckDuckGo. Webseiten werden von ihren jeweiligen Betreibern bereitgestellt und können sich ändern. COMPENDIUM prüft Inhalte nicht automatisch auf Richtigkeit oder Herkunft. Gespeichert werden Titel, URL und der verfügbare Suchausschnitt; den vollständigen Webseiteninhalt kannst du in der Leseseite ansehen.',style:TextStyle(color:C.cream,fontSize:11,height:1.45)))
      ])));
}

class WebResearchReader extends StatefulWidget {
  final String title,url,topic,snippet;
  const WebResearchReader({super.key,required this.title,required this.url,required this.topic,required this.snippet});
  @override State<WebResearchReader> createState()=>_WebResearchReaderState();
}
class _WebResearchReaderState extends State<WebResearchReader>{
  late final WebViewController controller;
  bool loading=true;
  @override void initState(){
    super.initState();
    controller=WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted:(_){if(mounted)setState(()=>loading=true);},
        onPageFinished:(_){if(mounted)setState(()=>loading=false);},
        onWebResourceError:(error){if(mounted)setState(()=>loading=false);}
      ))
      ..loadRequest(Uri.parse(widget.url));
  }
  Future<void> saveSource()async{
    final existing=await SourceRepository.instance.sources(query:widget.url);
    if(existing.any((e)=>e['url']==widget.url)){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Diese Quelle ist bereits gespeichert.')));
      return;
    }
    var pageText=widget.snippet;
    try{
      final extracted=await controller.runJavaScriptReturningResult('document.body.innerText');
      final textValue=extracted is String?extracted:extracted.toString();
      if(textValue.trim().isNotEmpty)pageText=textValue.trim().substring(0,textValue.trim().length>50000?50000:textValue.trim().length);
    }catch(_){}
    await SourceRepository.instance.saveSource({'title':widget.title,'source_type':'Webseite','url':widget.url,'tradition':widget.topic,'locator':'Online-Recherche','notes':widget.snippet,'original_text':pageText});
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pageText.length>widget.snippet.length?'Quelle und Webseiten-Text im Quellenarchiv gespeichert.':'Quelle mit Suchausschnitt gespeichert.')));
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.title,maxLines:1,overflow:TextOverflow.ellipsis),actions:[
      IconButton(tooltip:'Quelle speichern',onPressed:saveSource,icon:const Icon(Icons.bookmark_add_outlined)),
      IconButton(tooltip:'Im Browser öffnen',onPressed:()=>launchUrl(Uri.parse(widget.url),mode:LaunchMode.externalApplication),icon:const Icon(Icons.open_in_browser))
    ]),
    body:Stack(children:[WebViewWidget(controller:controller),if(loading)const LinearProgressIndicator()])
  );
}

class ImportPage extends StatefulWidget{const ImportPage({super.key});@override State<ImportPage> createState()=>_ImportPageState();}
class _ImportPageState extends State<ImportPage>{
  final title=TextEditingController(),source=TextEditingController(),original=TextEditingController();
  @override void dispose(){title.dispose();source.dispose();original.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text('Magischer Import')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:EdgeInsets.fromLTRB(15,14,15,28),children:[
        Container(padding:EdgeInsets.all(17),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
            gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),
            border:Border.all(color:C.gold.withValues(alpha:.62))),
          child:Column(children:[
            Icon(Icons.auto_stories,color:C.paleGold,size:34),
            SizedBox(height:8),
            Text('Wissen bewahren',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:24)),
            SizedBox(height:5),
            Text('Originaltexte, Transkripte und Fundstücke an einem sicheren Ort sammeln.',
              textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),
            SizedBox(height:10),const OrnamentalDivider(),
          ])),
        SizedBox(height:14),
        Container(padding:EdgeInsets.all(15),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
            color:C.panel,border:Border.all(color:C.gold.withValues(alpha:.4))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Neue Quelle',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:20)),
            const SizedBox(height:8),
            TextField(controller:title,decoration:const InputDecoration(labelText:'Titel')),
            const SizedBox(height:10),
            TextField(controller:source,decoration:const InputDecoration(labelText:'Quelle / Link')),
            const SizedBox(height:10),
            TextField(controller:original,minLines:10,maxLines:18,
              decoration:const InputDecoration(labelText:'Originaltext / Transkript',alignLabelWithHint:true)),
            const SizedBox(height:14),
            SizedBox(width:double.infinity,child:FilledButton.icon(
              onPressed:()async{
                await EntryRepository.instance.save({'title':title.text.trim().isEmpty?'Import':title.text.trim(),
                  'kind':'Import','category':'','body':original.text,'notes':'','tags':'','sources':source.text,
                  'favorite':0,'transferred':0,'book':'','page':''});
                title.clear();source.clear();original.clear();
                if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Import gespeichert.')));
              },icon:const Icon(Icons.save),label:const Text('Im Archiv bewahren'))),
          ])),
      ])),
  );
}


const recipeTypes=['Öle','Salze','Räuchermischungen','Spelljars'];
class RecipePage extends StatefulWidget{const RecipePage({super.key});@override State<RecipePage> createState()=>_RecipePageState();}
class _RecipePageState extends State<RecipePage>{
  final search=TextEditingController();String? selectedType;
  late Future<List<Map<String,Object?>>> future=RecipeRepository.instance.recipes();
  void reload()=>setState(()=>future=RecipeRepository.instance.recipes(type:selectedType,query:search.text));
  Future<void> open([Map<String,Object?>? row])async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeEditorPage(row:row)));reload();}
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Rezeptverwaltung'),actions:[IconButton(onPressed:()=>open(),icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
      Container(margin:const EdgeInsets.fromLTRB(14,14,14,10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.55))),child:Row(children:[Icon(Icons.menu_book,color:C.paleGold,size:30),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('DIE REZEPTSAMMLUNG',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),Text('Öle · Salze · Räucherwerk · Spelljars',style:TextStyle(color:C.blue,fontSize:11))]))])),
      Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:TextField(controller:search,onChanged:(_)=>reload(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Rezepte durchsuchen ...'))),
      SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),children:[ChoiceChip(label:const Text('Alle'),selected:selectedType==null,onSelected:(_){selectedType=null;reload();}),...recipeTypes.map((t)=>Padding(padding:const EdgeInsets.only(left:6),child:ChoiceChip(label:Text(t),selected:selectedType==t,onSelected:(_){selectedType=t;reload();})))])),
      Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());final rows=snapshot.data!;if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.receipt_long,color:C.gold,size:46),const SizedBox(height:12),Text('Deine Rezeptsammlung ist noch leer',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),const SizedBox(height:7),Text('Lege eigene Mischungen und Herstellungsweisen an.',textAlign:TextAlign.center,style:TextStyle(color:C.blue)),const SizedBox(height:14),FilledButton.icon(onPressed:()=>open(),icon:const Icon(Icons.add),label:const Text('Erstes Rezept anlegen'))])));return ListView(padding:const EdgeInsets.all(14),children:rows.map((r)=>Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),child:ListTile(leading:Icon(Icons.auto_awesome,color:C.paleGold),title:Text(r['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18)),subtitle:Text('${r['recipe_type']} · ${(r['purpose'] as String? ?? '').trim()}',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),trailing:const Icon(Icons.chevron_right,color:C.gold),onTap:()=>open(r)))).toList());}))
    ])),floatingActionButton:FloatingActionButton.extended(onPressed:()=>open(),backgroundColor:C.gold,foregroundColor:C.black,icon:const Icon(Icons.add),label:const Text('Rezept')));
}


class SourceArchivePage extends StatefulWidget {
  const SourceArchivePage({super.key});
  @override State<SourceArchivePage> createState()=>_SourceArchivePageState();
}
class _SourceArchivePageState extends State<SourceArchivePage>{
  final search=TextEditingController();
  late Future<List<Map<String,Object?>>> future=SourceRepository.instance.sources();
  @override void dispose(){search.dispose();super.dispose();}
  void reload()=>setState(()=>future=SourceRepository.instance.sources(query:search.text));
  Future<void> openEditor([Map<String,Object?>? row])async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>SourceEditorPage(row:row)));reload();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Quellen & Überlieferungen'),actions:[IconButton(onPressed:()=>openEditor(),icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
      Container(margin:const EdgeInsets.fromLTRB(14,14,14,10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.55))),child:Row(children:[Icon(Icons.library_books,color:C.paleGold,size:30),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('QUELLEN · TRADITIONEN',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),Text('Bücher, Webseiten, Videos und überlieferte Fundstücke bewahren.',style:TextStyle(color:C.blue,fontSize:11))]))])),
      Padding(padding:const EdgeInsets.fromLTRB(14,0,14,10),child:TextField(controller:search,onChanged:(_)=>reload(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Quellen durchsuchen ...'))),
      Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final rows=snapshot.data!;
        if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.auto_stories,color:C.gold,size:44),const SizedBox(height:12),Text(search.text.isEmpty?'Dein Quellenarchiv ist noch leer':'Keine Quellen gefunden',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),const SizedBox(height:7),Text('Lege Bücher, Webseiten, Videos, Transkripte oder mündliche Überlieferungen an.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),const SizedBox(height:14),FilledButton.icon(onPressed:()=>openEditor(),icon:const Icon(Icons.add),label:const Text('Erste Quelle anlegen'))])));
        return ListView.builder(padding:const EdgeInsets.fromLTRB(14,3,14,20),itemCount:rows.length,itemBuilder:(context,index){final row=rows[index];final meta=[row['source_type'],row['author'],row['year'],row['tradition']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · ');return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),child:ListTile(leading:Icon(Icons.menu_book,color:C.paleGold),title:Text(row['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:17)),subtitle:Text(meta.isEmpty?'Quelle ohne weitere Angaben':meta,style:TextStyle(color:C.blue,fontSize:11)),onTap:()=>openEditor(row),trailing:Icon(Icons.edit_outlined,color:C.muted)));});
      }))
    ]))),
    floatingActionButton:FloatingActionButton(onPressed:()=>openEditor(),backgroundColor:C.gold,foregroundColor:C.black,child:const Icon(Icons.add)));
}


class JournalPage extends StatefulWidget {
  const JournalPage({super.key});
  @override State<JournalPage> createState()=>_JournalPageState();
}
class _JournalPageState extends State<JournalPage> {
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text('Magisches Journal'),actions:[
      IconButton(onPressed:_new,icon:Icon(Icons.add))
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder(future:EntryRepository.instance.all(kind:'Journal'),builder:(context,s){
        if(!s.hasData)return Center(child:CircularProgressIndicator());
        final rows=s.data!;
        if(rows.isEmpty)return Center(child:Padding(padding:EdgeInsets.all(25),
          child:Container(padding:EdgeInsets.all(22),
            decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),
              gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),
              border:Border.all(color:C.gold.withValues(alpha:.55))),
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              Icon(Icons.edit_note,color:C.paleGold,size:48),
              SizedBox(height:12),
              Text('Dein Journal ist noch leer',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),
              SizedBox(height:7),
              Text('Halte Gedanken, Beobachtungen und persönliche Notizen fest.',
                textAlign:TextAlign.center,style:TextStyle(color:C.blue)),
              SizedBox(height:15),
              FilledButton.icon(onPressed:_new,icon:Icon(Icons.add),label:const Text('Ersten Eintrag schreiben')),
            ]))));
        return ListView(padding:EdgeInsets.fromLTRB(14,14,14,24),children:[
          Container(padding:EdgeInsets.all(15),margin:const EdgeInsets.only(bottom:13),
            decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
              gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
              border:Border.all(color:C.gold.withValues(alpha:.55))),
            child:Row(children:[
              Icon(Icons.nightlight_round,color:C.paleGold,size:27),SizedBox(width:11),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Deine Chronik',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),
                Text('Gedanken und Erlebnisse, die du bewahren möchtest',style:TextStyle(color:C.blue,fontSize:11)),
              ])),Text('✧  ☾',style:TextStyle(color:C.gold,fontSize:16)),
            ])),
          ...rows.map((r)=>Container(
            margin:EdgeInsets.only(bottom:10),
            decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),
              gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
              border:Border.all(color:C.gold.withValues(alpha:.42))),
            child:ListTile(
              contentPadding:EdgeInsets.symmetric(horizontal:14,vertical:7),
              leading:Icon(Icons.bookmark_border,color:C.paleGold,size:25),
              title:Text(r['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:17)),
              subtitle:Text((r['body'] as String? ?? '').replaceAll('\\n',' '),maxLines:2,overflow:TextOverflow.ellipsis,
                style:TextStyle(color:C.blue,fontSize:12)),
              onTap:()=>_edit(r),
              trailing:IconButton(icon:Icon(Icons.delete_outline,color:C.muted),onPressed:()async{
                final confirmed=await confirmPermanentDelete(context,title:'Journaleintrag löschen?',message:'„${r['title']}“ wird dauerhaft aus deinem Journal gelöscht.');
                if(!confirmed||!mounted)return;
                await EntryRepository.instance.delete(r['id'] as int);
                if(mounted)setState((){});
              }),
            ))),
        ]);
      })),
  );
  Future<void> _new()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage(initialKind:'Journal')));setState((){});}
  Future<void> _edit(Map<String,Object?> row)async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));setState((){});}
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override State<SettingsPage> createState()=>_SettingsPageState();
}
class _SettingsPageState extends State<SettingsPage> {
  bool busy=false;
  String message='';
  Future<void> backup() async {
    setState(()=>busy=true);
    try {
      final dir=await getApplicationDocumentsDirectory();
      final file=File('${dir.path}/COMPENDIUM_Backup_${DateTime.now().toIso8601String().substring(0,10)}.json');
      await file.writeAsString(await ArchiveSettingsRepository.instance.makeBackup());
      await Share.shareXFiles([XFile(file.path)],text:'COMPENDIUM Datensicherung');
      if(mounted)setState(()=>message='Sicherungsdatei wurde erstellt.');
    } catch(e) { if(mounted)setState(()=>message='Sicherung fehlgeschlagen: $e'); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  Future<void> restore() async {
    final result=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json']);
    if(result==null || result.files.single.path==null || !mounted)return;
    final fileName=result.files.single.name;
    final confirmed=await showDialog<bool>(
      context:context,
      builder:(dialogContext)=>AlertDialog(
        backgroundColor:C.cardDeep,
        title:Text('Backup wiederherstellen?',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont)),
        content:Text(
          'Die Sicherung „$fileName“ wird mit deinem aktuellen Archiv zusammengeführt. '
          'Passende vorhandene Einträge, Rezepte und Quellen können dabei durch die Sicherungsdaten aktualisiert werden. '
          'Nicht passende Inhalte bleiben erhalten. Möchtest du fortfahren?',
          style:TextStyle(color:C.cream,height:1.45),
        ),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(dialogContext,false),child:Text('Abbrechen')),
          FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:Text('Wiederherstellen')),
        ],
      ),
    );
    if(confirmed!=true || !mounted)return;
    setState(()=>busy=true);
    try {
      final raw=await File(result.files.single.path!).readAsString();
      final count=await ArchiveSettingsRepository.instance.restoreBackup(raw);
      if(mounted)setState(()=>message='$count Einträge wurden wiederhergestellt bzw. ergänzt.');
    } catch(e) { if(mounted)setState(()=>message='Wiederherstellung fehlgeschlagen: $e'); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  Widget settingPanel(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
      gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
      border:Border.all(color:C.gold.withValues(alpha:.45))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:C.paleGold,size:24),SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:19)),
          Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
        ])),Text('✧',style:TextStyle(color:C.gold,fontSize:18))]),
      SizedBox(height:8),Divider(color:C.gold.withValues(alpha:.25),height:12),
      ...children,
    ]));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text('Einstellungen')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:EdgeInsets.fromLTRB(15,14,15,28),children:[
        Container(padding:EdgeInsets.all(18),margin:const EdgeInsets.only(bottom:14),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
            gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),
            border:Border.all(color:C.gold.withValues(alpha:.62))),
          child:Column(children:[
            Icon(Icons.settings,color:C.paleGold,size:32),
            SizedBox(height:8),
            Text('Hinter den Kulissen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:23)),
            Text('Dein persönliches Archiv – lokal, privat und in deiner Hand.',
              textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),
          ])),
        settingPanel('Erscheinungsbild','Wähle die Atmosphäre deines Grimoire',Icons.palette,[
          SwitchListTile(
            contentPadding:EdgeInsets.zero,
            secondary:Icon(compendiumDarkMode.value ? Icons.dark_mode : Icons.light_mode,color:C.gold),
            title:Text(compendiumDarkMode.value ? 'Dunkler Grimoire-Modus' : 'Heller Pergament-Modus'),
            subtitle:Text(compendiumDarkMode.value
              ? 'Schwarz · Mitternachtsblau · Antikgold'
              : 'Warmes Pergament · Creme · sanftes Gold'),
            value:compendiumDarkMode.value,
            activeColor:C.gold,
            onChanged:(value) async {
              await ArchiveSettingsRepository.instance.saveDarkMode(value);
              compendiumDarkMode.value=value;
            },
          ),
          Text('Beide Darstellungen behalten denselben Aufbau. Die Überschriften verwenden eine märchenhafte Schreibschrift; längere Texte bleiben gut lesbar.',
            style:TextStyle(color:C.cream,fontSize:12,height:1.4)),
        ]),
        settingPanel('Speicherung','Deine Daten bleiben auf diesem Gerät',Icons.storage,[
          ListTile(contentPadding:EdgeInsets.zero,title:Text('Lokale Speicherung'),
            subtitle:Text('Offline nutzbar · Keine Anmeldung · Keine Cloud-Synchronisierung')),
        ]),
        settingPanel('Datensicherung','Bewahre dein Archiv sicher auf',Icons.auto_stories,[
          Text('Exportiere Einträge, Verknüpfungen, Rezepte, Beobachtungen und angehängte Fotos als JSON-Datei. Du kannst das Archiv auf diesem oder einem anderen Gerät wiederherstellen. Einträge werden anhand ihrer Inhalte zusammengeführt; Verknüpfungen werden auf die lokalen IDs übertragen.',
            style:TextStyle(color:C.cream,fontSize:13,height:1.45)),
          const SizedBox(height:12),
          SizedBox(width:double.infinity,child:FilledButton.icon(
            onPressed:busy?null:backup,icon:Icon(Icons.ios_share),label:const Text('Backup erstellen und teilen'))),
          SizedBox(width:double.infinity,child:OutlinedButton.icon(
            onPressed:busy?null:restore,icon:Icon(Icons.settings_backup_restore),label:const Text('Backup wiederherstellen'))),
          if(busy)Padding(padding:EdgeInsets.all(12),child:Center(child:CircularProgressIndicator())),
          if(message.isNotEmpty)Padding(padding:EdgeInsets.only(top:10),
            child:Text(message,style:TextStyle(color:C.blue))),
        ]),
        settingPanel('Recherche','Quellen und Bedeutungen',Icons.travel_explore,[
          Text('Online-Recherche mit Suchergebnissen in der App, integrierter Leseseite und Übernahme von Fundstücken ins Quellenarchiv.',
            style:TextStyle(color:C.cream,fontSize:13,height:1.45)),
        ]),
        Center(child:Text('✦  ARCANA · NATURA · FOLKLORE  ✦',
          style:TextStyle(color:C.gold,fontSize:10,letterSpacing:1.5))),
      ])),
  );
}
