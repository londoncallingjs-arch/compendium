part of '../../main.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key,this.initialQuery=''});
  final String initialQuery;
  @override State<LibraryPage> createState()=>_LibraryPageState();
}
class _LibraryPageState extends State<LibraryPage> {
  final query=TextEditingController();
  String mode='both',topic='Folklore & Überlieferungen';
  bool searching=false,importing=false;
  List<Map<String,Object?>> books=[],localHits=[],archiveHits=[],recipeHits=[],sourceHits=[],projectHits=[];
  List<Map<String,String>> webHits=[];
  String error='';
  @override void initState(){super.initState();query.text=widget.initialQuery;_loadBooks();if(widget.initialQuery.trim().isNotEmpty){WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)_search();});}}
  @override void dispose(){query.dispose();super.dispose();}
  Future<void> _loadBooks()async{final rows=await LibraryRepository.instance.books();if(mounted)setState(()=>books=rows);}
  Future<Map<String,String>?> _bookDetails(String suggested)async{
    final title=TextEditingController(text:p.basenameWithoutExtension(suggested)),author=TextEditingController();
    final result=await showDialog<Map<String,String>>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Buchdaten'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:title,decoration:const InputDecoration(labelText:'Buchtitel')),TextField(controller:author,decoration:const InputDecoration(labelText:'Autor:in'))]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,{'title':title.text,'author':author.text}),child:const Text('Indexieren'))]));
    title.dispose();author.dispose();return result;
  }
  Future<void> _addBook()async{
    final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['pdf','epub','txt'],allowMultiple:true,withData:false);
    if(picked==null)return;
    setState(()=>importing=true);
    var imported=0,failed=0;
    final failures=<String>[];
    try{
      for(final file in picked.files){
        final path=file.path;
        if(path==null){failed++;continue;}
        try{
          final details=await _bookDetails(file.name);
          if(details==null)continue;
          await LibraryRepository.instance.importBook(path,title:details['title']??'',author:details['author']??'');
          imported++;
        }catch(e){
          failed++;
          if(failures.length<4)failures.add('${file.name}: $e');
        }
      }
      await _loadBooks();
      if(mounted){
        final detail=failures.isEmpty?'':'\nNicht importiert:\n${failures.join('\n')}';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$imported Buch/Bücher übernommen, $failed fehlgeschlagen.$detail')));
      }
    }finally{if(mounted)setState(()=>importing=false);}
  }
    Future<void> _relinkBook(Map<String,Object?> book)async{
    final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['pdf','epub','txt'],allowMultiple:false,withData:false);
    if(picked==null||picked.files.isEmpty)return;
    final path=picked.files.single.path;
    if(path==null){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Die ausgewählte Datei konnte nicht geöffnet werden.')));
      return;
    }
    setState(()=>importing=true);
    try{
      await LibraryRepository.instance.importBook(
        path,
        title:(book['title']??'').toString(),
        author:(book['author']??'').toString(),
        existingBookId:book['id'] as int,
      );
      await _loadBooks();
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Buchdatei wurde dauerhaft verknüpft und neu indexiert.')));
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Verknüpfen fehlgeschlagen: $e')));
    }finally{
      if(mounted)setState(()=>importing=false);
    }
  }
  Future<void> _addFolder()async{
    final folder=await FilePicker.platform.getDirectoryPath(dialogTitle:'Ordner mit Grimoire-Büchern auswählen');
    if(folder==null)return;
    setState(()=>importing=true);
    var imported=0,failed=0;
    final failures=<String>[];
    try{
      final root=Directory(folder);
      if(!await root.exists())throw StateError('Der ausgewählte Ordner ist nicht direkt lesbar. Bitte wähle die Buchdateien über „Dateien hinzufügen“ aus.');
      await for(final entity in root.list(recursive:true,followLinks:false)){
        if(entity is! File)continue;
        final ext=p.extension(entity.path).toLowerCase();
        if(!['.pdf','.epub','.txt'].contains(ext))continue;
        try{
          await LibraryRepository.instance.importBook(entity.path);
          imported++;
        }catch(e){
          failed++;
          if(failures.length<4)failures.add('${p.basename(entity.path)}: $e');
        }
      }
      await _loadBooks();
      if(mounted){
        final detail=failures.isEmpty?'':'\nNicht importiert:\n${failures.join('\n')}';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$imported Buch/Bücher übernommen, $failed fehlgeschlagen.$detail')));
      }
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Ordner konnte nicht gelesen werden: $e')));}
    finally{if(mounted)setState(()=>importing=false);}
  }
    Future<void> _search()async{
    final term=query.text.trim();
    if(term.isEmpty&&mode=='local'){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Für die eBook-Suche bitte einen Begriff eingeben.')));
      return;
    }
    setState((){searching=true;error='';localHits=[];archiveHits=[];recipeHits=[];sourceHits=[];projectHits=[];webHits=[];});
    var localError='';
    var webError='';
    final jobs=<Future<void>>[];
    if(mode!='web'){
      jobs.add(LibraryRepository.instance.searchBooks(term).then((hits){localHits=hits;})
        .catchError((Object e){localError=e.toString();}));
    }
    // The Compendium archive is always searched, even when "Nur Internet"
    // is selected. The selector controls books/web, not the user's own archive.
    if(term.isNotEmpty){
      jobs.add(EntryRepository.instance.all(query:term).then((hits){archiveHits=hits;}).catchError((Object e){localError='$localError\\nArchiv: $e';}));
      jobs.add(RecipeRepository.instance.recipes(query:term).then((hits){recipeHits=hits;}).catchError((Object e){localError='$localError\\nRezepte: $e';}));
      jobs.add(SourceRepository.instance.sources(query:term).then((hits){sourceHits=hits;}).catchError((Object e){localError='$localError\\nQuellen: $e';}));
      jobs.add(DiyProjectRepository.instance.projects(query:term).then((hits){projectHits=hits;}).catchError((Object e){localError='$localError\\nDIY: $e';}));
    }
    if(mode!='local'){
      jobs.add(ResearchService.search(topic:topic,term:term,language:compendiumLanguage.value=='en'?'English':'Deutsch')
        .then((hits){webHits=hits;})
        .catchError((Object e){webError=e.toString();}));
    }
    await Future.wait(jobs);
    final problems=<String>[];
    if(localError.isNotEmpty)problems.add('eBook-Suche: $localError');
    if(webError.isNotEmpty)problems.add('Internet-Suche: $webError');
    error=problems.join('\n');
    if(mounted)setState(()=>searching=false);
  }
  Future<void> _saveLocal(Map<String,Object?> hit)async{
    await LibraryRepository.instance.saveBookHit(hit);
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Buchfund als Quelle im Quellenarchiv gespeichert.')));
  }
  Future<void> _saveWebToRecipe(Map<String,String> hit)async{
    final recipes=await RecipeRepository.instance.recipes();
    if(!mounted)return;
    final id=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Internet-Quelle einem Ritual zuordnen'),content:SizedBox(width:360,child:ListView(shrinkWrap:true,children:recipes.map((r)=>ListTile(title:Text(r['title'] as String),onTap:()=>Navigator.pop(ctx,r['id'] as int))).toList())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen'))]));
    if(id==null)return;
    final url=hit['url']??'';
    final existing=await SourceRepository.instance.sourcesByUrl(url);
    final targets=[{'target_type':'recipe','target_id':id}];
    if(existing.isEmpty){
      await SourceRepository.instance.saveSource({'title':hit['title']??'Webfund','source_type':'Internet-Recherche','url':url,'tradition':hit['profile_label']??topic,'locator':hit['search_engine']??'Recherche','notes':'Vertrauens-Einstufung: ${hit['confidence']??'limited'} · Evidenz: ${hit['evidence_type']??'unclassified'} · Sicherheitsmarker: ${hit['safety_flags']??'keine'} · ${hit['snippet']??''}','original_text':hit['snippet']??''},targets:targets);
    }else{
      final sourceId=existing.first['id'] as int;
      final current=await SourceRepository.instance.sourcesForTarget('recipe',id);
      if(!current.any((s)=>s['id']==sourceId)){
        final links=await SourceRepository.instance.sourcesForTarget('recipe',id);
        await ArchiveDb.instance.setSourcesForTarget('recipe',id,[...links.map((s)=>s['id'] as int),sourceId]);
      }
    }
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Internet-Quelle am Ritual gespeichert.')));
  }
  Future<void> _saveWeb(Map<String,String> hit)async{
    final url=hit['url']??'';
    final existing=await SourceRepository.instance.sourcesByUrl(url);
    if(existing.isEmpty){
      await SourceRepository.instance.saveSource({'title':hit['title']??'Webfund','source_type':'Internet-Recherche','url':url,'tradition':topic,'locator':hit['profile_label']??'Recherche','notes':'Vertrauens-Einstufung: ${hit['confidence']??'limited'} · Evidenz: ${hit['evidence_type']??'unclassified'} · Sicherheitsmarker: ${hit['safety_flags']??'keine'} · ${hit['snippet']??''}','original_text':hit['snippet']??''});
    }
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Internetfund mit URL und Recherche-Einstufung gespeichert.')));
  }
  Future<void> _saveToRecipe(Map<String,Object?> hit)async{
    final recipes=await RecipeRepository.instance.recipes();
    if(!mounted)return;
    final id=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Quelle einem Rezept zuordnen'),content:SizedBox(width:360,child:ListView(shrinkWrap:true,children:recipes.map((r)=>ListTile(title:Text(r['title'] as String),onTap:()=>Navigator.pop(ctx,r['id'] as int))).toList())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen'))]));
    if(id!=null){await LibraryRepository.instance.saveBookHit(hit,targetType:'recipe',targetId:id);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Buchfund als Rezeptquelle verknüpft.')));}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Bibliothek & Recherche'),actions:[PopupMenuButton<String>(tooltip:'Bibliothek verwalten',icon:const Icon(Icons.more_horiz),onSelected:(value){if(value=='files')_addBook();if(value=='folder')_addFolder();},itemBuilder:(_)=>const [PopupMenuItem(value:'files',child:ListTile(leading:Icon(Icons.library_add),title:Text('Dateien hinzufügen'))),PopupMenuItem(value:'folder',child:ListTile(leading:Icon(Icons.folder_open),title:Text('Ordner verbinden')))])]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
      const IllustratedPageHeader(asset:'assets/illustrations/categories/physical_grimoire.png',title:'Bibliothek & Recherche',subtitle:'Bücher · Quellen · Internetfunde und dein privates Wissensarchiv'),
      Text('Deine lokale Bibliothek',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
      Text('PDF, EPUB und TXT werden in deiner privaten App-Bibliothek dauerhaft abgelegt und durchsuchbar gemacht. Du kannst sie hier jederzeit öffnen.',style:TextStyle(color:C.blue,fontSize:12)),
      const SizedBox(height:8),
      Row(children:[Expanded(child:OutlinedButton.icon(onPressed:importing?null:_addBook,icon:const Icon(Icons.library_add),label:const Text('Dateien hinzufügen'))),const SizedBox(width:8),Expanded(child:OutlinedButton.icon(onPressed:importing?null:_addFolder,icon:const Icon(Icons.folder_open),label:const Text('Ordner verbinden')))]),
      Padding(padding:const EdgeInsets.only(top:6,bottom:10),child:Text('Kostenlose Offline-Übersetzung · ohne Konto und ohne API-Schlüssel',style:TextStyle(color:C.blue,fontSize:12))),
      Text('Kombinierte Recherche',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:21)),
      ArchiveSearchField(controller:query,hintText:'Ritual, Kraut, Fluch oder Thema',onSubmitted:(_)=>_search()),
      const SizedBox(height:9),
      SegmentedButton<String>(segments:const [ButtonSegment(value:'local',label:Text('Nur lokal')),ButtonSegment(value:'web',label:Text('Nur Internet')),ButtonSegment(value:'both',label:Text('Beides'))],selected:{mode},onSelectionChanged:(v)=>setState(()=>mode=v.first)),
      if(mode!='local')Padding(padding:const EdgeInsets.only(top:5,bottom:3),child:Text('Die Internetsuche durchsucht automatisch alle passenden Bereiche: Pflanzen, Kräuter, Steine, Harze, Öle, Fundstoffe, Tiermaterialien sowie Zauber, Flüche, Bann- und Schutzzauber, Spell Jars, Folklore und moderne Praxis.',style:TextStyle(color:C.blue,fontSize:12,height:1.35))),
      const SizedBox(height:8),
      FilledButton.icon(onPressed:searching?null:_search,icon:const Icon(Icons.travel_explore),label:Text(searching?'Suche läuft …':'Suchen')),

      if(error.isNotEmpty)Padding(padding:const EdgeInsets.all(8),child:Text(error,style:TextStyle(color:C.gold))),
      if(localHits.isNotEmpty)...[
        Text('Treffer aus deinen Büchern (${localHits.length})',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:19)),
        ...localHits.map((h)=>Card(child:InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BookPassagePage(hit:h))),child:Padding(padding:const EdgeInsets.all(15),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text((h['book_title']??'Unbenanntes Buch').toString(),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:19)),const SizedBox(height:5),Text((h['chapter']??'Textstelle').toString()+(h['page_number']==null?'':' · Seite '+h['page_number'].toString()),style:TextStyle(color:C.blue,fontSize:12)),const SizedBox(height:10),Text((h['text_excerpt']??'').toString(),maxLines:7,overflow:TextOverflow.fade,style:TextStyle(color:C.cream,fontSize:15,height:1.45)),const SizedBox(height:9),Row(children:[TextButton.icon(onPressed:()=>_saveLocal(h),icon:const Icon(Icons.bookmark_add),label:const Text('Quelle speichern')),const Spacer(),TextButton.icon(onPressed:()=>_saveToRecipe(h),icon:const Icon(Icons.receipt_long),label:const Text('An Rezept hängen')),Icon(Icons.menu_book,color:C.gold)])]))))),
      ],
      if(!searching&&query.text.trim().isNotEmpty&&localHits.isEmpty&&archiveHits.isEmpty&&recipeHits.isEmpty&&sourceHits.isEmpty&&projectHits.isEmpty&&webHits.isEmpty&&error.isEmpty)
        Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Text('Keine Treffer gefunden. Prüfe den Suchbegriff oder ändere den Suchbereich.',style:TextStyle(color:C.blue,fontSize:12))),
      if(archiveHits.isNotEmpty)...[
        Text('Treffer im Compendium-Archiv (${archiveHits.length})',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:19)),
        ...archiveHits.map((h)=>Card(child:ListTile(leading:Icon(Icons.auto_stories,color:C.gold),title:Text((h['title']??'Ohne Titel').toString(),style:TextStyle(color:C.paleGold)),subtitle:Text('${h['kind']??'Eintrag'} · ${h['category']??''} · ${h['botanical_name']??''}',style:TextStyle(color:C.blue,fontSize:11)),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:h)))))),
      ],
      if(recipeHits.isNotEmpty)...[
        Text('Treffer in Rezepten & Mischungen (${recipeHits.length})',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:19)),
        ...recipeHits.map((h)=>Card(child:ListTile(leading:Icon(Icons.local_florist,color:C.gold),title:Text((h['title']??'Ohne Titel').toString(),style:TextStyle(color:C.paleGold)),subtitle:Text((h['purpose']??h['recipe_type']??'Rezept').toString(),style:TextStyle(color:C.blue,fontSize:11))))),
      ],
      if(sourceHits.isNotEmpty)...[
        Text('Treffer im Quellenarchiv (${sourceHits.length})',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:19)),
        ...sourceHits.map((h)=>Card(child:ListTile(leading:Icon(Icons.menu_book,color:C.gold),title:Text((h['title']??'Quelle').toString(),style:TextStyle(color:C.paleGold)),subtitle:Text((h['source_type']??'Quelle').toString(),style:TextStyle(color:C.blue,fontSize:11))))),
      ],
      if(projectHits.isNotEmpty)...[
        Text('Treffer in DIY-Projekten (${projectHits.length})',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:19)),
        ...projectHits.map((h)=>Card(child:ListTile(leading:Icon(Icons.handyman,color:C.gold),title:Text((h['title']??'Projekt').toString(),style:TextStyle(color:C.paleGold)),subtitle:Text((h['description']??h['notes']??'DIY-Projekt').toString(),maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11))))),
      ],
      if(webHits.isNotEmpty)...[
        Builder(builder:(context){
          final searched=(webHits.first['profiles_searched']??'').split(',').where((value)=>value.isNotEmpty).length;
          final covered=(webHits.first['profiles_with_results']??'').split(',').where((value)=>value.isNotEmpty).length;
          final failures=(webHits.first['profile_failures']??'').trim();
          return Padding(padding:const EdgeInsets.only(bottom:7),child:Text(
            'Wissensprofile abgefragt: $searched · mit Treffern: $covered'
            +(failures.isEmpty?'':' · einzelne Profile ohne Suchergebnis oder Anbieterfehler'),
            style:TextStyle(color:C.blue,fontSize:11),
          ));
        }),
        Text('Internet-Treffer (${webHits.length})',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:19)),
        ...webHits.map((h)=>Card(child:ExpansionTile(title:Text(h['title']??'',style:TextStyle(color:C.paleGold)),subtitle:Text('${h['host']??''} · Vertrauens-Einstufung: ${h['confidence']??'unbewertet'} · ${h['evidence_type']??'unclassified'}${(h['safety_flags']??'').isEmpty?'':' · Hinweis: '+h['safety_flags']!}',style:TextStyle(color:C.blue,fontSize:11)),children:[Padding(padding:const EdgeInsets.all(12),child:Text(h['snippet']??'')),Wrap(alignment:WrapAlignment.end,children:[TextButton.icon(onPressed:()=>_saveWeb(h),icon:Icon(Icons.bookmark_add),label:const Text('Quelle speichern')),TextButton.icon(onPressed:()=>_saveWebToRecipe(h),icon:Icon(Icons.receipt_long),label:const Text('An Ritual hängen'))])]))),
      ],
      const Divider(height:28),
      if(books.isNotEmpty)...[
        Text('Deine Bücher · ${books.length}',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
        const SizedBox(height:7),
        ...books.map((b){
          final id=b['id'] as int;
          final path=(b['file_path']??'').toString();
          final canOpen=path.isNotEmpty&&!path.startsWith('picked://');
          return Container(
            margin:const EdgeInsets.only(bottom:8),
            decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(13),border:Border.all(color:C.gold.withValues(alpha:.45))),
            child:ListTile(
              leading:Icon(Icons.menu_book,color:C.paleGold,size:28),
              title:Text((b['title']??'Ohne Titel').toString(),style:TextStyle(color:C.paleGold,fontWeight:FontWeight.w600)),
              subtitle:Text('${(b['author']??'').toString()} · ${(b['file_type']??'').toString().toUpperCase()} · ${(b['indexed_chunks']??0)==0?'Text nicht durchsuchbar':'durchsuchbar'}',style:TextStyle(color:C.blue,fontSize:11)),
              trailing:Wrap(mainAxisSize:MainAxisSize.min,children:[
                IconButton(
                  tooltip:'Im Compendium lesen',
                  onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BookReaderPage(bookId:id,title:(b['title']??'Buch').toString(),author:(b['author']??'').toString()))),
                  icon:Icon(Icons.chrome_reader_mode_outlined,color:C.gold),
                ),
                IconButton(
                  tooltip:'Buch übersetzen',
                  onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BookTranslationPage(bookId:id,title:(b['title']??'Buch').toString()))),
                  icon:Icon(Icons.translate,color:C.gold),
                ),
                IconButton(
                  tooltip:canOpen?'Buch öffnen':'Datei erneut verknüpfen',
                  onPressed:importing?null:canOpen?()async{
                    final saved=await LibraryRepository.instance.existingBookPath(id);
                    if(saved==null){
                      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Die Buchdatei ist nicht erreichbar. Bitte verknüpfe sie erneut.')));
                      return;
                    }
                    await Share.shareXFiles([XFile(saved)],text:(b['title']??'Compendium-Buch').toString());
                  }:()=>_relinkBook(b),
                  icon:Icon(canOpen?Icons.open_in_new:Icons.link,color:C.gold),
                ),
              ]),
              onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>BookReaderPage(bookId:id,title:(b['title']??'Buch').toString(),author:(b['author']??'').toString()))),
            ),
          );
        }),
      ] else Padding(padding:const EdgeInsets.symmetric(vertical:14),child:Text('Hier erscheinen deine eBooks. Tippe auf „Dateien hinzufügen“ oder „Ordner verbinden“, um deine Bibliothek aufzubauen.',style:TextStyle(color:C.blue,fontSize:12))),
      const Divider(height:28),

    ])),
  );
}


class BookReaderPage extends StatefulWidget {
  const BookReaderPage({super.key,required this.bookId,required this.title,this.author='' });
  final int bookId;
  final String title;
  final String author;
  @override State<BookReaderPage> createState()=>_BookReaderPageState();
}

class _BookReaderPageState extends State<BookReaderPage> {
  final searchController=TextEditingController();
  List<Map<String,Object?>> chunks=[];
  bool loading=true;
  String query='';
  @override void initState(){super.initState();_load();}
  @override void dispose(){searchController.dispose();super.dispose();}
  Future<void> _load()async{
    try{
      final rows=await LibraryRepository.instance.translationChunks(widget.bookId);
      if(mounted)setState(()=>chunks=rows);
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Buch konnte nicht geladen werden: $e')));
    }finally{if(mounted)setState(()=>loading=false);}
  }
  List<Map<String,Object?>> get visibleChunks{
    final term=query.trim().toLowerCase();
    if(term.isEmpty)return chunks;
    return chunks.where((chunk)=>
      (chunk['chapter']??'').toString().toLowerCase().contains(term)||
      (chunk['full_text']??'').toString().toLowerCase().contains(term)
    ).toList();
  }
  Future<void> _link(Map<String,Object?> chunk)async{
    final entries=await EntryRepository.instance.all();
    if(!mounted)return;
    var filter='';
    final selected=await showDialog<int>(context:context,builder:(dialogContext)=>
      StatefulBuilder(builder:(dialogContext,setDialogState)=>AlertDialog(
        title:const Text('Buchstelle mit Eintrag verknüpfen'),
        content:SizedBox(width:420,height:430,child:Column(children:[
          TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Eintrag suchen'),onChanged:(value)=>setDialogState(()=>filter=value.toLowerCase())),
          const SizedBox(height:8),
          Expanded(child:ListView(children:entries.where((entry)=>filter.isEmpty||
            ['title','category','kind','tags'].any((key)=>(entry[key]??'').toString().toLowerCase().contains(filter))
          ).map((entry)=>ListTile(
            title:Text((entry['title']??'Ohne Titel').toString()),
            subtitle:Text('${entry['kind']??''} · ${entry['category']??''}'),
            onTap:()=>Navigator.pop(dialogContext,entry['id'] as int),
          )).toList())),
        ])),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Abbrechen'))],
      )),
    );
    if(selected==null)return;
    await LibraryRepository.instance.saveBookHit({
      'book_title':widget.title,'author':widget.author,
      'chapter':chunk['chapter'],'page_number':chunk['page_number'],
      'full_text':chunk['full_text'],'text_excerpt':chunk['text_excerpt'],
    },targetType:'entry',targetId:selected);
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Buchstelle ist jetzt als Quelle mit dem Eintrag verknüpft.')));
  }
  Future<void> _save(Map<String,Object?> chunk)async{
    await LibraryRepository.instance.saveBookHit({
      'book_title':widget.title,'author':widget.author,
      'chapter':chunk['chapter'],'page_number':chunk['page_number'],
      'full_text':chunk['full_text'],'text_excerpt':chunk['text_excerpt'],
    });
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Buchstelle im Quellenarchiv gespeichert.')));
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.title,maxLines:1,overflow:TextOverflow.ellipsis)),
    body:Container(
      decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),
      child:loading?const Center(child:CircularProgressIndicator()):Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(14,10,14,4),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          if(widget.author.trim().isNotEmpty)Text(widget.author,style:TextStyle(color:C.blue,fontSize:12)),
          TextField(controller:searchController,decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'In diesem Buch suchen',suffixIcon:query.isEmpty?null:IconButton(icon:const Icon(Icons.clear),onPressed:(){searchController.clear();setState(()=>query='');})),onChanged:(value)=>setState(()=>query=value)),
          const SizedBox(height:5),
          Text('${visibleChunks.length} von ${chunks.length} Textabschnitten',style:TextStyle(color:C.blue,fontSize:11)),
        ])),
        Expanded(child:visibleChunks.isEmpty
          ?Center(child:Text(chunks.isEmpty?'Dieses Buch enthält keinen auslesbaren Text.':'Keine passende Textstelle gefunden.',style:TextStyle(color:C.blue)))
          :ListView.builder(padding:const EdgeInsets.fromLTRB(12,6,12,24),itemCount:visibleChunks.length,itemBuilder:(context,index){
            final chunk=visibleChunks[index];
            final page=chunk['page_number'];
            final label='${chunk['chapter']??'Abschnitt'}${page==null?'':' · Seite $page'}';
            return Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(label,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
              const SizedBox(height:8),
              SelectableText((chunk['full_text']??'').toString(),style:TextStyle(color:C.cream,fontFamily:'EB Garamond',fontSize:16,height:1.55)),
              const Divider(height:22),
              Wrap(spacing:4,runSpacing:4,children:[
                TextButton.icon(onPressed:()=>_save(chunk),icon:const Icon(Icons.bookmark_add),label:const Text('Quelle speichern')),
                TextButton.icon(onPressed:()=>_link(chunk),icon:const Icon(Icons.link),label:const Text('Mit Eintrag verknüpfen')),
              ]),
            ])));
          })),
      ]),
    ),
  );
}

class BookPassagePage extends StatelessWidget {
  const BookPassagePage({super.key,required this.hit});
  final Map<String,Object?> hit;
  @override Widget build(BuildContext context){
    final page=hit['page_number'];
    final passage=(hit['full_text']??hit['text_excerpt']??'').toString();
    final locator=(hit['chapter']??'Textabschnitt').toString()+(page==null?'':' · Seite '+page.toString());
    return Scaffold(
      appBar:AppBar(title:Text((hit['book_title']??'Buchstelle').toString(),maxLines:1,overflow:TextOverflow.ellipsis)),
      body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),child:ListView(padding:const EdgeInsets.fromLTRB(20,18,20,30),children:[
        Text('DEINE GEFUNDENE BUCHSTELLE',style:TextStyle(color:C.gold,fontSize:11,letterSpacing:1.5,fontWeight:FontWeight.w700)),
        const SizedBox(height:8),
        Text((hit['book_title']??'Unbenanntes Buch').toString(),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:25)),
        if((hit['author']??'').toString().isNotEmpty)Text(hit['author'].toString(),style:TextStyle(color:C.blue,fontSize:14)),
        const SizedBox(height:12),
        Container(padding:const EdgeInsets.symmetric(horizontal:13,vertical:10),decoration:BoxDecoration(color:C.cardStart,border:Border.all(color:C.gold.withValues(alpha:.55)),borderRadius:BorderRadius.circular(10)),child:Text(locator,style:TextStyle(color:C.paleGold,fontSize:14))),
        const SizedBox(height:18),
        SelectableText(passage,style:TextStyle(color:C.cream,fontFamily:'EB Garamond',fontSize:18,height:1.65)),
        const SizedBox(height:22),
        OutlinedButton.icon(onPressed:()async{await LibraryRepository.instance.saveBookHit(hit);if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Buchstelle als Quelle gespeichert.')));},icon:const Icon(Icons.bookmark_add),label:const Text('Diese Buchstelle speichern')),
      ])),
    );
  }
}


class BookTranslationPage extends StatefulWidget {
  const BookTranslationPage({super.key,required this.bookId,required this.title});
  final int bookId;
  final String title;
  @override State<BookTranslationPage> createState()=>_BookTranslationPageState();
}

class _BookTranslationPageState extends State<BookTranslationPage> {
  List<Map<String,Object?>> chunks=[];
  final Map<int,String> translations={};
  bool loading=true,translating=false;
  String error='';

  @override void initState(){super.initState();_load();}
  Future<void> _load()async{
    final rows=await LibraryRepository.instance.translationChunks(widget.bookId);
    final loaded=<int,String>{};
    for(final row in rows){
      final id=row['id'] as int;
      final cached=await LibraryRepository.instance.cachedTranslation(widget.bookId,id);
      if(cached!=null&&cached.isNotEmpty)loaded[id]=cached;
    }
    if(mounted)setState((){chunks=rows;translations.addAll(loaded);loading=false;});
  }

  Future<void> _translate()async{
    
    setState((){translating=true;error='';});
    try{
      await OnDeviceTranslationService.instance.downloadModels();
      final pending=chunks.where((chunk)=>!translations.containsKey(chunk['id'] as int)&&((chunk['full_text']??'').toString().trim().isNotEmpty)).toList();
      for(final chunk in pending){
        final id=chunk['id'] as int;
        final original=(chunk['full_text']??'').toString();
        final translated=await OnDeviceTranslationService.instance.translateEnglishToGerman(original);
        await LibraryRepository.instance.saveCachedTranslation(widget.bookId,id,translated);
        if(!mounted)return;
        setState((){translations[id]=translated;});
      }
    }catch(e){
      if(mounted)setState(()=>error=e.toString());
    }finally{
      if(mounted)setState(()=>translating=false);
    }
  }

  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.title,maxLines:1,overflow:TextOverflow.ellipsis)),
    body:Container(
      decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),
      child:loading?const Center(child:CircularProgressIndicator()):ListView(
        padding:const EdgeInsets.all(16),
        children:[
          Text('ENGLISCH → DEUTSCH',style:TextStyle(color:C.gold,fontSize:11,letterSpacing:1.5,fontWeight:FontWeight.w700)),
          const SizedBox(height:8),
          Text('Kapitelweise Übersetzung',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:24)),
          Text('Kostenlos und direkt auf deinem Handy. Beim ersten Start werden die englischen und deutschen Sprachmodelle einmalig über WLAN geladen. Danach erfolgt die Übersetzung offline; deine Buchtexte werden nicht an einen Übersetzungsdienst gesendet. Das Original bleibt unverändert.',style:TextStyle(color:C.blue,fontSize:13,height:1.4)),
          const SizedBox(height:12),
          Text('${translations.length} von ${chunks.length} Abschnitten übersetzt',style:TextStyle(color:C.cream)),
          const SizedBox(height:6),
          LinearProgressIndicator(value:chunks.isEmpty?0:translations.length/chunks.length),
          const SizedBox(height:10),
          FilledButton.icon(onPressed:translating||translations.length==chunks.length?null:_translate,icon:const Icon(Icons.translate),label:Text(translating?'Übersetzung läuft …':translations.isEmpty?'Modelle laden & übersetzen':'Übersetzung fortsetzen')),
          if(translating)const Padding(padding:EdgeInsets.symmetric(vertical:8),child:LinearProgressIndicator()),
          if(error.isNotEmpty)Padding(padding:const EdgeInsets.all(10),child:Text(error,style:TextStyle(color:C.gold))),
          const SizedBox(height:12),
          ...chunks.map((chunk){
            final id=chunk['id'] as int;
            final translated=translations[id];
            final chapter=(chunk['chapter']??'Abschnitt').toString();
            return Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(chapter,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
              const SizedBox(height:8),
              Text('DEUTSCH',style:TextStyle(color:C.gold,fontSize:10,letterSpacing:1.2)),
              if(translated==null)Text('Noch nicht übersetzt',style:TextStyle(color:C.blue,fontSize:12)) else SelectableText(translated,style:TextStyle(color:C.cream,fontSize:16,height:1.5)),
              const Divider(height:22),
              Text('ENGLISCHES ORIGINAL',style:TextStyle(color:C.blue,fontSize:10,letterSpacing:1.2)),
              SelectableText((chunk['full_text']??'').toString(),style:TextStyle(color:C.cream.withValues(alpha:.72),fontSize:14,height:1.45)),
            ])));
          }),
        ],
      ),
    ),
  );
}
