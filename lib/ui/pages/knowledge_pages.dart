part of '../../main.dart';

class KnowledgeMapPage extends StatefulWidget {
  const KnowledgeMapPage({super.key});
  @override State<KnowledgeMapPage> createState()=>_KnowledgeMapPageState();
}

class _KnowledgeMapPageState extends State<KnowledgeMapPage> {
  late Future<List<Map<String,Object?>>> _entries=EntryRepository.instance.all();
  late Future<List<Map<String,Object?>>> _links=EntryRepository.instance.allLinks();
  final search=TextEditingController();
  String selectedKind='Alle';
  bool showNetwork=false;
  final Set<String> _dismissed={};

  void _reload(){
    setState(() {
      _entries=EntryRepository.instance.all();
      _links=EntryRepository.instance.allLinks();
    });
  }

  String _normal(String value)=>value.toLowerCase()
    .replaceAll('ä','ae').replaceAll('ö','oe').replaceAll('ü','ue')
    .replaceAll('ß','ss').replaceAll(RegExp(r'[^a-z0-9]+'),' ').trim();

  Set<String> _words(Map<String,Object?> entry) {
    final raw=[entry['tags'],entry['category'],entry['materials'],entry['properties']]
      .whereType<String>().join(' ');
    return _normal(raw).split(' ').where((v)=>v.length>2).toSet();
  }

  List<Map<String,Object?>> _suggestions(
    List<Map<String,Object?>> entries,
    List<Map<String,Object?>> links,
    {required bool materialsOnly}
  ) {
    final linked=<String>{};
    for(final link in links) {
      final a=link['source_id'],b=link['target_id'];
      if(a is int&&b is int) {
        linked.add('$a:$b');
        linked.add('$b:$a');
      }
    }
    final bestByPair=<String,Map<String,Object?>>{};
    for(final source in entries) {
      final sourceId=source['id'];
      if(sourceId is! int) continue;
      if(materialsOnly&&source['kind']!='Material') continue;
      final sourceTitle=(source['title']??'').toString();
      final sourceCategory=_normal((source['category']??'').toString());
      final sourceWords=_words(source);
      final sourcePairings=_normal((source['pairings']??'').toString());
      for(final target in entries) {
        final targetId=target['id'];
        if(targetId is! int||targetId==sourceId) continue;
        if(materialsOnly&&target['kind']!='Material') continue;
        if(linked.contains('$sourceId:$targetId')) continue;
        final targetTitle=(target['title']??'').toString();
        final targetCategory=_normal((target['category']??'').toString());
        final targetWords=_words(target);
        final overlap=sourceWords.intersection(targetWords);
        final explicit=(targetTitle.trim().isNotEmpty&&sourcePairings.contains(_normal(targetTitle)))||
          (sourceTitle.trim().isNotEmpty&&_normal((target['pairings']??'').toString()).contains(_normal(sourceTitle)));
        final sameCategory=sourceCategory.isNotEmpty&&sourceCategory==targetCategory;
        final score=(explicit?8:0)+(sameCategory?3:0)+(overlap.length>4?4:overlap.length);
        if(score<3) continue;
        final key=sourceId<targetId?'$sourceId:$targetId':'$targetId:$sourceId';
        if(_dismissed.contains(key)) continue;
        final candidate=<String,Object?>{
          'source':source,'target':target,'score':score,'key':key,
          'reason':explicit?'In den Angaben zu Mischungen/Verbindungen erwähnt':
            sameCategory?'Gleiche Kategorie: ${source['category']}':
            'Gemeinsame Schlagwörter: ${overlap.take(3).join(', ')}',
        };
        final previous=bestByPair[key];
        if(previous==null||(previous['score'] as int)<score)bestByPair[key]=candidate;
      }
    }
    final results=bestByPair.values.toList()
      ..sort((a,b)=>(b['score'] as int).compareTo(a['score'] as int));
    return results.take(12).toList();
  }

  Future<void> _accept(Map<String,Object?> suggestion) async {
    final a=suggestion['source'] as Map<String,Object?>;
    final b=suggestion['target'] as Map<String,Object?>;
    try {
      await ArchiveDb.instance.addLink(a['id'] as int,b['id'] as int);
      if(!mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content:Text('Verbindung gespeichert. Deine übrigen Verknüpfungen bleiben erhalten.')));
      _reload();
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content:Text('Verbindung konnte nicht gespeichert werden: $e')));
    }
  }

  void _open(Map<String,Object?> entry) {
    Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:entry)))
      .then((_)=>_reload());
  }

  Widget _sectionTitle(String title,String subtitle,IconData icon)=>Padding(
    padding:const EdgeInsets.fromLTRB(15,18,15,9),
    child:Row(children:[
      Icon(icon,color:C.paleGold,size:21),
      const SizedBox(width:9),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,
          fontStyle:FontStyle.italic,fontSize:19)),
        Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
      ])),
    ]),
  );

  Widget _suggestionCard(Map<String,Object?> item) {
    final a=item['source'] as Map<String,Object?>;
    final b=item['target'] as Map<String,Object?>;
    return Container(
      margin:const EdgeInsets.fromLTRB(13,0,13,9),
      padding:const EdgeInsets.all(12),
      decoration:BoxDecoration(
        color:C.panel,borderRadius:BorderRadius.circular(14),
        border:Border.all(color:C.gold.withValues(alpha:.38))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Expanded(child:Text(a['title'] as String? ?? 'Eintrag',
            style:TextStyle(color:C.cream,fontWeight:FontWeight.w600))),
          Icon(Icons.link,color:C.paleGold,size:17),
          Expanded(child:Text(b['title'] as String? ?? 'Eintrag',
            textAlign:TextAlign.end,style:TextStyle(color:C.cream,fontWeight:FontWeight.w600))),
        ]),
        const SizedBox(height:6),
        Text(item['reason'] as String,style:TextStyle(color:C.blue,fontSize:11)),
        const SizedBox(height:9),
        Wrap(spacing:4,runSpacing:2,alignment:WrapAlignment.spaceBetween,
          children:[
            TextButton.icon(
              onPressed:()=>_open(a),icon:const Icon(Icons.open_in_new,size:15),
              label:const Text('Eintrag A')),
            TextButton.icon(
              onPressed:()=>_open(b),icon:const Icon(Icons.open_in_new,size:15),
              label:const Text('Eintrag B')),
            FilledButton.tonalIcon(
              onPressed:()=>_accept(item),
              icon:const Icon(Icons.add_link,size:16),label:const Text('Verbinden')),
            IconButton(tooltip:'Vorschlag ausblenden',
              onPressed:()=>setState(()=>_dismissed.add(item['key'] as String)),
              icon:Icon(Icons.close,color:C.blue,size:18)),
          ]),
      ]),
    );
  }

  Widget _entryCard(Map<String,Object?> entry,{int connections=0})=>Container(
    margin:const EdgeInsets.fromLTRB(13,0,13,8),
    decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(12),
      border:Border.all(color:C.gold.withValues(alpha:.25))),
    child:ListTile(
      onTap:()=>_open(entry),
      leading:Icon(entry['kind']=='Material'?Icons.eco_outlined:Icons.auto_awesome,
        color:C.paleGold),
      title:Text(entry['title'] as String? ?? 'Ohne Titel',
        style:TextStyle(color:C.cream,fontSize:14)),
      subtitle:Text('${entry['kind']??'Eintrag'} · $connections Verknüpfungen',
        style:TextStyle(color:C.blue,fontSize:11)),
      trailing:Icon(Icons.chevron_right,color:C.paleGold),
    ),
  );

  @override void dispose(){search.dispose();super.dispose();}

  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Wissen entdecken'),
      actions:[IconButton(onPressed:_reload,icon:const Icon(Icons.refresh))]),
    body:FutureBuilder<List<Map<String,Object?>>>(
      future:_entries,builder:(context,entrySnap){
        if(!entrySnap.hasData)return const Center(child:CircularProgressIndicator());
        final all=entrySnap.data!;
        final query=_normal(search.text);
        final filtered=all.where((e){
          final kind=(e['kind']??'').toString();
          if(selectedKind!='Alle'&&kind.toLowerCase()!=selectedKind.toLowerCase())return false;
          if(query.isEmpty)return true;
          final text=e.values.where((v)=>v is String||v is num)
            .map((v)=>_normal(v.toString())).join(' ');
          return text.contains(query)||query.split(' ').where((p)=>p.length>1)
            .every(text.contains);
        }).toList()..sort((a,b)=>(a['title']??'').toString()
          .toLowerCase().compareTo((b['title']??'').toString().toLowerCase()));
        return FutureBuilder<List<Map<String,Object?>>>(
          future:_links,builder:(context,linkSnap){
            if(!linkSnap.hasData)return const Center(child:CircularProgressIndicator());
            final links=linkSnap.data!;
            final materialSuggestions=_suggestions(filtered,links,materialsOnly:true);
            final topicSuggestions=_suggestions(filtered,links,materialsOnly:false);
            final counts=<int,int>{};
            for(final l in links){
              for(final key in ['source_id','target_id']){
                final id=l[key];if(id is int)counts[id]=(counts[id]??0)+1;
              }
            }
            return Container(
              decoration:BoxDecoration(gradient:LinearGradient(
                begin:Alignment.topCenter,end:Alignment.bottomCenter,
                colors:[C.pageTop,C.black])),
              child:Column(children:[
                const IllustratedPageHeader(
                  asset:'assets/illustrations/categories/collection.png',
                  title:'Wissen entdecken',
                  subtitle:'Finde passende Materialien, ähnliche Themen und neue Verbindungen in deinem Compendium.'),
                Padding(padding:const EdgeInsets.fromLTRB(13,2,13,8),
                  child:ArchiveSearchField(controller:search,
                    hintText:'Einträge und Wissen durchsuchen …',
                    onChanged:(_)=>setState((){}))),
                SizedBox(height:42,child:ListView(
                  scrollDirection:Axis.horizontal,
                  padding:const EdgeInsets.symmetric(horizontal:12),
                  children:['Alle',...kinds.where((k)=>k!='Import'&&k!='Journal')]
                    .map((k)=>Padding(padding:const EdgeInsets.only(right:6),
                      child:ChoiceChip(label:Text(k),selected:selectedKind==k,
                        onSelected:(_)=>setState(()=>selectedKind=k)))).toList())),
                Expanded(child:ListView(padding:const EdgeInsets.only(bottom:18),children:[
                  _sectionTitle('Passende Materialien',
                    'Vorschläge aus deinen Materialeinträgen und ihren Angaben.',
                    Icons.spa_outlined),
                  if(materialSuggestions.isEmpty)
                    Padding(padding:const EdgeInsets.symmetric(horizontal:15),
                      child:Text('Aktuell gibt es keine ausreichend gut begründeten Materialvorschläge. Ergänze Kategorien, Schlagwörter oder Mischungsangaben – dann kann Compendium mehr erkennen.',
                        style:TextStyle(color:C.blue,fontSize:12,height:1.4)))
                  else ...materialSuggestions.take(6).map(_suggestionCard),
                  _sectionTitle('Ähnliche Themen',
                    'Einträge mit gemeinsamen Kategorien oder Schlagwörtern.',
                    Icons.auto_awesome_outlined),
                  if(topicSuggestions.isEmpty)
                    Padding(padding:const EdgeInsets.symmetric(horizontal:15),
                      child:Text('Noch keine passenden Themenvorschläge. Die Suche oben durchsucht alle gespeicherten Einträge.',
                        style:TextStyle(color:C.blue,fontSize:12)))
                  else ...topicSuggestions.take(6).map(_suggestionCard),
                  _sectionTitle('Deine Verbindungen',
                    '${links.length} gespeicherte Verknüpfungen · antippen öffnet den Eintrag.',
                    Icons.hub_outlined),
                  if(links.isEmpty)
                    Padding(padding:const EdgeInsets.symmetric(horizontal:15),
                      child:Text('Hier erscheinen Verbindungen, sobald du einen Vorschlag mit „Verbinden“ übernimmst oder sie in einem Eintrag selbst anlegst.',
                        style:TextStyle(color:C.blue,fontSize:12,height:1.4)))
                  else ...links.take(12).map((l){
                    final sourceRows=all.where((e)=>e['id']==l['source_id']);
                    final source=sourceRows.isEmpty?null:sourceRows.first;
                    final targetRows=all.where((e)=>e['id']==l['target_id']);
                    final target=targetRows.isEmpty?null:targetRows.first;
                    if(source==null||target==null)return const SizedBox.shrink();
                    return Container(margin:const EdgeInsets.fromLTRB(13,0,13,8),
                      padding:const EdgeInsets.all(10),
                      decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(11),
                        border:Border.all(color:C.gold.withValues(alpha:.25))),
                      child:Row(children:[
                        Expanded(child:TextButton(
                          onPressed:()=>_open(source),
                          child:Text(source['title'] as String? ?? 'Eintrag'))),
                        Icon(Icons.link,color:C.paleGold,size:18),
                        Expanded(child:TextButton(
                          onPressed:()=>_open(target),
                          child:Text(target['title'] as String? ??'Eintrag'))),
                      ]));
                  }),
                  _sectionTitle('Alle Einträge',
                    '${filtered.length} Treffer · direkt öffnen und weiterstöbern.',
                    Icons.library_books_outlined),
                  ...filtered.take(30).map((e)=>_entryCard(e,
                    connections:counts[e['id']]??0)),
                  if(filtered.length>30)
                    Padding(padding:const EdgeInsets.all(14),
                      child:Text('Weitere Einträge findest du über die Suche.',
                        textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:11))),
                  Padding(padding:const EdgeInsets.fromLTRB(14,14,14,5),
                    child:OutlinedButton.icon(
                      onPressed:()=>setState(()=>showNetwork=!showNetwork),
                      icon:Icon(showNetwork?Icons.expand_less:Icons.account_tree_outlined),
                      label:Text(showNetwork?'Netzwerk ausblenden':'Einfache Netzwerkansicht anzeigen'))),
                  if(showNetwork) ...[
                    _sectionTitle('Netzwerk','Nur bereits gespeicherte Verbindungen.',Icons.hub),
                    ...links.take(40).map((l){
                      final aRows=all.where((e)=>e['id']==l['source_id']);
                      final a=aRows.isEmpty?null:aRows.first;
                      final bRows=all.where((e)=>e['id']==l['target_id']);
                      final b=bRows.isEmpty?null:bRows.first;
                      if(a==null||b==null)return const SizedBox.shrink();
                      return _suggestionCard({'source':a,'target':b,
                        'reason':'Bereits von dir verknüpft.','key':'saved'});
                    }),
                  ],
                ])),
              ]),
            );
          }),
      }),
  );
}
