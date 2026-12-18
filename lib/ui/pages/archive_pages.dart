part of '../../main.dart';

const recipeTypes=['Öle','Salze','Räuchermischungen','Spelljars','Ritual-Rezept'];
class RecipePage extends StatefulWidget{const RecipePage({super.key});@override State<RecipePage> createState()=>_RecipePageState();}
class _RecipePageState extends State<RecipePage>{
  final search=TextEditingController();String? selectedType;
  late Future<List<Map<String,Object?>>> future=RecipeRepository.instance.recipes();
  void reload()=>setState(()=>future=RecipeRepository.instance.recipes(type:selectedType,query:search.text));
  void selectRecipeType(String? value){
    FocusManager.instance.primaryFocus?.unfocus();
    setState((){
      selectedType=value;
      future=RecipeRepository.instance.recipes(type:value,query:search.text);
    });
  }
  Future<void> open([Map<String,Object?>? row])async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>row==null?const RecipeEditorPage():RecipeDetailPage(recipe:row)));reload();}
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(tr('recipe_plural')),actions:[IconButton(onPressed:()=>open(),icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
      const IllustratedPageHeader(asset:'assets/illustrations/categories/recipes.png',title:'Rezepte & Öle',subtitle:'Öle · Salze · Räucherwerk · Mischungen und Anwendungen'),
      Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:ArchiveSearchField(controller:search,hintText:tr('search_recipes'),onChanged:(_)=>reload())),
      SizedBox(
        height:56,
        child:SingleChildScrollView(
          scrollDirection:Axis.horizontal,
          physics:const BouncingScrollPhysics(),
          padding:const EdgeInsets.symmetric(horizontal:14,vertical:5),
          child:Row(children:[
            Padding(padding:const EdgeInsets.only(right:8),child:ActionChip(
              avatar:selectedType==null?Icon(Icons.check_circle,size:16,color:C.black):Icon(Icons.circle_outlined,size:16,color:C.gold),
              label:Text(tr('all')),
              backgroundColor:selectedType==null?C.gold:C.cardDeep,
              side:BorderSide(color:C.gold,width:selectedType==null?1.4:0.8),
              labelStyle:TextStyle(color:selectedType==null?C.black:C.paleGold,fontWeight:FontWeight.w600),
              onPressed:()=>selectRecipeType(null),
            )),
            ...recipeTypes.map((t)=>Padding(padding:const EdgeInsets.only(right:8),child:ActionChip(
              avatar:selectedType==t?Icon(Icons.check_circle,size:16,color:C.black):Icon(Icons.circle_outlined,size:16,color:C.gold),
              label:Text(t),
              backgroundColor:selectedType==t?C.gold:C.cardDeep,
              side:BorderSide(color:C.gold,width:selectedType==t?1.4:0.8),
              labelStyle:TextStyle(color:selectedType==t?C.black:C.paleGold,fontWeight:FontWeight.w600),
              onPressed:()=>selectRecipeType(selectedType==t?null:t),
            ))),
          ]),
        ),
      ),
      Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());final rows=snapshot.data!;if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.receipt_long,color:C.gold,size:46),const SizedBox(height:12),Text(tr('empty_recipes'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),const SizedBox(height:7),Text(tr('create_mixes'),textAlign:TextAlign.center,style:TextStyle(color:C.blue)),const SizedBox(height:14),FilledButton.icon(onPressed:()=>open(),icon:Icon(Icons.add),label:Text(tr('first_recipe')))])));return ListView(padding:const EdgeInsets.fromLTRB(14,14,14,88),children:rows.map((r)=>Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),child:ListTile(leading:Icon(Icons.auto_awesome,color:C.paleGold),title:Text(r['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18)),subtitle:Text('${r['recipe_type']} · ${(r['purpose'] as String? ?? '').trim()}',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),trailing:Icon(Icons.chevron_right,color:C.gold),onTap:()=>open(r)))).toList());}))
    ])),floatingActionButton:FloatingActionButton.extended(onPressed:()=>open(),backgroundColor:C.gold,foregroundColor:C.black,icon:Icon(Icons.add),label:const Text('Rezept')));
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
    appBar:AppBar(title:Text(tr('sources_archive')),actions:[IconButton(onPressed:()=>openEditor(),icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
      Container(margin:const EdgeInsets.fromLTRB(14,14,14,10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.55))),child:Row(children:[Icon(Icons.library_books,color:C.paleGold,size:30),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(tr('sources_heading'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),Text('Bücher, Webseiten, Videos und überlieferte Fundstücke bewahren.',style:TextStyle(color:C.blue,fontSize:11))]))])),
      Padding(padding:const EdgeInsets.fromLTRB(14,0,14,10),child:ArchiveSearchField(controller:search,hintText:'Quellen durchsuchen ...',onChanged:(_)=>reload())),
      Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final rows=snapshot.data!;
        if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.auto_stories,color:C.gold,size:44),const SizedBox(height:12),Text(search.text.isEmpty?tr('empty_sources'):'Keine Quellen gefunden',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),const SizedBox(height:7),Text('Lege Bücher, Webseiten, Videos, Transkripte oder mündliche Überlieferungen an.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),const SizedBox(height:14),FilledButton.icon(onPressed:()=>openEditor(),icon:Icon(Icons.add),label:Text(tr('first_source')))])));
        return ListView.builder(padding:const EdgeInsets.fromLTRB(14,3,14,20),itemCount:rows.length,itemBuilder:(context,index){final row=rows[index];final meta=[row['source_type'],row['author'],row['year'],row['tradition']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · ');return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),child:ListTile(leading:Icon(Icons.menu_book,color:C.paleGold),title:Text(row['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:17)),subtitle:Text(meta.isEmpty?'Quelle ohne weitere Angaben':meta,style:TextStyle(color:C.blue,fontSize:11)),onTap:()=>openEditor(row),trailing:Row(mainAxisSize:MainAxisSize.min,children:[if(_webUri(row['url'])!=null)IconButton(tooltip:'Webseite öffnen',onPressed:()=>_openSourceUrl(row['url'] as String),icon:Icon(Icons.open_in_new,color:C.blue)),Icon(Icons.edit_outlined,color:C.muted)])));});
      }))
    ])),
    floatingActionButton:FloatingActionButton(onPressed:()=>openEditor(),backgroundColor:C.gold,foregroundColor:C.black,child:Icon(Icons.add)));
}


class JournalPage extends StatefulWidget {
  const JournalPage({super.key});
  @override State<JournalPage> createState()=>_JournalPageState();
}
class _JournalPageState extends State<JournalPage> {
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(tr('magical_journal')),actions:[
      IconButton(onPressed:_new,icon:Icon(Icons.add))
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder(future:EntryRepository.instance.all(kind:'Journal'),builder:(context,s){
        if(!s.hasData)return Center(child:CircularProgressIndicator());
        final rows=s.data!;
        if (rows.isEmpty) {
          return Column(
            children: [
              const IllustratedPageHeader(
                asset: 'assets/illustrations/categories/journal.png',
                title: 'Magisches Journal',
                subtitle: 'Gedanken · Erlebnisse · Beobachtungen und deine Chronik',
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(25),
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          colors: [C.gradientStart, C.cardDeep],
                        ),
                        border: Border.all(
                          color: C.gold.withValues(alpha: .55),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_note, color: C.paleGold, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            tr('empty_journal'),
                            style: TextStyle(
                              color: C.paleGold,
                              fontFamily: C.headingFont,
                              fontStyle: FontStyle.italic,
                              shadows: C.headingGlow,
                              fontSize: 21,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            tr('journal_intro'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: C.blue),
                          ),
                          const SizedBox(height: 15),
                          FilledButton.icon(
                            onPressed: _new,
                            icon: const Icon(Icons.add),
                            label: Text(tr('first_journal')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return ListView(padding:EdgeInsets.fromLTRB(0,0,0,24),children:[
          const IllustratedPageHeader(asset:'assets/illustrations/categories/journal.png',title:'Magisches Journal',subtitle:'Gedanken · Erlebnisse · Beobachtungen und deine Chronik'),
          Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:Container(padding:EdgeInsets.all(15),margin:const EdgeInsets.only(bottom:13),
            decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
              gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
              border:Border.all(color:C.gold.withValues(alpha:.55))),
            child:Row(children:[
              Icon(Icons.nightlight_round,color:C.paleGold,size:27),SizedBox(width:11),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Deine Chronik',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),
                Text('Gedanken und Erlebnisse, die du bewahren möchtest',style:TextStyle(color:C.blue,fontSize:11)),
              ])),Text('✧  ☾',style:TextStyle(color:C.gold,fontSize:16)),
            ]))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: rows.map((r) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(colors: [C.cardStart, C.cardEnd]),
                    border: Border.all(color: C.gold.withValues(alpha: .42)),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    leading: Icon(Icons.bookmark_border, color: C.paleGold, size: 25),
                    title: Text(
                      r['title'] as String,
                      style: TextStyle(color: C.paleGold, fontFamily: C.headingFont, fontStyle: FontStyle.italic, shadows: C.headingGlow, fontSize: 17),
                    ),
                    subtitle: Text(
                      (r['body'] as String? ?? '').replaceAll('\\n', ' '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: C.blue, fontSize: 12),
                    ),
                    onTap: () => _edit(r),
                    trailing: IconButton(
                      icon: Icon(Icons.delete_outline, color: C.muted),
                      onPressed: () async {
                        final confirmed = await confirmPermanentDelete(
                          context,
                          title: 'Journaleintrag löschen?',
                          message: '„${r['title']}“ wird dauerhaft aus deinem Journal gelöscht.',
                        );
                        if (!confirmed || !mounted) return;
                        await EntryRepository.instance.delete(r['id'] as int);
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ]);
      })),
  );
  Future<void> _new()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage(initialKind:'Journal')));setState((){});CompendiumWidgetService.instance.refresh();}
  Future<void> _edit(Map<String,Object?> row)async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));setState((){});CompendiumWidgetService.instance.refresh();}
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
      final date=DateTime.now();
      final stamp='${date.year.toString().padLeft(4,'0')}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}';
      final fileName='Compendium_Backup_$stamp.json';
      final raw=await ArchiveSettingsRepository.instance.makeBackup();
      final bytes=Uint8List.fromList(utf8.encode(raw));
      final savedPath=await FilePicker.platform.saveFile(
        dialogTitle:'COMPENDIUM-Backup speichern',
        fileName:fileName,
        initialDirectory:'/storage/emulated/0/Download',
        type:FileType.custom,
        allowedExtensions:['json'],
        bytes:bytes,
      );
      if(savedPath==null){
        if(mounted)setState(()=>message='Speichern abgebrochen. Es wurde keine Datei abgelegt.');
        return;
      }
      final temp=await getTemporaryDirectory();
      final shareFile=File('${temp.path}/$fileName');
      await shareFile.writeAsBytes(bytes,flush:true);
      if(mounted)setState(()=>message='Backup gespeichert: $savedPath. Der Teilen-Dialog wird geöffnet.');
      await Share.shareXFiles([XFile(shareFile.path,mimeType:'application/json',name:fileName)],text:'COMPENDIUM Datensicherung');
    } catch(e) { if(mounted)setState(()=>message='Sicherung fehlgeschlagen: $e'); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  Future<void> restore() async {
    final result=await FilePicker.platform.pickFiles(
      type:FileType.custom,allowedExtensions:['json'],withData:true,
      dialogTitle:'COMPENDIUM-Backup aus Downloads auswählen',
    );
    if(result==null || result.files.isEmpty || !mounted)return;
    final selected=result.files.single;
    final fileName=selected.name;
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
      final raw=selected.bytes!=null
        ? utf8.decode(selected.bytes!,allowMalformed:false)
        : selected.path!=null
          ? await File(selected.path!).readAsString()
          : throw const FormatException('Die ausgewählte Datei konnte nicht gelesen werden.');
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
  @override Widget build(BuildContext context)=>ValueListenableBuilder<bool>(
    valueListenable:compendiumDarkMode,
    builder:(context,isDark,_)=>Scaffold(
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
            initialValue:compendiumLanguage.value,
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
            title:Text(tr(compendiumDarkMode.value ? 'dark_mode' : 'light_mode')),
            subtitle:Text(tr(compendiumDarkMode.value ? 'dark_palette' : 'light_palette')),
            value:compendiumDarkMode.value,
            activeThumbColor:C.gold,
            onChanged:(value) async {
              await ArchiveSettingsRepository.instance.saveDarkMode(value);
              compendiumDarkMode.value=value;
            },
          ),
          Text(tr('appearance_help'),
            style:TextStyle(color:C.cream,fontSize:12,height:1.4)),
        ]),
        settingPanel(tr('storage_title'),tr('storage_subtitle'),Icons.storage,[
          ListTile(contentPadding:EdgeInsets.zero,title:Text(tr('local_storage')),
            subtitle:Text(tr('offline_private'))),
        ]),
        settingPanel(tr('backup_title'),tr('backup_subtitle'),Icons.auto_stories,[
          Text(tr('backup_explain'),
            style:TextStyle(color:C.cream,fontSize:13,height:1.45)),
          const SizedBox(height:12),
          SizedBox(width:double.infinity,child:FilledButton.icon(
            onPressed:busy?null:backup,icon:Icon(Icons.ios_share),label:Text(tr('backup_export')))),
          SizedBox(width:double.infinity,child:OutlinedButton.icon(
            onPressed:busy?null:restore,icon:Icon(Icons.settings_backup_restore),label:Text(tr('backup_restore')))),
          if(busy)Padding(padding:EdgeInsets.all(12),child:Center(child:CircularProgressIndicator())),
          if(message.isNotEmpty)Padding(padding:EdgeInsets.only(top:10),
            child:Text(message,style:TextStyle(color:C.blue))),
        ]),
        settingPanel(tr('research_title'),tr('research_subtitle'),Icons.travel_explore,[
          Text(tr('research_explain'),
            style:TextStyle(color:C.cream,fontSize:13,height:1.45)),
        ]),
        Center(child:Text(tr('about_line'),
          style:TextStyle(color:C.gold,fontSize:10,letterSpacing:1.5))),
      ])),
  ));
}
