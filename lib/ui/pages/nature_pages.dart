part of '../../main.dart';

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
    appBar:AppBar(title:Text(tr('observation_diary')),actions:[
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
        return ListView(padding:const EdgeInsets.fromLTRB(0,0,0,26),children:[
          const IllustratedPageHeader(asset:'assets/illustrations/categories/journal.png',title:'Natur & Beobachtungen',subtitle:'Funde · Pflanzenbeobachtungen · dein persönliches Naturtagebuch'),
          Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:Container(padding:const EdgeInsets.all(15),margin:const EdgeInsets.only(bottom:13),
            decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),
            child:Row(children:[
              Icon(Icons.nature,color:C.paleGold,size:29),const SizedBox(width:11),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(tr('nature_chronicle'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
                Text('${all.length} Treffer · $withPhotos mit Fotos · $linked verknüpft',style:TextStyle(color:C.blue,fontSize:11))
              ]))
            ]))),
          Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:ArchiveSearchField(controller:search,hintText:tr('search_observations'),onChanged:(_)=>reload())),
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
            if(all.isEmpty)Padding(padding:const EdgeInsets.only(top:14),child:FilledButton.icon(onPressed:()=>open(),icon:const Icon(Icons.add),label:Text(tr('first_observation'))))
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
                      Icon(Icons.chevron_right,color:C.gold),
                      if(row['plant_entry_id'] is int)Icon(Icons.link,color:C.blue,size:14)
                    ]),
                    onTap:()=>open(row)
                  ));
              })
          ]
        ]);
      })),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>open(),backgroundColor:C.gold,foregroundColor:C.black,icon:Icon(Icons.add),label:Text(tr('record_finding'))),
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
  void reload()=>setState(()=>future=EntryRepository.instance.all(kind:'Material'));
  String _normalizeSearch(String value)=>value.toLowerCase()
    .replaceAll('ä','a').replaceAll('ö','o').replaceAll('ü','u')
    .replaceAll('ß','ss').replaceAll('é','e').replaceAll('è','e');
  bool _matchesGroup(String? actual,String selected) {
    final value=(actual??'').trim().toLowerCase();
    final aliases=<String,List<String>>{
      'Pflanzen & Kräuter':['Kräuter und Wildpflanzen','Blüten, Blätter und Zierpflanzen','Bäume und Sträucher','Wurzeln und Rinden'],
      'Gewürze & Samen':['Gewürze und Küchenpflanzen','Früchte, Beeren und Samen'],
      'Blüten, Wurzeln & Rinden':['Blüten, Blätter und Zierpflanzen','Wurzeln und Rinden'],
      'Harze, Moose & Pilze':['Harze und Räucherstoffe','Moose, Flechten und Pilze'],
      'Bäume, Hölzer & Rinden':['Bäume und Sträucher','Wurzeln und Rinden'],
      'Steine & Mineralien':['Mineralien und Gesteine'],
      'Heilsteine & Kristalle':['Mineralien und Gesteine'],
      'Steine, Kristalle & Mineralien':['Mineralien und Gesteine'],
      'Erde, Sand & Ton':['Wachs, Salz, Erde und Naturmaterialien'],
      'Salze & Salzmischungen':['Wachs, Salz, Erde und Naturmaterialien'],
      'Räucherwerk & Räuchermischungen':['Harze und Räucherstoffe'],
      'Insekten & Häutungen':['Insekten und Spinnentiere'],
      'Spinnen & Spinnennetze':['Insekten und Spinnentiere'],
      'Spinnweben & Spinnennetze':['Insekten und Spinnentiere'],
      'Federn, Eier & Nester':['Federn, Knochen und tierische Naturfunde'],
      'Knochen, Zähne & Geweih':['Federn, Knochen und tierische Naturfunde'],
      'Wachs, Salz, Erde und Naturmaterialien':['Wachs, Salz, Erde und Naturmaterialien'],
    };
    return value==selected.toLowerCase() ||
      (aliases[selected]??const <String>[]).any((alias)=>value==alias.toLowerCase());
  }
  bool _matchesSearch(Map<String,Object?> entry){
    final term=_normalizeSearch(search.text.trim());
    if(term.isEmpty)return true;
    final haystack=['title','category','botanical_name','habitat','parts_used',
      'properties','season','body','notes','tags','intention','materials','method','safety','related','sources','traditional_uses','pairings','care','charging','wearing']
      .map((key)=>(entry[key] as String? ?? '')).join(' ');
    return _normalizeSearch(haystack).contains(term);
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(tr('material_lexicon')),actions:[
      IconButton(tooltip:'Neuer Lexikon-Eintrag',onPressed:_create,icon:const Icon(Icons.add))
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(14,12,14,8),child:ArchiveSearchField(controller:search,hintText:'Material, Stein, Muschel, Kraut oder Gewürz suchen …',onChanged:(_)=>setState((){}))),
        SizedBox(height:46,child:ListView(
          scrollDirection:Axis.horizontal,
          padding:const EdgeInsets.symmetric(horizontal:12,vertical:2),
          children:[_groupChip('Alle',null),...materialGroups.map((g)=>_groupChip(g,g))],
        )),
        Padding(padding:const EdgeInsets.fromLTRB(14,0,14,7),child:Align(alignment:Alignment.centerLeft,child:Text(
          search.text.trim().isEmpty?'Alle Materialien':'Suchergebnisse für „${search.text.trim()}“',
          style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18),
        ))),
        Expanded(child:FutureBuilder<List<Map<String,Object?>>>(
          future:future,builder:(context,snapshot){
            if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
            final rows=snapshot.data!.where((e)=>
              (selectedGroup==null||_matchesGroup(e['category'] as String?,selectedGroup!))&&_matchesSearch(e)).toList();
            if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),
              child:Column(mainAxisSize:MainAxisSize.min,children:[
                Icon(Icons.spa_outlined,color:C.gold,size:44),const SizedBox(height:12),
                Text(search.text.isEmpty?'Dein Lexikon ist noch leer':'Keine passenden Einträge gefunden',
                  textAlign:TextAlign.center,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
                const SizedBox(height:6),
                Text('Lege Pflanzen, Kräuter, Steine oder andere Materialien an und sammle dein Wissen an einem Ort.',
                  textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),
                const SizedBox(height:14),
                FilledButton.icon(onPressed:_create,icon:const Icon(Icons.add),label:Text(tr('first_entry')))
              ])));
            final grouped=<String,List<Map<String,Object?>>>{};
            for(final row in rows){
              final group=(row['category'] as String?)?.trim();
              final label=group==null||group.isEmpty?'Noch nicht kategorisiert':group;
              (grouped[label]??=<Map<String,Object?>>[]).add(row);
            }
            final groups=grouped.keys.toList()..sort((a,b)=>a.compareTo(b));
            return ListView(padding:const EdgeInsets.fromLTRB(14,4,14,20),children:[
              for(final group in groups)...[
                Padding(padding:const EdgeInsets.fromLTRB(2,12,2,8),child:Row(children:[
                  Icon(Icons.auto_awesome,color:C.gold,size:16),
                  const SizedBox(width:8),
                  Expanded(child:Text(group,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19))),
                  Text('${grouped[group]!.length}',style:TextStyle(color:C.blue,fontSize:11)),
                ])),
                for(final row in grouped[group]!)
                  Container(margin:const EdgeInsets.only(bottom:8),
                    decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
                      borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),
                    child:ListTile(
                      leading:Icon(Icons.eco_outlined,color:C.paleGold,size:26),
                      title:Text(row['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:18)),
                      subtitle:Text([row['botanical_name'],row['habitat'],if((row['season'] as String?)?.trim().isNotEmpty==true)'Saison: ${row['season']}'].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · '),style:TextStyle(color:C.blue,fontSize:11),maxLines:2,overflow:TextOverflow.ellipsis),
                      trailing:Icon(Icons.chevron_right,color:C.gold),
                      onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row))).then((_)=>reload()),
                    )),
              ]
            ]);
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
