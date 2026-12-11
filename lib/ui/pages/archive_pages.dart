part of '../../main.dart';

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
  Uri? _webUri(Object? raw){
    if(raw is! String||raw.trim().isEmpty)return null;
    final uri=Uri.tryParse(raw.trim());
    if(uri==null||!uri.hasAuthority||uri.host.isEmpty||!['http','https'].contains(uri.scheme.toLowerCase())||uri.userInfo.isNotEmpty)return null;
    return uri;
  }
  Future<void> _openSourceUrl(String raw)async{
    final uri=_webUri(raw);
    if(uri==null)return;
    try{
      final opened=await launchUrl(uri,mode:LaunchMode.externalApplication);
      if(!opened&&mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Der Link konnte nicht geöffnet werden.')));
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Der Link konnte nicht geöffnet werden.')));
    }
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Quellen & Überlieferungen'),actions:[IconButton(onPressed:()=>openEditor(),icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
      Container(margin:const EdgeInsets.fromLTRB(14,14,14,10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.55))),child:Row(children:[Icon(Icons.library_books,color:C.paleGold,size:30),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('QUELLEN · TRADITIONEN',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),Text('Bücher, Webseiten, Videos und überlieferte Fundstücke bewahren.',style:TextStyle(color:C.blue,fontSize:11))]))])),
      Padding(padding:const EdgeInsets.fromLTRB(14,0,14,10),child:TextField(controller:search,onChanged:(_)=>reload(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Quellen durchsuchen ...'))),
      Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final rows=snapshot.data!;
        if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.auto_stories,color:C.gold,size:44),const SizedBox(height:12),Text(search.text.isEmpty?'Dein Quellenarchiv ist noch leer':'Keine Quellen gefunden',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),const SizedBox(height:7),Text('Lege Bücher, Webseiten, Videos, Transkripte oder mündliche Überlieferungen an.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),const SizedBox(height:14),FilledButton.icon(onPressed:()=>openEditor(),icon:const Icon(Icons.add),label:const Text('Erste Quelle anlegen'))])));
        return ListView.builder(padding:const EdgeInsets.fromLTRB(14,3,14,20),itemCount:rows.length,itemBuilder:(context,index){final row=rows[index];final meta=[row['source_type'],row['author'],row['year'],row['tradition']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · ');return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),child:ListTile(leading:Icon(Icons.menu_book,color:C.paleGold),title:Text(row['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:17)),subtitle:Text(meta.isEmpty?'Quelle ohne weitere Angaben':meta,style:TextStyle(color:C.blue,fontSize:11)),onTap:()=>openEditor(row),trailing:Row(mainAxisSize:MainAxisSize.min,children:[if(_webUri(row['url'])!=null)IconButton(tooltip:'Webseite öffnen',onPressed:()=>_openSourceUrl(row['url'] as String),icon:Icon(Icons.open_in_new,color:C.blue)),Icon(Icons.edit_outlined,color:C.muted)])));});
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
    appBar:AppBar(title:Text(tr('settings_title'))),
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
        settingPanel(tr('appearance_title'),tr('appearance_subtitle'),Icons.palette,[
          DropdownButtonFormField<String>(
            value:compendiumLanguage.value,
            decoration:InputDecoration(labelText:tr('language_label')),
            items:[DropdownMenuItem(value:'de',child:Text(tr('language_german'))),DropdownMenuItem(value:'en',child:Text(tr('language_english')))],
            onChanged:(value) async {
              if(value==null)return;
              await ArchiveSettingsRepository.instance.setSetting('app_language',value);
              compendiumLanguage.value=value;
            },
          ),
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
