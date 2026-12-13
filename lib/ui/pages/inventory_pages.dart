part of '../../main.dart';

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
    appBar:AppBar(title:Text(tr('consumption_history'))),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.all(15),children:[
        Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(widget.title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
            const SizedBox(height:5),Text(tr('consumption_intro'),style:TextStyle(color:C.blue,fontSize:12)),
          ])),
        const SizedBox(height:14),
        Text(tr('record_consumption'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
        TextField(controller:amount,decoration:InputDecoration(labelText:tr('amount_used'))),
        const SizedBox(height:9),
        OutlinedButton.icon(onPressed:()async{final picked=await showDatePicker(context:context,initialDate:usedAt,firstDate:DateTime(2000),lastDate:DateTime.now().add(const Duration(days:365)));if(picked!=null&&mounted)setState(()=>usedAt=picked);},icon:const Icon(Icons.calendar_today),label:Text('Datum: ${dateLabel(usedAt.toIso8601String())}')),
        const SizedBox(height:9),
        TextField(controller:note,minLines:2,maxLines:4,decoration:InputDecoration(labelText:tr('note_optional'),hintText:tr('use_for'))),
        const SizedBox(height:10),
        FilledButton.icon(onPressed:add,icon:const Icon(Icons.add),label:Text(tr('save_consumption'))),
        const SizedBox(height:20),OrnamentalDivider(),const SizedBox(height:12),
        Text(tr('past_consumption'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
        FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
          if(snapshot.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.all(16),child:Center(child:CircularProgressIndicator()));
          if(snapshot.hasError)return Text('Verlauf konnte nicht geladen werden: ${snapshot.error}');
          final rows=snapshot.data??[];
          if(rows.isEmpty)return Padding(padding:const EdgeInsets.symmetric(vertical:18),child:Text(tr('no_consumption'),style:TextStyle(color:C.blue)));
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
            trailing:Icon(Icons.chevron_right,color:C.muted),
            onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));if(mounted)await refresh();},
          ))
        ]
      ])
    );
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(tr('stock_overview')),actions:[IconButton(tooltip:'Aktualisieren',onPressed:refresh,icon:const Icon(Icons.refresh))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(snapshot.hasError)return Center(child:Text('Vorrat konnte nicht geladen werden: ${snapshot.error}'));
        final all=snapshot.data??[];
        final depleted=all.where((e)=>e['inventory']=='Aufgebraucht').toList();
        final low=all.where((e)=>e['inventory']=='Teilweise vorhanden').toList();
        final refill=all.where((e)=>(e['reorder_needed'] as int? ?? 0)==1).toList();
        final owned=all.where((e)=>e['inventory']=='Vorhanden').toList();
        return ListView(padding:const EdgeInsets.fromLTRB(0,0,0,14),children:[
          const IllustratedPageHeader(asset:'assets/illustrations/categories/inventory.png',title:'Mein Inventar',subtitle:'Vorhandene Materialien · knappe Bestände · Nachfüllliste'),
          Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.5))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(tr('your_stock'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:24)),
              const SizedBox(height:4),Text('${all.length} Materialien im Lexikon',style:TextStyle(color:C.blue,fontSize:12)),
              const SizedBox(height:13),
              Wrap(spacing:8,runSpacing:8,children:[
                _stockCount('Aufgebraucht',depleted.length,Icons.remove_shopping_cart_outlined),
                _stockCount('Teilweise',low.length,Icons.inventory_2_outlined),
                _stockCount('Vorhanden',owned.length,Icons.check_circle_outline),
                _stockCount('Nachfüllen',refill.length,Icons.shopping_basket_outlined),
              ])
            ])
          )),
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
    await EntryRepository.instance.save({'reorder_needed':0,'inventory':'Vorhanden'},id:row['id'] as int);
    await _refresh();
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("${row['title']??'Material'}: als vorhanden markiert.")));
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(tr('restock_list')),actions:[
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
          Text(tr('all_in_stock'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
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
  final String? filter; final String initialQuery; final bool initialFavoritesOnly;
  const CollectionPage({super.key,this.filter,this.initialQuery='',this.initialFavoritesOnly=false});
  @override State<CollectionPage> createState()=>_CollectionPageState();
}
class _CollectionPageState extends State<CollectionPage>{
  late String? kind=widget.filter;
  late final q=TextEditingController(text:widget.initialQuery);
  late bool favoritesOnly=widget.initialFavoritesOnly;
  late Future<List<Map<String,Object?>>> entriesFuture=EntryRepository.instance.all();
  String _normalize(String value)=>value.toLowerCase().replaceAll('ä','ae').replaceAll('ö','oe').replaceAll('ü','ue').replaceAll('ß','ss').replaceAll(RegExp(r'[^a-z0-9]+'),' ').trim();
  bool ownedOnly=false,wantedOnly=false,transferredOnly=false;
  @override void dispose(){q.dispose();super.dispose();}
  void _reloadEntries()=>setState(()=>entriesFuture=EntryRepository.instance.all());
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
    appBar:AppBar(title:Text(tr('collection')),actions:[IconButton(tooltip:'Wissenslandkarte',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const KnowledgeMapPage())),icon:const Icon(Icons.hub)),IconButton(onPressed:_new,icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[C.pageTop,C.black])),
      child:Column(children:[
        const IllustratedPageHeader(asset:'assets/illustrations/categories/collection.png',title:'Das Archiv',subtitle:'Alle gesammelten Einträge · Wissen · Materialien und Rituale'),
        Padding(padding:EdgeInsets.fromLTRB(14,4,14,12),child:Container(
          padding:EdgeInsets.all(12),
          decoration:BoxDecoration(color:C.panel.withValues(alpha:.8),
            borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.35))),
          child:Column(children:[
            TextField(controller:q,onChanged:(_)=>setState((){}),
              textInputAction:TextInputAction.search,
              decoration:InputDecoration(
                prefixIcon:const Icon(Icons.search),
                hintText:'Einfach einen Namen oder Begriff eingeben …',
                suffixIcon:q.text.isEmpty?null:IconButton(
                  tooltip:'Suche löschen',icon:const Icon(Icons.close),
                  onPressed:(){q.clear();setState((){});},
                ),
              )),
            const SizedBox(height:5),
            ExpansionTile(
              tilePadding:EdgeInsets.zero,
              childrenPadding:const EdgeInsets.only(top:4),
              leading:Icon(Icons.tune,color:C.gold,size:20),
              title:Text('Filter & Bereiche',style:TextStyle(color:C.paleGold,fontSize:13)),
              subtitle:Text('Optional – die Suche funktioniert auch ohne Filter.',style:TextStyle(color:C.blue,fontSize:10)),
              initiallyExpanded:false,
              children:[
                Wrap(spacing:6,runSpacing:4,children:[
                  FilterChip(label:Text(tr('favorites')),selected:favoritesOnly,onSelected:(v)=>setState(()=>favoritesOnly=v)),
                  FilterChip(label:Text(tr('owned')),selected:ownedOnly,onSelected:(v)=>setState(()=>ownedOnly=v)),
                  FilterChip(label:Text(tr('wishlist')),selected:wantedOnly,onSelected:(v)=>setState(()=>wantedOnly=v)),
                  FilterChip(label:Text(tr('in_grimoire')),selected:transferredOnly,onSelected:(v)=>setState(()=>transferredOnly=v)),
                ]),
                const SizedBox(height:7),
                DropdownButtonFormField<String?>(initialValue:kind,decoration:InputDecoration(labelText:tr('category_label')),
                  items:[DropdownMenuItem(value:null,child:Text(tr('all_areas'))),...kinds.map((k)=>DropdownMenuItem(value:k,child:Text(k)))],
                  onChanged:(v)=>setState(()=>kind=v)),
              ],
            ),
          ]))),
        Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:entriesFuture,builder:(context,s){
          if(!s.hasData)return const Center(child:CircularProgressIndicator());
          final query=_normalize(q.text);
          final filtered=s.data!.where((r){
            final kindMatches=kind==null||(r['kind']??'').toString().toLowerCase()==kind!.toLowerCase();
            final searchable=_normalize(r.values.where((v)=>v!=null).map((v)=>v.toString()).join(' '));
            final terms=query.split(' ').where((part)=>part.isNotEmpty);
            final queryMatches=query.isEmpty||terms.every((term)=>searchable.contains(term));
            return kindMatches&&queryMatches&&
            (!favoritesOnly || (r['favorite'] as int? ?? 0)==1) &&
            (!ownedOnly || r['inventory']=='Vorhanden') &&
            (!wantedOnly || r['inventory']=='Wunschliste') &&
            (!transferredOnly || (r['transferred'] as int? ?? 0)==1);
          }).toList();
          if(filtered.isEmpty)return Center(child:Padding(padding:EdgeInsets.all(28),
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              Icon(Icons.auto_stories,color:C.gold,size:42),SizedBox(height:12),
              Text(tr('no_matching_entries'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:18)),
              SizedBox(height:6),Text(tr('adjust_filters'),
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
                subtitle:Text("${r['kind']} · ${r['category']??''} · ${r['status']??'Gesammelt'}",
                  style:TextStyle(color:C.blue,fontSize:11)),
                onTap:()=>_edit(r),
                trailing:IconButton(icon:Icon(Icons.delete_outline,color:C.muted),onPressed:()async{
                  final confirmed=await confirmPermanentDelete(context,title:'Eintrag löschen?',message:'„${r['title']}“ und seine zugehörigen Verknüpfungen werden dauerhaft gelöscht. Beobachtungsnotizen bleiben erhalten.');
                  if(!confirmed||!mounted)return;
                  await EntryRepository.instance.delete(r['id'] as int);
                  if(mounted)_reloadEntries();
                }),
              ))).toList());
        })),
      ])),
  );
  Future<void> _new()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage()));_reloadEntries();CompendiumWidgetService.instance.refresh();}
  Future<void> _edit(Map<String,Object?> r)async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:r)));_reloadEntries();CompendiumWidgetService.instance.refresh();}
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
