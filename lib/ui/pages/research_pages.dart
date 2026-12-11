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
