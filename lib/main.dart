import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ArchiveDb.instance.init();
  runApp(const CompendiumApp());
}

class ArchiveDb {
  ArchiveDb._();
  static final instance = ArchiveDb._();
  Database? _db;
  Future<void> init() async {
    final path = p.join(await getDatabasesPath(), 'compendium.db');
    _db = await openDatabase(path, version: 3, onCreate: (db, v) async {
      await db.execute('''CREATE TABLE entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL,
        kind TEXT NOT NULL, category TEXT, body TEXT, notes TEXT, tags TEXT,
        sources TEXT, favorite INTEGER DEFAULT 0, transferred INTEGER DEFAULT 0,
        book TEXT, page TEXT, intention TEXT, materials TEXT, method TEXT,
        tradition TEXT, safety TEXT, inventory TEXT DEFAULT 'Unbekannt',
        status TEXT DEFAULT 'Gesammelt', quantity TEXT, storage_location TEXT, related TEXT, created TEXT, updated TEXT)''');
    }, onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        for (final column in ['intention TEXT','materials TEXT','method TEXT',
          'tradition TEXT','safety TEXT',"inventory TEXT DEFAULT 'Unbekannt'",
          "status TEXT DEFAULT 'Gesammelt'"]) {
          await db.execute('ALTER TABLE entries ADD COLUMN $column');
        }
      }
      if (oldVersion < 3) {
        for (final column in ['quantity TEXT','storage_location TEXT','related TEXT']) {
          await db.execute('ALTER TABLE entries ADD COLUMN $column');
        }
      }
    });
  }
  Database get db => _db!;
  Future<List<Map<String,Object?>>> all({String? kind, String query = ''}) async {
    final clauses=<String>[]; final args=<Object>[];
    if(kind!=null){clauses.add('kind=?');args.add(kind);}
    if(query.trim().isNotEmpty){clauses.add('(title LIKE ? OR category LIKE ? OR body LIKE ? OR notes LIKE ? OR tags LIKE ? OR sources LIKE ? OR intention LIKE ? OR materials LIKE ? OR tradition LIKE ?)');final q='%${query.trim()}%';args.addAll(List.filled(9,q));}
    return db.query('entries',where:clauses.isEmpty?null:clauses.join(' AND '),whereArgs:args.isEmpty?null:args,orderBy:'updated DESC');
  }
  Future<void> save(Map<String,Object?> m,{int? id}) async {
    m['updated']=DateTime.now().toIso8601String();
    if(id==null){m['created']=m['updated'];await db.insert('entries',m);}
    else{await db.update('entries',m,where:'id=?',whereArgs:[id]);}
  }
  Future<void> delete(int id)=>db.delete('entries',where:'id=?',whereArgs:[id]);
  Future<String> makeBackup() async {
    final rows=await db.query('entries',orderBy:'id ASC');
    return const JsonEncoder.withIndent('  ').convert({
      'format':'COMPENDIUM_BACKUP','version':1,
      'created':DateTime.now().toIso8601String(),'entries':rows
    });
  }
  Future<int> restoreBackup(String raw) async {
    final decoded=jsonDecode(raw);
    if(decoded is! Map || decoded['format']!='COMPENDIUM_BACKUP' || decoded['entries'] is! List) {
      throw const FormatException('Das ist keine COMPENDIUM-Sicherungsdatei.');
    }
    var count=0;
    await db.transaction((txn) async {
      for(final item in decoded['entries']) {
        if(item is! Map || item['title'] is! String || item['kind'] is! String) continue;
        final row=Map<String,Object?>.from(item);
        final id=row.remove('id');
        if(id is int) {
          await txn.insert('entries',{'id':id,...row},conflictAlgorithm:ConflictAlgorithm.replace);
        } else {
          await txn.insert('entries',row,conflictAlgorithm:ConflictAlgorithm.replace);
        }
        count++;
      }
    });
    return count;
  }
}

class C {
  static const black=Color(0xFF08090B), navy=Color(0xFF111B2D),
    blue=Color(0xFF8296AE), gold=Color(0xFFC2A56B), cream=Color(0xFFE6E0D4);
}
const kinds=['Ritual','Material','Öl / Flüssigkeit','DIY / Projekt','Wissen','Import','Journal'];
const inventoryStates=['Unbekannt','Besitze ich','Möchte ich haben'];
const entryStatuses=['Gesammelt','Zu prüfen','Ausgearbeitet','Ins Grimoire übertragen','Durchgeführt','Geplant','In Arbeit','Abgeschlossen'];
const materialGroups=['Pflanzen & Kräuter','Gewürze & Samen','Blüten, Wurzeln & Rinden','Harze, Moose & Pilze','Kerzen, Wachs & Dochte','Steine, Kristalle & Mineralien','Spinnen & Spinnennetze','Insekten & Häutungen','Federn, Eier & Nester','Knochen, Zähne & Geweih','Erde, Sand & Ton','Wasser, Eis & Schnee','Asche, Kohle & Rauch','Metalle & Fundstücke','Stoffe, Fäden & Papier','Persönliche Gegenstände','Wetter & Naturphänomene','Sonstiges'];

class CompendiumApp extends StatelessWidget {
  const CompendiumApp({super.key});
  @override Widget build(BuildContext context)=>MaterialApp(
    title:'COMPENDIUM',debugShowCheckedModeBanner:false,
    theme:ThemeData(brightness:Brightness.dark,useMaterial3:true,
      scaffoldBackgroundColor:C.black,
      colorScheme:const ColorScheme.dark(primary:C.gold,secondary:C.blue,surface:C.navy),
      appBarTheme:const AppBarTheme(backgroundColor:C.black,foregroundColor:C.cream),
      cardTheme:CardThemeData(color:C.navy,elevation:0,
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16),side:BorderSide(color:C.gold.withValues(alpha:.2)))),
      inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:C.navy,
        border:OutlineInputBorder(borderRadius:BorderRadius.circular(12)))),
    home:const Shell());
}

class Shell extends StatefulWidget { const Shell({super.key}); @override State<Shell> createState()=>_ShellState(); }
class _ShellState extends State<Shell> {
  int tab=0;
  @override Widget build(BuildContext context)=>Scaffold(
    body:SafeArea(child:IndexedStack(index:tab,children:[
      const HomePage(),const CollectionPage(),const ImportPage(),const JournalPage(),const SettingsPage()])),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),
      backgroundColor:C.navy,indicatorColor:C.gold.withValues(alpha:.16),
      destinations:const[
        NavigationDestination(icon:Icon(Icons.nightlight_round),label:'Start'),
        NavigationDestination(icon:Icon(Icons.menu_book),label:'Sammlung'),
        NavigationDestination(icon:Icon(Icons.download),label:'Import'),
        NavigationDestination(icon:Icon(Icons.edit_note),label:'Journal'),
        NavigationDestination(icon:Icon(Icons.settings),label:'Mehr')]));
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const SizedBox(height:18),const Text('COMPENDIUM',style:TextStyle(fontSize:30,letterSpacing:3,color:C.gold)),
    const Text('ARCANA · NATURA · FOLKLORE',style:TextStyle(color:C.blue,letterSpacing:1.5)),
    const SizedBox(height:5),const Text('A Personal Archive of Hidden Knowledge'),
    const SizedBox(height:22),const Text('DEIN PERSÖNLICHES ARCHIV',style:TextStyle(color:C.gold,letterSpacing:1.2)),
    const SizedBox(height:12),Expanded(child:GridView.count(crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,
      children:kinds.take(5).map((k)=>Card(child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CollectionPage(filter:k))),
        child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
          Icon(k=='Material'?Icons.eco:k=='Ritual'?Icons.auto_awesome:k=='Öl / Flüssigkeit'?Icons.water_drop:k=='DIY / Projekt'?Icons.handyman:Icons.library_books,color:C.gold,size:28),
          const SizedBox(height:10),Text(k,textAlign:TextAlign.center)]))))).toList())),
    FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage())),icon:const Icon(Icons.add),label:const Text('Neuen Eintrag anlegen'))
  ]));
}

class CollectionPage extends StatefulWidget {
  final String? filter; const CollectionPage({super.key,this.filter});
  @override State<CollectionPage> createState()=>_CollectionPageState();
}
class _CollectionPageState extends State<CollectionPage>{
  late String? kind=widget.filter; final q=TextEditingController(); bool favoritesOnly=false; bool ownedOnly=false; bool wantedOnly=false; bool transferredOnly=false;
  @override void dispose(){q.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Sammlung'),actions:[IconButton(onPressed:_new,icon:const Icon(Icons.add))]),
    body:Column(children:[
      Padding(padding:const EdgeInsets.all(12),child:Column(children:[
        TextField(controller:q,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Archiv durchsuchen')),
        const SizedBox(height:8),Wrap(spacing:6,children:[
          FilterChip(label:const Text('Favoriten'),selected:favoritesOnly,onSelected:(v)=>setState(()=>favoritesOnly=v)),
          FilterChip(label:const Text('Besitze ich'),selected:ownedOnly,onSelected:(v)=>setState(()=>ownedOnly=v)),
          FilterChip(label:const Text('Wunschliste'),selected:wantedOnly,onSelected:(v)=>setState(()=>wantedOnly=v)),
          FilterChip(label:const Text('Im Grimoire'),selected:transferredOnly,onSelected:(v)=>setState(()=>transferredOnly=v)),
        ]),
        const SizedBox(height:8),DropdownButtonFormField<String?>(initialValue:kind,decoration:const InputDecoration(labelText:'Bereich'),
          items:[const DropdownMenuItem(value:null,child:Text('Alle Bereiche')),...kinds.map((k)=>DropdownMenuItem(value:k,child:Text(k)))],
          onChanged:(v)=>setState(()=>kind=v))])),
      Expanded(child:FutureBuilder(future:ArchiveDb.instance.all(kind:kind,query:q.text),builder:(context,s){
        if(!s.hasData)return const Center(child:CircularProgressIndicator());
        final filtered=s.data!.where((r)=>
          (!favoritesOnly || (r['favorite'] as int? ?? 0)==1) &&
          (!ownedOnly || r['inventory']=='Besitze ich') &&
          (!wantedOnly || r['inventory']=='Möchte ich haben') &&
          (!transferredOnly || (r['transferred'] as int? ?? 0)==1)).toList();
        if(filtered.isEmpty)return const Center(child:Text('Keine passenden Einträge gefunden.'));
        return ListView(children:filtered.map((r)=>Card(child:ListTile(title:Text(r['title'] as String),
          subtitle:Text('${r['kind']} · ${r['category']??''} · ${r['status']??'Gesammelt'}'),leading:Icon((r['favorite'] as int)==1?Icons.star:Icons.book,color:C.gold),
          onTap:()=>_edit(r),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{await ArchiveDb.instance.delete(r['id'] as int);setState((){});} )))).toList());
      }))
    ]));
  Future<void> _new()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage()));setState((){});}
  Future<void> _edit(Map<String,Object?> r)async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:r)));setState((){});}
}

class EntryPage extends StatefulWidget{
  final Map<String,Object?>? row; final String? initialKind; const EntryPage({super.key,this.row,this.initialKind});
  @override State<EntryPage> createState()=>_EntryPageState();
}
class _EntryPageState extends State<EntryPage>{
  late final title=TextEditingController(text:widget.row?['title'] as String? ?? '');
  late final category=TextEditingController(text:widget.row?['category'] as String? ?? '');
  late final body=TextEditingController(text:widget.row?['body'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late final tags=TextEditingController(text:widget.row?['tags'] as String? ?? '');
  late final sources=TextEditingController(text:widget.row?['sources'] as String? ?? '');
  late final intention=TextEditingController(text:widget.row?['intention'] as String? ?? '');
  late final materials=TextEditingController(text:widget.row?['materials'] as String? ?? '');
  late final method=TextEditingController(text:widget.row?['method'] as String? ?? '');
  late final tradition=TextEditingController(text:widget.row?['tradition'] as String? ?? '');
  late final safety=TextEditingController(text:widget.row?['safety'] as String? ?? '');
  late final quantity=TextEditingController(text:widget.row?['quantity'] as String? ?? '');
  late final storageLocation=TextEditingController(text:widget.row?['storage_location'] as String? ?? '');
  late final related=TextEditingController(text:widget.row?['related'] as String? ?? '');
  late String inventory=widget.row?['inventory'] as String? ?? 'Unbekannt';
  late String status=widget.row?['status'] as String? ?? 'Gesammelt';
  late final book=TextEditingController(text:widget.row?['book'] as String? ?? '');
  late final page=TextEditingController(text:widget.row?['page'] as String? ?? '');
  late String kind=widget.row?['kind'] as String? ?? widget.initialKind ?? 'Wissen';
  late bool favorite=(widget.row?['favorite'] as int? ?? 0)==1;
  late bool transferred=(widget.row?['transferred'] as int? ??0)==1;
  @override void dispose(){for(final c in [title,category,body,notes,tags,sources,intention,materials,method,tradition,safety,quantity,storageLocation,related,book,page]){c.dispose();}super.dispose();}
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(top:12),child:TextField(controller:c,minLines:lines,maxLines:lines==1?2:lines,decoration:InputDecoration(labelText:label)));
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.row==null?'Neuer Eintrag':'Eintrag bearbeiten')),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      DropdownButtonFormField<String>(initialValue:kind,decoration:const InputDecoration(labelText:'Eintragstyp'),items:kinds.map((k)=>DropdownMenuItem(value:k,child:Text(k))).toList(),onChanged:(v)=>setState(()=>kind=v??kind)),
      field(title,'Titel *'),
      if(kind=='Material') ...[
        DropdownButtonFormField<String>(initialValue:materialGroups.contains(category.text)?category.text:null,
          decoration:const InputDecoration(labelText:'Materialgruppe'),
          items:materialGroups.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
          onChanged:(v)=>setState(()=>category.text=v??category.text)),
        field(category,'Eigene Kategorie / genauer Typ'),
      ] else field(category,'Kategorie / Unterkategorie'),
      field(intention,'Absicht / Thema'),
      field(body,'Bedeutung / Beschreibung / Überlieferung',lines:5),
      field(materials,'Materialien / Zutaten / Mengen',lines:4),
      field(method,'Anleitung / Herstellung / Ablauf',lines:5),
      field(tradition,'Herkunft / Tradition / historische Einordnung',lines:4),
      field(safety,'Hinweise zu Sicherheit / Rechtlichem',lines:3),
      field(quantity,'Menge / Vorrat'),
      field(storageLocation,'Aufbewahrungsort'),
      field(related,'Verknüpfte Einträge (Titel oder Stichwörter)'),
      field(notes,'Eigene Notizen / persönliche Bedeutung',lines:4),
      field(tags,'Tags (mit Komma trennen)'),field(sources,'Quellen / Links',lines:3),
      DropdownButtonFormField<String>(initialValue:inventory,decoration:const InputDecoration(labelText:'Materialbestand'),
        items:inventoryStates.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
        onChanged:(v)=>setState(()=>inventory=v??inventory)),
      DropdownButtonFormField<String>(initialValue:status,decoration:const InputDecoration(labelText:'Bearbeitungsstatus'),
        items:entryStatuses.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
        onChanged:(v)=>setState(()=>status=v??status)),
      SwitchListTile(title:const Text('Favorit'),value:favorite,onChanged:(v)=>setState(()=>favorite=v)),
      SwitchListTile(title:const Text('Ins physische Grimoire übertragen'),value:transferred,onChanged:(v)=>setState(()=>transferred=v)),
      if(transferred)...[field(book,'Welches Buch?'),field(page,'Seite')],
      const SizedBox(height:16),FilledButton.icon(onPressed:_save,icon:const Icon(Icons.save),label:const Text('Speichern'))]));
  Future<void> _save()async{
    if(title.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel eingeben.')));return;}
    await ArchiveDb.instance.save({'title':title.text.trim(),'kind':kind,'category':category.text,'body':body.text,'notes':notes.text,'tags':tags.text,'sources':sources.text,'intention':intention.text,'materials':materials.text,'method':method.text,'tradition':tradition.text,'safety':safety.text,'quantity':quantity.text,'storage_location':storageLocation.text,'related':related.text,'inventory':inventory,'status':transferred?'Ins Grimoire übertragen':status,'favorite':favorite?1:0,'transferred':transferred?1:0,'book':book.text,'page':page.text},id:widget.row?['id'] as int?);
    if(mounted)Navigator.pop(context);
  }
}

class ImportPage extends StatefulWidget{const ImportPage({super.key});@override State<ImportPage> createState()=>_ImportPageState();}
class _ImportPageState extends State<ImportPage>{
  final title=TextEditingController(),source=TextEditingController(),original=TextEditingController();
  @override void dispose(){title.dispose();source.dispose();original.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Magischer Import')),body:ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Originaltexte und Transkripte bleiben in deinem Archiv erhalten.',style:TextStyle(color:C.blue)),
    const SizedBox(height:12),TextField(controller:title,decoration:const InputDecoration(labelText:'Titel')),
    const SizedBox(height:12),TextField(controller:source,decoration:const InputDecoration(labelText:'Quelle / Link')),
    const SizedBox(height:12),TextField(controller:original,minLines:10,maxLines:18,decoration:const InputDecoration(labelText:'Originaltext / Transkript')),
    const SizedBox(height:14),FilledButton.icon(onPressed:()async{await ArchiveDb.instance.save({'title':title.text.trim().isEmpty?'Import':title.text.trim(),'kind':'Import','category':'','body':original.text,'notes':'','tags':'','sources':source.text,'favorite':0,'transferred':0,'book':'','page':''});title.clear();source.clear();original.clear();if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Import gespeichert.')));},icon:const Icon(Icons.save),label:const Text('Lokal speichern'))]));
}

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});
  @override State<JournalPage> createState()=>_JournalPageState();
}
class _JournalPageState extends State<JournalPage> {
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Journal'),actions:[
      IconButton(onPressed:_new,icon:const Icon(Icons.add))
    ]),
    body:FutureBuilder(future:ArchiveDb.instance.all(kind:'Journal'),builder:(context,s){
      if(!s.hasData)return const Center(child:CircularProgressIndicator());
      final rows=s.data!;
      if (rows.isEmpty) {
        return Center(child: Padding(padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.edit_note, color: C.gold, size: 42),
            const SizedBox(height: 12),
            const Text('Dein Journal ist noch leer.'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _new,
              icon: const Icon(Icons.add),
              label: const Text('Ersten Eintrag schreiben'),
            ),
          ]),
        ));
      }
      return ListView(padding:const EdgeInsets.all(12),children:rows.map((r)=>Card(child:ListTile(
        leading:const Icon(Icons.bookmark_border,color:C.gold),
        title:Text(r['title'] as String),
        subtitle:Text((r['body'] as String? ?? '').replaceAll('\\n',' '),maxLines:2,overflow:TextOverflow.ellipsis),
        onTap:()=>_edit(r),
        trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{
          await ArchiveDb.instance.delete(r['id'] as int);setState((){});
        })
      ))).toList());
    })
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
      await file.writeAsString(await ArchiveDb.instance.makeBackup());
      await Share.shareXFiles([XFile(file.path)],text:'COMPENDIUM Datensicherung');
      if(mounted)setState(()=>message='Sicherungsdatei wurde erstellt.');
    } catch(e) { if(mounted)setState(()=>message='Sicherung fehlgeschlagen: $e'); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  Future<void> restore() async {
    final result=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json']);
    if(result==null || result.files.single.path==null)return;
    setState(()=>busy=true);
    try {
      final raw=await File(result.files.single.path!).readAsString();
      final count=await ArchiveDb.instance.restoreBackup(raw);
      if(mounted)setState(()=>message='$count Einträge wurden wiederhergestellt bzw. ergänzt.');
    } catch(e) { if(mounted)setState(()=>message='Wiederherstellung fehlgeschlagen: $e'); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Einstellungen')),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      const ListTile(leading:Icon(Icons.palette,color:C.gold),title:Text('COMPENDIUM Design'),subtitle:Text('Schwarz · Mitternachtsblau · Taubenblau · Antikgold · Creme')),
      const ListTile(leading:Icon(Icons.storage,color:C.gold),title:Text('Speicherung'),subtitle:Text('Lokal auf diesem Gerät · Offline nutzbar')),
      const Divider(),
      const Text('DATENSICHERUNG',style:TextStyle(color:C.gold,letterSpacing:1.4)),
      const SizedBox(height:8),
      const Text('Exportiere deine Sammlung als JSON-Datei. Du kannst sie später auf diesem oder einem anderen Gerät wiederherstellen. Die Wiederherstellung ergänzt bzw. aktualisiert Einträge anhand ihrer IDs.'),
      const SizedBox(height:12),
      FilledButton.icon(onPressed:busy?null:backup,icon:const Icon(Icons.ios_share),label:const Text('Backup erstellen und teilen')),
      OutlinedButton.icon(onPressed:busy?null:restore,icon:const Icon(Icons.settings_backup_restore),label:const Text('Backup wiederherstellen')),
      if(busy)const Padding(padding:EdgeInsets.all(12),child:Center(child:CircularProgressIndicator())),
      if(message.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(message,style:const TextStyle(color:C.blue))),
      const Divider(),
      const ListTile(leading:Icon(Icons.travel_explore,color:C.gold),title:Text('Recherche'),subtitle:Text('Noch nicht implementiert. Quellen und Bedeutungen werden nicht automatisch erfunden.')),
    ])
  );
}
