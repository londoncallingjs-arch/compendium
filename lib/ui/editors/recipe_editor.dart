part of '../../main.dart';

class RecipeEditorPage extends StatefulWidget{final Map<String,Object?>? row;const RecipeEditorPage({super.key,this.row});@override State<RecipeEditorPage> createState()=>_RecipeEditorPageState();}
class _RecipeEditorPageState extends State<RecipeEditorPage>{
  bool _hasUnsavedChanges = false;
  bool _skipUnsavedGuard = false;
  void _markDirty() { if (!_hasUnsavedChanges) setState(() => _hasUnsavedChanges = true); }
  late final title=TextEditingController(text:widget.row?['title'] as String? ?? '');
  late final imageAsset=TextEditingController(text:widget.row?['image_asset'] as String? ?? '');
  late final purpose=TextEditingController(text:widget.row?['purpose'] as String? ?? '');
  late final bestTime=TextEditingController(text:widget.row?['best_time'] as String? ?? '');
  late final moonPhase=TextEditingController(text:widget.row?['moon_phase'] as String? ?? '');
  late final weekday=TextEditingController(text:widget.row?['weekday'] as String? ?? '');
  late final festival=TextEditingController(text:widget.row?['festival'] as String? ?? '');
  late final ingredients=TextEditingController(text:widget.row?['ingredients'] as String? ?? '');
  late final method=TextEditingController(text:widget.row?['method'] as String? ?? '');
  late final preparation=TextEditingController(text:widget.row?['preparation_time'] as String? ?? '');
  late final steeping=TextEditingController(text:widget.row?['steeping_time'] as String? ?? '');
  late final shelfLife=TextEditingController(text:widget.row?['shelf_life'] as String? ?? '');
  late final storage=TextEditingController(text:widget.row?['storage'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late final sources=TextEditingController(text:widget.row?['sources'] as String? ?? '');
  late String type=widget.row?['recipe_type'] as String? ?? recipeTypes.first;
  List<int> selectedEntryIds=[];
  List<int> selectedSourceIds=[];
  bool saving=false;
  late Future<void> sourcesLoadFuture;
  late Future<List<Map<String,Object?>>> materialEntries=EntryRepository.instance.all(kind:'Material');
  @override void initState(){super.initState();try{selectedEntryIds=(jsonDecode(widget.row?['ingredient_entry_ids'] as String? ?? '[]') as List).whereType<int>().toList();}catch(_){selectedEntryIds=[];}sourcesLoadFuture=_loadLinkedSources();}
  Future<void> _loadLinkedSources()async{
    final id=widget.row?['id'] as int?;
    if(id==null)return;
    final rows=await SourceRepository.instance.sourcesForTarget('recipe',id);
    if(mounted)setState(()=>selectedSourceIds=rows.map((r)=>r['id'] as int).toList());
  }
  Future<void> _chooseRecipeImage() async {
    final choice = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(
      child: Wrap(children: [
        ListTile(leading: const Icon(Icons.photo_library_outlined), title: const Text('Eigenes Foto aus der Galerie'), onTap: () => Navigator.pop(ctx, 'gallery')),
        ListTile(leading: const Icon(Icons.local_florist_outlined), title: const Text('Hinterlegte Illustration auswählen'), onTap: () => Navigator.pop(ctx, 'illustrations')),
        ListTile(leading: const Icon(Icons.delete_outline), title: const Text('Bild entfernen'), onTap: () => Navigator.pop(ctx, 'remove')),
      ]),
    ));
    if (choice == null || !mounted) return;
    if (choice == 'remove') {
      setState(() => imageAsset.clear()); _markDirty(); return;
    }
    if (choice == 'illustrations') {
      const assets = <String>[
        'assets/illustrations/categories/recipes.png',
        'assets/illustrations/categories/materials.png',
        'assets/illustrations/categories/workshop.png',
        'assets/illustrations/categories/recipes.png',
      ];
      final selected = await showDialog<String>(context: context, builder: (ctx) => SimpleDialog(
        title: const Text('Grimoire-Illustrationen'),
        children: assets.map((asset) => SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, asset),
          child: Row(children: [const Icon(Icons.spa_outlined, color: Colors.amber), const SizedBox(width: 10), Expanded(child: Text(asset.split('/').last.replaceAll('_', ' ')))]),
        )).toList(),
      ));
      if (selected != null && mounted) { setState(() => imageAsset.text = selected); _markDirty(); }
      return;
    }
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 88, maxWidth: 1800);
    if (picked == null || !mounted) return;
    final directory = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(directory.path, 'recipe_images'));
    await folder.create(recursive: true);
    final extension = p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
    final target = p.join(folder.path, 'recipe_${DateTime.now().microsecondsSinceEpoch}$extension');
    await File(picked.path).copy(target);
    if (mounted) { setState(() => imageAsset.text = target); _markDirty(); }
  }

  Future<void> _chooseSources()async{
    final rows=await SourceRepository.instance.sources();
    if(!mounted)return;
    final selected=Set<int>.from(selectedSourceIds);
    final result=await showDialog<List<int>>(context:context,builder:(dialogContext){
      var query='';
      return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(
        title:Text(tr('assign_sources')),
        content:SizedBox(width:420,height:460,child:Column(children:[
          TextField(decoration:InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Quellen durchsuchen ...'),onChanged:(v)=>setDialogState(()=>query=v.toLowerCase())),
          const SizedBox(height:8),
          Expanded(child:ListView(children:rows.where((r)=>query.isEmpty||['title','author','tradition','source_type'].any((k)=>((r[k] as String?)??'').toLowerCase().contains(query))).map((r){
            final id=r['id'] as int;
            return CheckboxListTile(value:selected.contains(id),title:Text(r['title'] as String),subtitle:Text([r['source_type'],r['author'],r['tradition']].where((v)=>v!=null&&v.toString().isNotEmpty).join(' · ')),onChanged:(v)=>setDialogState(()=>v==true?selected.add(id):selected.remove(id)));
          }).toList()))
        ])),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text(tr('cancel'))),FilledButton(onPressed:()=>Navigator.pop(dialogContext,selected.toList()),child:Text('Übernehmen (${selected.length})'))]
      ));
    });
    if(result!=null&&mounted){setState(()=>selectedSourceIds=result);_markDirty();}
  }
  Future<void> addMissingToReplenishment(List<Map<String,Object?>> missing)async{
    var added=0;
    var alreadyListed=0;
    for(final entry in missing){
      final id=entry['id'] as int;
      if((entry['reorder_needed'] as int? ?? 0)==1){alreadyListed++;continue;}
      await EntryRepository.instance.save({'reorder_needed':1},id:id);
      added++;
    }
    if(!mounted)return;
    setState(()=>materialEntries=EntryRepository.instance.all(kind:'Material'));
    final message=added==0
      ? 'Alle fehlenden Zutaten stehen bereits auf deiner Nachfüllliste.'
      : '$added ${added==1?'Zutat wurde':'Zutaten wurden'} zur Nachfüllliste hinzugefügt${alreadyListed>0?' · $alreadyListed bereits enthalten':''}.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
  }
  Future<void> chooseMaterials()async{
    final entries=await materialEntries;
    if(!mounted)return;
    final selected=Set<int>.from(selectedEntryIds);
    final result=await showDialog<List<int>>(context:context,builder:(dialogContext){
      var query='';
      return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(
        title:Text(tr('choose_materials')),
        content:SizedBox(width:420,height:460,child:Column(children:[
          TextField(decoration:InputDecoration(prefixIcon:Icon(Icons.search),hintText:tr('search_materials')),onChanged:(v)=>setDialogState(()=>query=v.toLowerCase())),
          const SizedBox(height:8),
          Expanded(child:ListView(children:entries.where((e)=>query.isEmpty||['title','category','botanical_name'].any((k)=>((e[k] as String?)??'').toLowerCase().contains(query))).map((entry){
            final id=entry['id'] as int;
            return CheckboxListTile(value:selected.contains(id),title:Text(entry['title'] as String),subtitle:Text((entry['category'] as String?)??'Material'),onChanged:(checked)=>setDialogState(()=>checked==true?selected.add(id):selected.remove(id)));
          }).toList()))
        ])),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text(tr('cancel'))),FilledButton(onPressed:()=>Navigator.pop(dialogContext,selected.toList()),child:Text('Übernehmen (${selected.length})'))]
      ));
    });
    if(result!=null&&mounted){setState(()=>selectedEntryIds=result);_markDirty();}
  }
  @override void dispose(){for(final c in [title,imageAsset,purpose,bestTime,moonPhase,weekday,festival,ingredients,method,preparation,steeping,shelfLife,storage,notes,sources]){c.dispose();}super.dispose();}
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(top:11),child:TextField(controller:c,minLines:lines,maxLines:lines==1?2:lines,onChanged:(_)=>_markDirty(),decoration:InputDecoration(labelText:label)));
  Widget panel(String heading,String subtitle,IconData icon,List<Widget> children)=>Container(margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(14),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.4))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon,color:C.paleGold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(heading,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))]))]),const Divider(),...children]));
  @override Widget build(BuildContext context)=>UnsavedChangesGuard(hasUnsavedChanges:_hasUnsavedChanges&&!_skipUnsavedGuard,child:Scaffold(appBar:AppBar(title:Text(widget.row==null?tr('new_recipe'):tr('edit_recipe')),actions:[if(widget.row!=null)IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{final ok=await confirmPermanentDelete(context,title:'Rezept löschen?',message:'Das Rezept und seine Quellenverknüpfungen werden dauerhaft gelöscht.');if(ok&&mounted){await RecipeRepository.instance.deleteRecipe(widget.row!['id'] as int);if(mounted){setState(()=>_skipUnsavedGuard=true);WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)Navigator.pop(context);});}}})]),body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
    panel(tr('recipe_basics'),tr('blend_purpose'),Icons.auto_awesome,[DropdownButtonFormField<String>(initialValue:type,decoration:InputDecoration(labelText:tr('recipe_area')),items:recipeTypes.map((t)=>DropdownMenuItem(value:t,child:Text(t))).toList(),onChanged:(v){setState(()=>type=v??type);_markDirty();}),field(title,tr('recipe_name')),Container(margin:const EdgeInsets.only(top:10),padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(13),border:Border.all(color:C.gold.withValues(alpha:.35))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Rezeptbild',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:17)),if(imageAsset.text.trim().isNotEmpty)Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Text(imageAsset.text.split('/').last,style:TextStyle(color:C.blue,fontSize:11))),Wrap(spacing:8,children:[OutlinedButton.icon(onPressed:_chooseRecipeImage,icon:const Icon(Icons.add_photo_alternate_outlined),label:const Text('Bild auswählen')),if(imageAsset.text.trim().isNotEmpty)TextButton.icon(onPressed:(){setState(()=>imageAsset.clear());_markDirty();},icon:const Icon(Icons.delete_outline),label:const Text('Entfernen'))])])),if(type!='Ritual-Rezept')field(purpose,'Wofür ist das Rezept gedacht? / Bedeutung und Zuordnung',lines:3)]),
    if(type=='Ritual-Rezept')panel('Ritualplanung','Absicht und passender Zeitpunkt',Icons.nightlight_round,[
      field(purpose,'Absicht / Ziel des Rituals',lines:3),
      field(bestTime,'Bester Zeitpunkt / Tageszeit'),
      DropdownButtonFormField<String>(initialValue:const ['Neumond','Zunehmender Mond','Erstes Viertel','Zunehmender Dreiviertelmond','Vollmond','Abnehmender Dreiviertelmond','Letztes Viertel','Abnehmender Mond','Kein bestimmter Mondstand'].contains(moonPhase.text)?moonPhase.text:null,decoration:const InputDecoration(labelText:'Mondphase'),items:const ['Neumond','Zunehmender Mond','Erstes Viertel','Zunehmender Dreiviertelmond','Vollmond','Abnehmender Dreiviertelmond','Letztes Viertel','Abnehmender Mond','Kein bestimmter Mondstand'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){moonPhase.text=v??'';_markDirty();}),
      DropdownButtonFormField<String>(initialValue:const ['Montag','Dienstag','Mittwoch','Donnerstag','Freitag','Samstag','Sonntag','Beliebig'].contains(weekday.text)?weekday.text:null,decoration:const InputDecoration(labelText:'Wochentag'),items:const ['Montag','Dienstag','Mittwoch','Donnerstag','Freitag','Samstag','Sonntag','Beliebig'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){weekday.text=v??'';_markDirty();}),
      field(festival,'Fest / Jahreskreis (optional)'),
    ]),
    panel('Zutaten','Mengen, Einheiten und Bestandteile',Icons.spa_outlined,[
      Text(tr('lexicon_ingredients'),style:TextStyle(color:C.paleGold,fontSize:14)),
      Text('Wähle vorhandene Pflanzen, Gewürze, Öle, Salze, Steine oder andere Materialien aus deinem Archiv.',style:TextStyle(color:C.blue,fontSize:11)),
      const SizedBox(height:8),
      if(selectedEntryIds.isNotEmpty)FutureBuilder<List<Map<String,Object?>>>(future:materialEntries,builder:(context,snapshot){
        final rows=snapshot.data??[];
        final selectedRows=rows.where((e)=>selectedEntryIds.contains(e['id'])).toList();
        final available=selectedRows.where((e)=>e['inventory']=='Besitze ich'||e['inventory']=='Teilweise vorhanden').toList();
        final missing=selectedRows.where((e)=>e['inventory']=='Aufgebraucht'||e['inventory']=='Möchte ich haben').toList();
        final unknown=selectedRows.where((e)=>e['inventory']==null||e['inventory']=='Unbekannt').toList();
        return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Wrap(spacing:6,runSpacing:5,children:selectedRows.map((e)=>InputChip(label:Text(e['title'] as String),onPressed:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:e)));if(mounted)setState(()=>materialEntries=EntryRepository.instance.all(kind:'Material'));},onDeleted:(){setState(()=>selectedEntryIds.remove(e['id'] as int));_markDirty();})).toList()),
          const SizedBox(height:10),
          Container(width:double.infinity,padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(13),border:Border.all(color:C.gold.withValues(alpha:.3))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Row(children:[Icon(Icons.fact_check_outlined,color:C.paleGold,size:19),const SizedBox(width:8),Text(tr('availability'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:17))]),
              const SizedBox(height:8),
              Row(children:[Expanded(child:Text(tr('present_partial'),style:TextStyle(color:C.cream,fontSize:12))),Text('${available.length}',style:TextStyle(color:const Color(0xFF9BC49A),fontWeight:FontWeight.w700))]),
              Row(children:[Expanded(child:Text(tr('missing_used'),style:TextStyle(color:C.cream,fontSize:12))),Text('${missing.length}',style:TextStyle(color:const Color(0xFFE59A91),fontWeight:FontWeight.w700))]),
              Row(children:[Expanded(child:Text(tr('unknown_stock'),style:TextStyle(color:C.cream,fontSize:12))),Text('${unknown.length}',style:TextStyle(color:C.blue,fontWeight:FontWeight.w700))]),
              const SizedBox(height:7),
              if(missing.isNotEmpty)...[
                Text(tr('missing_ingredients'),style:TextStyle(color:C.paleGold,fontSize:12,fontWeight:FontWeight.w600)),
                ...missing.map((e)=>Text('• ${e['title']} · ${e['inventory']}',style:TextStyle(color:const Color(0xFFE59A91),fontSize:11))),
                const SizedBox(height:9),
                SizedBox(width:double.infinity,child:OutlinedButton.icon(
                  onPressed:()=>addMissingToReplenishment(missing),
                  icon:const Icon(Icons.playlist_add),
                  label:Text(tr('add_missing_restock')),
                )),
              ],
              if(unknown.isNotEmpty)...[
                const SizedBox(height:5),Text(tr('check_later'),style:TextStyle(color:C.blue,fontSize:11,fontWeight:FontWeight.w600)),
                ...unknown.map((e)=>Text('• ${e['title']}',style:TextStyle(color:C.blue,fontSize:11))),
              ],
              if(selectedRows.isNotEmpty&&missing.isEmpty&&unknown.isEmpty)
                Text(tr('all_ingredients_present'),style:TextStyle(color:const Color(0xFF9BC49A),fontSize:11)),
              const SizedBox(height:5),
              Text('Die Prüfung basiert auf deinen Bestandsangaben. Mengen und Rezeptbedarf werden nicht automatisch verrechnet.',style:TextStyle(color:C.muted,fontSize:10)),
            ])
          ),
        ]);
      }),
      OutlinedButton.icon(onPressed:chooseMaterials,icon:const Icon(Icons.library_add),label:const Text('Aus Materiallexikon auswählen')),
      field(ingredients,'Menge, Einheit und besondere Hinweise (z. B. 2 TL, getrocknet)',lines:5)
    ]),
    panel('Herstellung','Schritt für Schritt dokumentieren',Icons.auto_awesome_motion,[field(method,type=='Spelljars'?'Herstellung / Befüllen / Verschließen / Aktivierung (Schichtaufbau optional)':'Herstellungsschritte / Reihenfolge / Hinweise',lines:8),field(preparation,'Vorbereitungs- oder Herstellungszeit'),field(steeping,type=='Öle'?'Ansatz- / Ziehzeit':'Trocken-, Reife- oder Ruhezeit')]),
    panel('Aufbewahrung','Haltbarkeit und Lagerung festhalten',Icons.inventory_2_outlined,[field(shelfLife,'Haltbarkeit / empfohlenes Verbrauchsdatum'),field(storage,'Aufbewahrung / Behälter / Lagerbedingungen',lines:3)]),
    panel('Überlieferung & Notizen','Eigene Bedeutungen und Quellen',Icons.auto_stories,[field(notes,'Persönliche Notizen / Traditionen / Symbolik',lines:5),field(sources,'Zusätzliche Quellenangaben / freie Links',lines:3),const SizedBox(height:8),Text(tr('linked_sources'),style:TextStyle(color:C.paleGold,fontSize:13)),Text('Ordne Bücher, Webseiten, Videos und Überlieferungen direkt diesem Rezept zu.',style:TextStyle(color:C.blue,fontSize:11)),if(selectedSourceIds.isNotEmpty)FutureBuilder<List<Map<String,Object?>>>(future:SourceRepository.instance.sources(),builder:(context,snapshot){final rows=snapshot.data??[];final chosen=rows.where((r)=>selectedSourceIds.contains(r['id'])).toList();return Wrap(spacing:6,runSpacing:5,children:chosen.map((r)=>InputChip(label:Text(r['title'] as String),onDeleted:(){setState(()=>selectedSourceIds.remove(r['id'] as int));_markDirty();})).toList());}),if(selectedSourceIds.isEmpty)Text('Noch keine Archivquellen verknüpft.',style:TextStyle(color:C.muted,fontSize:11)),OutlinedButton.icon(onPressed:_chooseSources,icon:const Icon(Icons.library_add),label:Text('Quellenarchiv durchsuchen (${selectedSourceIds.length})'))]),
    FilledButton.icon(onPressed:saving?null:save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:Text(saving?'Wird gespeichert ...':tr('save_recipe')))
  ]))));
  Future<void> save()async{
    if(saving)return;
    if(title.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Rezeptnamen eingeben.')));return;}
    setState(()=>saving=true);
    try{
      await sourcesLoadFuture;
      if(!mounted)return;
      await RecipeRepository.instance.saveRecipe({'title':title.text.trim(),'image_asset':imageAsset.text.trim(),'recipe_type':type,'purpose':purpose.text.trim(),'best_time':bestTime.text.trim(),'moon_phase':moonPhase.text.trim(),'weekday':weekday.text.trim(),'festival':festival.text.trim(),'ingredients':ingredients.text,'method':method.text,'preparation_time':preparation.text,'steeping_time':steeping.text,'shelf_life':shelfLife.text,'storage':storage.text,'notes':notes.text,'sources':sources.text,'ingredient_entry_ids':jsonEncode(selectedEntryIds)},id:widget.row?['id'] as int?,sourceIds:selectedSourceIds);
      _hasUnsavedChanges=false;
      if(mounted){setState(()=>_skipUnsavedGuard=true);WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)Navigator.pop(context);});}
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Rezept konnte nicht gespeichert werden: $e')));
    }finally{
      if(mounted)setState(()=>saving=false);
    }
  }
}
