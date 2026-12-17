part of '../../main.dart';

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
  Future<void> searchOnline()async{
    final term=query.text.trim();
    if(term.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Gib zuerst einen Suchbegriff ein.')));return;}
    setState(() { searching=true; error=''; results=[]; });
    try{
      final found=await ResearchService.search(
        topic:topic,
        term:term,
        language:language,
      );
      if(!mounted)return;
      setState(()=>results=found);
      if(found.isEmpty)setState(()=>error='Keine passenden Treffer in den verfügbaren Wissens- und Buchkatalogen. Du kannst die Suche im Browser fortsetzen.');
    }catch(_){
      if(mounted)setState(()=>error='Die Recherche ist gerade nicht verfügbar. Deine lokalen Inhalte bleiben unverändert. Du kannst im Browser weitersuchen.');
    }finally{if(mounted)setState(()=>searching=false);}
  }

  Future<void> saveResult(Map<String,String> result)async{
    final url=result['url']??'';
    final existing=await SourceRepository.instance.sourcesByUrl(url);
    if(existing.any((e)=>e['url']==url)){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Diese Quelle ist bereits im Quellenarchiv.')));
      return;
    }
    await SourceRepository.instance.saveSource({'title':result['title']??'Online-Fundstück','source_type':'Webseite','url':url,'tradition':topic,'locator':tr('online_research'),'notes':result['snippet']??'','original_text':result['snippet']??''});
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Fundstück im Quellenarchiv gespeichert.')));
  }
  Future<void> openResult(Map<String,String> result)async{
    final url=result['url']??'';
    if(url.isEmpty)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>WebResearchReader(title:result['title']??'Fundstück',url:url,topic:topic,snippet:result['snippet']??'')));
  }
  Future<void> quickSearch(String term)async{query.text=term;await searchOnline();}
  Future<void> searchInBrowser()async{
    final term=query.text.trim();
    if(term.isEmpty)return;
    final uri=Uri.https('www.google.com','/search',{'q':'$term $topic'});
    try{await launchUrl(uri,mode:LaunchMode.externalApplication);}catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Der Browser konnte nicht geöffnet werden.')));
    }
  }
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
    appBar:AppBar(title:Text(tr('online_research'))),
    body:SafeArea(top:false,child:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.fromLTRB(0,0,0,88),children:[
        IllustratedPageHeader(asset:C.dark?'assets/illustrations/header_dark.png':'assets/illustrations/header_light.png',title:'Online-Recherche',subtitle:'Quellen entdecken · Inhalte prüfen · Fundstücke archivieren'),
        Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),borderRadius:BorderRadius.circular(18),border:Border.all(color:C.gold.withValues(alpha:.55))),
          child:Column(children:[
            Icon(Icons.travel_explore,color:C.paleGold,size:34),const SizedBox(height:8),
            Text(tr('discover_web'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
            const SizedBox(height:5),
            Text(tr('research_intro'),textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12,height:1.4))
          ]))),
        const SizedBox(height:14),
        panel('Direkt suchen','Suchbegriff eingeben und loslegen. Weitere Einstellungen sind optional.',Icons.search,[
          ArchiveSearchField(controller:query,hintText:'z. B. Schutzritual, Lavendel, Amethyst …',onSubmitted:(_)=>searchOnline()),
          const SizedBox(height:10),
          SizedBox(width:double.infinity,child:FilledButton.icon(
            onPressed:searching?null:searchOnline,
            icon:searching?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.search),
            label:Text(searching?tr('searching'):'Jetzt suchen'),
          )),
          SizedBox(width:double.infinity,child:TextButton.icon(
            onPressed:searchInBrowser,
            icon:const Icon(Icons.open_in_browser),
            label:const Text('Im Browser weitersuchen'),
          )),
          ExpansionTile(
            tilePadding:EdgeInsets.zero,
            childrenPadding:const EdgeInsets.only(top:6),
            leading:Icon(Icons.tune,color:C.gold,size:20),
            title:Text('Suchoptionen',style:TextStyle(color:C.paleGold,fontSize:13)),
            subtitle:Text('Bereich: $topic · Sprache: $language',style:TextStyle(color:C.blue,fontSize:10)),
            children:[
              DropdownButtonFormField<String>(
                initialValue:topic,
                decoration:InputDecoration(labelText:tr('topic_area')),
                items:topics.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
                onChanged:(v)=>setState(()=>topic=v??topic),
              ),
              const SizedBox(height:10),
              DropdownButtonFormField<String>(
                initialValue:language,
                decoration:const InputDecoration(labelText:'Sprache'),
                items:const [DropdownMenuItem(value:'Deutsch',child:Text('Deutsch')),DropdownMenuItem(value:'English',child:Text('English'))],
                onChanged:(v)=>setState(()=>language=v??language),
              ),
            ],
          ),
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
              Expanded(child:OutlinedButton.icon(onPressed:()=>openResult(result),icon:const Icon(Icons.chrome_reader_mode_outlined),label:Text(tr('read')))),
              const SizedBox(width:8),
              IconButton(tooltip:'Im Quellenarchiv speichern',onPressed:()=>saveResult(result),icon:Icon(Icons.bookmark_add_outlined,color:C.paleGold))
            ])
          ])))
        ],
        panel('Schnellzugriff','Ein Thema antippen und direkt suchen.',Icons.auto_awesome,[
          Wrap(spacing:7,runSpacing:7,children:['Schutzritual','Reinigungsritual','Liebeszauber','Bannspruch','Fluch Überlieferung','Schutz-Spelljar','Glücksritual','Mondritual','Räuchermischung'].map((v)=>ActionChip(label:Text(v),onPressed:searching?null:()=>quickSearch(v))).toList())
        ]),
        Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(13),border:Border.all(color:C.gold.withValues(alpha:.25))),
          child:Text('Die Recherche fragt kostenlose öffentliche JSON-Schnittstellen von Wikipedia (Deutsch und Englisch), Open Library und DuckDuckGo Instant Answers ab. Ergebnisse können unvollständig sein; die Originalquelle lässt sich über den Browser öffnen. COMPENDIUM prüft Inhalte nicht automatisch auf Richtigkeit oder Herkunft.',style:TextStyle(color:C.cream,fontSize:11,height:1.45)))
      ]))));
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
    final existing=await SourceRepository.instance.sourcesByUrl(widget.url);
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
    await SourceRepository.instance.saveSource({'title':widget.title,'source_type':'Webseite','url':widget.url,'tradition':widget.topic,'locator':tr('online_research'),'notes':widget.snippet,'original_text':pageText});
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
    appBar:AppBar(title:Text(tr('magical_import'))),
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
            Text(tr('preserve_knowledge'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:24)),
            SizedBox(height:5),
            Text(tr('import_intro'),
              textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),
            SizedBox(height:10),OrnamentalDivider(),
          ])),
        SizedBox(height:14),
        Container(padding:EdgeInsets.all(15),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
            color:C.panel,border:Border.all(color:C.gold.withValues(alpha:.4))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(tr('new_source'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:20)),
            const SizedBox(height:8),
            TextField(controller:title,decoration:InputDecoration(labelText:tr('title_label'))),
            const SizedBox(height:10),
            TextField(controller:source,decoration:InputDecoration(labelText:tr('source_link'))),
            const SizedBox(height:10),
            TextField(controller:original,minLines:10,maxLines:18,
              decoration:InputDecoration(labelText:tr('original_text'),alignLabelWithHint:true)),
            const SizedBox(height:14),
            SizedBox(width:double.infinity,child:FilledButton.icon(
              onPressed:()async{
                await EntryRepository.instance.save({'title':title.text.trim().isEmpty?'Import':title.text.trim(),
                  'kind':'Import','category':'','body':original.text,'notes':'','tags':'','sources':source.text,
                  'favorite':0,'transferred':0,'book':'','page':''});
                title.clear();source.clear();original.clear();
                if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Import gespeichert.')));
              },icon:const Icon(Icons.save),label:Text(tr('save_to_archive')))),
          ])),
      ])),
  );
}
