part of '../../main.dart';

class MediaRecipePage extends StatefulWidget {
  const MediaRecipePage({super.key});
  @override State<MediaRecipePage> createState()=>_MediaRecipePageState();
}
class _MediaRecipePageState extends State<MediaRecipePage> {
  final link=TextEditingController(),title=TextEditingController(),creator=TextEditingController(),purpose=TextEditingController(),bestTime=TextEditingController(),moon=TextEditingController(),weekday=TextEditingController(),festival=TextEditingController(),ingredients=TextEditingController(),method=TextEditingController(),transcript=TextEditingController(),physicalNote=TextEditingController(),query=TextEditingController();
  String platform='Manuell',filter='all';
  bool busy=false;
  List<Map<String,Object?>> recipes=[],entries=[];
  Set<int> selectedEntries={};
  @override void initState(){super.initState();_load();}
  @override void dispose(){for(final c in [link,title,creator,purpose,bestTime,moon,weekday,festival,ingredients,method,transcript,physicalNote,query]){c.dispose();}super.dispose();}
  Future<void> _load()async{
    final data=await Future.wait([MediaRecipeService.instance.recipes(filter:filter,query:query.text),EntryRepository.instance.all(kind:'Material')]);
    if(mounted)setState((){recipes=data[0];entries=data[1];});
  }
  void _structureLocally(){
    final raw=transcript.text.trim();
    if(raw.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte zuerst ein extern erstelltes Transkript einfügen.')));
      return;
    }
    final lines=raw.split(RegExp(r'\\r?\\n')).map((e)=>e.trim()).where((e)=>e.isNotEmpty).toList();
    final ingredientHeading=RegExp(r'^(zutaten|materialien|du brauchst|was du brauchst|ingredients)\\s*:?
    final result=await showDialog<Set<int>>(context:context,builder:(ctx){final selected=Set<int>.from(selectedEntries);return StatefulBuilder(builder:(ctx,setLocal)=>AlertDialog(title:const Text('Bestandsmaterialien verknüpfen'),content:SizedBox(width:380,height:420,child:ListView(children:entries.map((e){final id=e['id'] as int;return CheckboxListTile(value:selected.contains(id),title:Text(e['title'] as String),subtitle:Text((e['category']??'').toString(),style:TextStyle(color:C.blue)),onChanged:(v)=>setLocal(()=>v==true?selected.add(id):selected.remove(id)));}).toList())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,selected),child:const Text('Übernehmen'))]));});
    if(result!=null)setState(()=>selectedEntries=result);
  }
  Future<void> _saveRecipe()async{
    if(title.text.trim().isEmpty||(transcript.text.trim().isEmpty&&ingredients.text.trim().isEmpty&&method.text.trim().isEmpty)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel und Zutaten, Anleitung oder ein Transkript eintragen.')));return;}
    setState(()=>busy=true);
    try{
      final added=DateTime.now().toIso8601String();
      final url=link.text.trim();
      int? sourceId;
      if(url.isNotEmpty){
        final found=await SourceRepository.instance.sourcesByUrl(url);
        if(found.isNotEmpty)sourceId=found.first['id'] as int;
        else sourceId=await SourceRepository.instance.saveSource({'title':title.text.trim(),'source_type':platform,'author':creator.text.trim(),'url':url,'tradition':'Video-Rezept','locator':'Importiert am $added','notes':'Ursprünglicher Videobeitrag','original_text':transcript.text});
      }
      final values=<String,Object?>{
        'title':title.text.trim(),'recipe_type':'Ritual-Rezept','purpose':purpose.text.trim(),
        'ingredients':ingredients.text.trim(),'method':method.text.trim().isEmpty?transcript.text.trim():method.text.trim(),
        'preparation_time':'','steeping_time':'','shelf_life':'','storage':'','notes':'',
        'sources':url,'ingredient_entry_ids':jsonEncode(selectedEntries.toList()),
        'best_time':bestTime.text.trim(),'moon_phase':moon.text.trim(),'weekday':weekday.text.trim(),'festival':festival.text.trim(),
        'platform':platform,'creator':creator.text.trim(),'original_url':url,'added_at':added,
        'transcript':transcript.text.trim(),'transferred_at':null,'physical_note':'',
      };
      final id=await RecipeRepository.instance.saveRecipe(values,sourceIds:sourceId==null?[]:[sourceId]);
      title.clear();creator.clear();purpose.clear();bestTime.clear();moon.clear();weekday.clear();festival.clear();ingredients.clear();method.clear();transcript.clear();link.clear();selectedEntries.clear();
      if(mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Ritual-Rezept #$id gespeichert.')));await _load();}
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Speichern fehlgeschlagen: $e')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> _transfer(Map<String,Object?> recipe)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeDetailPage(recipe:recipe)));
    await _load();
  }
  Widget _field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:9),child:TextField(controller:c,maxLines:lines,decoration:InputDecoration(labelText:label)));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Rezeptarchiv')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
      const IllustratedPageHeader(asset:'assets/illustrations/categories/recipes.png',title:'Video-Rezepte',subtitle:'Manuell übernommene Rezepte · Quellen · strukturierte Rezeptkarten'),
      Text('Rezept ins Compendium übernehmen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
      Text('Transkribiere Videos bei Bedarf außerhalb der App und füge den Text hier ein. Compendium führt keine kostenpflichtigen KI- oder Transkriptionsaufrufe aus.',style:TextStyle(color:C.blue,fontSize:12)),
      const SizedBox(height:12),
      _field(link,'Original-Link (optional)'),
      const SizedBox(height:13),
      _field(title,'Rezepttitel *'),_field(creator,'Creator / Kanalname'),_field(purpose,'Intention',lines:2),
      Row(children:[Expanded(child:_field(bestTime,'Bester Zeitpunkt')),Expanded(child:_field(moon,'Mondphase'))]),
      Row(children:[Expanded(child:_field(weekday,'Wochentag')),Expanded(child:_field(festival,'Fest / Jahreskreis'))]),
      _field(ingredients,'Zutaten / Materialien',lines:3),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:_chooseMaterials,icon:const Icon(Icons.inventory_2_outlined),label:Text('Bestand verknüpfen (${selectedEntries.length})'))),
      _field(method,'Strukturierte Schritt-für-Schritt-Anleitung',lines:5),
      _field(transcript,'Extern erstelltes Transkript (optional)',lines:6),
      OutlinedButton.icon(onPressed:busy?null:_structureLocally,icon:const Icon(Icons.auto_awesome_outlined),label:const Text('Transkript kostenlos lokal sortieren')),
      Text('Herkunft wird beim Speichern mit Datum, Plattform, Creator und Original-Link dokumentiert.',style:TextStyle(color:C.muted,fontSize:11)),
      const SizedBox(height:9),
      FilledButton.icon(onPressed:busy?null:_saveRecipe,icon:busy?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:const Text('Als Ritual-Rezept speichern')),
      const Divider(height:30),
      Text('Deine Video-Rezepte',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:22)),
      TextField(controller:query,onChanged:(_)=>_load(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Rezepte durchsuchen')),
      const SizedBox(height:8),
      SegmentedButton<String>(segments:const [ButtonSegment(value:'all',label:Text('Alle')),ButtonSegment(value:'open',label:Text('Offen')),ButtonSegment(value:'transferred',label:Text('Übertragen'))],selected:{filter},onSelectionChanged:(v){setState(()=>filter=v.first);_load();}),
      const SizedBox(height:8),
      FutureBuilder<List<Map<String,Object?>>>(future:MediaRecipeService.instance.recipes(filter:filter,query:query.text),builder:(ctx,s){
        final rows=s.data??[];
        if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(rows.isEmpty)return Text('Noch keine passenden Rezepte.',style:TextStyle(color:C.muted));
        return Column(children:rows.map((r)=>Card(child:ExpansionTile(title:Text(r['title'] as String,style:TextStyle(color:C.paleGold)),subtitle:Text('${r['platform']??'Quelle unbekannt'} · ${r['creator']??''}',style:TextStyle(color:C.blue,fontSize:11)),children:[
          ListTile(leading:const Icon(Icons.auto_stories),title:const Text('Vollständige Grimoire-Ansicht öffnen'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeDetailPage(recipe:r)))),
          
          if((r['purpose'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Intention'),subtitle:Text(r['purpose'] as String)),
          if((r['best_time'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Bester Zeitpunkt'),subtitle:Text([r['best_time'],r['moon_phase'],r['weekday'],r['festival']].where((x)=>x!=null&&x.toString().isNotEmpty).join(' · '))),
          ListTile(title:const Text('Zutaten / Materialien'),subtitle:Text(r['ingredients'] as String? ?? '')),
          ListTile(title:const Text('Anleitung'),subtitle:Text(r['method'] as String? ?? '')),
          ListTile(title:const Text('Herkunft'),subtitle:Text('${r['creator']??''} · ${r['platform']??''}\n${r['original_url']??''}\nHinzugefügt: ${r['added_at']??r['created']??''}')),
          if((r['transferred_at'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Ins physische Grimoire übertragen'),subtitle:Text('${r['transferred_at']} · ${r['physical_note']??''}')),
          Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>_transfer(r),icon:Icon(Icons.menu_book),label:Text((r['transferred_at'] as String? ?? '').isEmpty?'Als übertragen markieren':'Übertragungsnotiz bearbeiten'))),
        ]))).toList());
      }),
    ])),
  );
}
,caseSensitive:false);
    final stepHeading=RegExp(r'^(zubereitung|anleitung|vorgehen|schritte|so geht.s|herstellung|methode)\\s*:?
    final result=await showDialog<Set<int>>(context:context,builder:(ctx){final selected=Set<int>.from(selectedEntries);return StatefulBuilder(builder:(ctx,setLocal)=>AlertDialog(title:const Text('Bestandsmaterialien verknüpfen'),content:SizedBox(width:380,height:420,child:ListView(children:entries.map((e){final id=e['id'] as int;return CheckboxListTile(value:selected.contains(id),title:Text(e['title'] as String),subtitle:Text((e['category']??'').toString(),style:TextStyle(color:C.blue)),onChanged:(v)=>setLocal(()=>v==true?selected.add(id):selected.remove(id)));}).toList())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,selected),child:const Text('Übernehmen'))]));});
    if(result!=null)setState(()=>selectedEntries=result);
  }
  Future<void> _saveRecipe()async{
    if(title.text.trim().isEmpty||(transcript.text.trim().isEmpty&&ingredients.text.trim().isEmpty&&method.text.trim().isEmpty)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel und Zutaten, Anleitung oder ein Transkript eintragen.')));return;}
    setState(()=>busy=true);
    try{
      final added=DateTime.now().toIso8601String();
      final url=link.text.trim();
      int? sourceId;
      if(url.isNotEmpty){
        final found=await SourceRepository.instance.sourcesByUrl(url);
        if(found.isNotEmpty)sourceId=found.first['id'] as int;
        else sourceId=await SourceRepository.instance.saveSource({'title':title.text.trim(),'source_type':platform,'author':creator.text.trim(),'url':url,'tradition':'Video-Rezept','locator':'Importiert am $added','notes':'Ursprünglicher Videobeitrag','original_text':transcript.text});
      }
      final values=<String,Object?>{
        'title':title.text.trim(),'recipe_type':'Ritual-Rezept','purpose':purpose.text.trim(),
        'ingredients':ingredients.text.trim(),'method':method.text.trim().isEmpty?transcript.text.trim():method.text.trim(),
        'preparation_time':'','steeping_time':'','shelf_life':'','storage':'','notes':'',
        'sources':url,'ingredient_entry_ids':jsonEncode(selectedEntries.toList()),
        'best_time':bestTime.text.trim(),'moon_phase':moon.text.trim(),'weekday':weekday.text.trim(),'festival':festival.text.trim(),
        'platform':platform,'creator':creator.text.trim(),'original_url':url,'added_at':added,
        'transcript':transcript.text.trim(),'transferred_at':null,'physical_note':'',
      };
      final id=await RecipeRepository.instance.saveRecipe(values,sourceIds:sourceId==null?[]:[sourceId]);
      title.clear();creator.clear();purpose.clear();bestTime.clear();moon.clear();weekday.clear();festival.clear();ingredients.clear();method.clear();transcript.clear();link.clear();selectedEntries.clear();
      if(mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Ritual-Rezept #$id gespeichert.')));await _load();}
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Speichern fehlgeschlagen: $e')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> _transfer(Map<String,Object?> recipe)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeDetailPage(recipe:recipe)));
    await _load();
  }
  Widget _field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:9),child:TextField(controller:c,maxLines:lines,decoration:InputDecoration(labelText:label)));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Rezeptarchiv')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
      const IllustratedPageHeader(asset:'assets/illustrations/categories/recipes.png',title:'Video-Rezepte',subtitle:'Manuell übernommene Rezepte · Quellen · strukturierte Rezeptkarten'),
      Text('Rezept ins Compendium übernehmen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
      Text('Transkribiere Videos bei Bedarf außerhalb der App und füge den Text hier ein. Compendium führt keine kostenpflichtigen KI- oder Transkriptionsaufrufe aus.',style:TextStyle(color:C.blue,fontSize:12)),
      const SizedBox(height:12),
      _field(link,'Original-Link (optional)'),
      const SizedBox(height:13),
      _field(title,'Rezepttitel *'),_field(creator,'Creator / Kanalname'),_field(purpose,'Intention',lines:2),
      Row(children:[Expanded(child:_field(bestTime,'Bester Zeitpunkt')),Expanded(child:_field(moon,'Mondphase'))]),
      Row(children:[Expanded(child:_field(weekday,'Wochentag')),Expanded(child:_field(festival,'Fest / Jahreskreis'))]),
      _field(ingredients,'Zutaten / Materialien',lines:3),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:_chooseMaterials,icon:const Icon(Icons.inventory_2_outlined),label:Text('Bestand verknüpfen (${selectedEntries.length})'))),
      _field(method,'Strukturierte Schritt-für-Schritt-Anleitung',lines:5),
      _field(transcript,'Extern erstelltes Transkript (optional)',lines:6),
      Text('Herkunft wird beim Speichern mit Datum, Plattform, Creator und Original-Link dokumentiert.',style:TextStyle(color:C.muted,fontSize:11)),
      const SizedBox(height:9),
      FilledButton.icon(onPressed:busy?null:_saveRecipe,icon:busy?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:const Text('Als Ritual-Rezept speichern')),
      const Divider(height:30),
      Text('Deine Video-Rezepte',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:22)),
      TextField(controller:query,onChanged:(_)=>_load(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Rezepte durchsuchen')),
      const SizedBox(height:8),
      SegmentedButton<String>(segments:const [ButtonSegment(value:'all',label:Text('Alle')),ButtonSegment(value:'open',label:Text('Offen')),ButtonSegment(value:'transferred',label:Text('Übertragen'))],selected:{filter},onSelectionChanged:(v){setState(()=>filter=v.first);_load();}),
      const SizedBox(height:8),
      FutureBuilder<List<Map<String,Object?>>>(future:MediaRecipeService.instance.recipes(filter:filter,query:query.text),builder:(ctx,s){
        final rows=s.data??[];
        if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(rows.isEmpty)return Text('Noch keine passenden Rezepte.',style:TextStyle(color:C.muted));
        return Column(children:rows.map((r)=>Card(child:ExpansionTile(title:Text(r['title'] as String,style:TextStyle(color:C.paleGold)),subtitle:Text('${r['platform']??'Quelle unbekannt'} · ${r['creator']??''}',style:TextStyle(color:C.blue,fontSize:11)),children:[
          ListTile(leading:const Icon(Icons.auto_stories),title:const Text('Vollständige Grimoire-Ansicht öffnen'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeDetailPage(recipe:r)))),
          
          if((r['purpose'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Intention'),subtitle:Text(r['purpose'] as String)),
          if((r['best_time'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Bester Zeitpunkt'),subtitle:Text([r['best_time'],r['moon_phase'],r['weekday'],r['festival']].where((x)=>x!=null&&x.toString().isNotEmpty).join(' · '))),
          ListTile(title:const Text('Zutaten / Materialien'),subtitle:Text(r['ingredients'] as String? ?? '')),
          ListTile(title:const Text('Anleitung'),subtitle:Text(r['method'] as String? ?? '')),
          ListTile(title:const Text('Herkunft'),subtitle:Text('${r['creator']??''} · ${r['platform']??''}\n${r['original_url']??''}\nHinzugefügt: ${r['added_at']??r['created']??''}')),
          if((r['transferred_at'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Ins physische Grimoire übertragen'),subtitle:Text('${r['transferred_at']} · ${r['physical_note']??''}')),
          Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>_transfer(r),icon:Icon(Icons.menu_book),label:Text((r['transferred_at'] as String? ?? '').isEmpty?'Als übertragen markieren':'Übertragungsnotiz bearbeiten'))),
        ]))).toList());
      }),
    ])),
  );
}
,caseSensitive:false);
    final quantity=RegExp(r'(\\d+(?:[.,]\\d+)?\\s*(?:g|kg|ml|l|tl|el|tropfen|stücke|blatt|blätter|zweige|cm|mm|%)\\b|\\b(?:eine|einen|ein|zwei|drei|vier|fünf|etwas|少)\\b)',caseSensitive:false);
    final bullets=RegExp(r'^(?:[-*•▪]|\\d+[.)])\\s*');
    final ingredientsFound=<String>[],stepsFound=<String>[];
    var section='';
    for(final line in lines){
      if(ingredientHeading.hasMatch(line)){section='ingredients';continue;}
      if(stepHeading.hasMatch(line)){section='steps';continue;}
      if(RegExp(r'^(hinweis|achtung|warnung|tipp)\\s*:',caseSensitive:false).hasMatch(line))continue;
      final cleaned=line.replaceFirst(bullets,'').trim();
      if(cleaned.isEmpty)continue;
      if(section=='ingredients'||(section.isEmpty&&(bullets.hasMatch(line)||quantity.hasMatch(line)))){
        ingredientsFound.add(cleaned);
      }else if(section=='steps'||(bullets.hasMatch(line)&&stepsFound.isNotEmpty)){
        stepsFound.add(cleaned);
      }
    }
    if(title.text.trim().isEmpty){
      final candidate=lines.firstWhere((line)=>line.length>=4&&!ingredientHeading.hasMatch(line)&&!stepHeading.hasMatch(line),orElse:()=> '');
      if(candidate.isNotEmpty)title.text=candidate.replaceFirst(RegExp(r'^[#•*-]+\\s*'),'');
    }
    if(ingredientsFound.isNotEmpty&&ingredients.text.trim().isEmpty)ingredients.text=ingredientsFound.join('\\n');
    if(stepsFound.isNotEmpty&&method.text.trim().isEmpty)method.text=List.generate(stepsFound.length,(i)=>'${i+1}. ${stepsFound[i]}').join('\\n');
    if(method.text.trim().isEmpty)method.text=raw;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(ingredientsFound.isEmpty&&stepsFound.isEmpty?'Transkript übernommen. Es wurden keine eindeutigen Zutaten- oder Schrittlisten erkannt; der Originaltext bleibt als Anleitung erhalten.':'Transkript lokal sortiert. Bitte alle erkannten Zutaten und Schritte kontrollieren.')));
  }

  Future<void> _chooseMaterials()async{
    final result=await showDialog<Set<int>>(context:context,builder:(ctx){final selected=Set<int>.from(selectedEntries);return StatefulBuilder(builder:(ctx,setLocal)=>AlertDialog(title:const Text('Bestandsmaterialien verknüpfen'),content:SizedBox(width:380,height:420,child:ListView(children:entries.map((e){final id=e['id'] as int;return CheckboxListTile(value:selected.contains(id),title:Text(e['title'] as String),subtitle:Text((e['category']??'').toString(),style:TextStyle(color:C.blue)),onChanged:(v)=>setLocal(()=>v==true?selected.add(id):selected.remove(id)));}).toList())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,selected),child:const Text('Übernehmen'))]));});
    if(result!=null)setState(()=>selectedEntries=result);
  }
  Future<void> _saveRecipe()async{
    if(title.text.trim().isEmpty||(transcript.text.trim().isEmpty&&ingredients.text.trim().isEmpty&&method.text.trim().isEmpty)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel und Zutaten, Anleitung oder ein Transkript eintragen.')));return;}
    setState(()=>busy=true);
    try{
      final added=DateTime.now().toIso8601String();
      final url=link.text.trim();
      int? sourceId;
      if(url.isNotEmpty){
        final found=await SourceRepository.instance.sourcesByUrl(url);
        if(found.isNotEmpty)sourceId=found.first['id'] as int;
        else sourceId=await SourceRepository.instance.saveSource({'title':title.text.trim(),'source_type':platform,'author':creator.text.trim(),'url':url,'tradition':'Video-Rezept','locator':'Importiert am $added','notes':'Ursprünglicher Videobeitrag','original_text':transcript.text});
      }
      final values=<String,Object?>{
        'title':title.text.trim(),'recipe_type':'Ritual-Rezept','purpose':purpose.text.trim(),
        'ingredients':ingredients.text.trim(),'method':method.text.trim().isEmpty?transcript.text.trim():method.text.trim(),
        'preparation_time':'','steeping_time':'','shelf_life':'','storage':'','notes':'',
        'sources':url,'ingredient_entry_ids':jsonEncode(selectedEntries.toList()),
        'best_time':bestTime.text.trim(),'moon_phase':moon.text.trim(),'weekday':weekday.text.trim(),'festival':festival.text.trim(),
        'platform':platform,'creator':creator.text.trim(),'original_url':url,'added_at':added,
        'transcript':transcript.text.trim(),'transferred_at':null,'physical_note':'',
      };
      final id=await RecipeRepository.instance.saveRecipe(values,sourceIds:sourceId==null?[]:[sourceId]);
      title.clear();creator.clear();purpose.clear();bestTime.clear();moon.clear();weekday.clear();festival.clear();ingredients.clear();method.clear();transcript.clear();link.clear();selectedEntries.clear();
      if(mounted){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Ritual-Rezept #$id gespeichert.')));await _load();}
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Speichern fehlgeschlagen: $e')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> _transfer(Map<String,Object?> recipe)async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeDetailPage(recipe:recipe)));
    await _load();
  }
  Widget _field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:9),child:TextField(controller:c,maxLines:lines,decoration:InputDecoration(labelText:label)));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Rezeptarchiv')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
      const IllustratedPageHeader(asset:'assets/illustrations/categories/recipes.png',title:'Video-Rezepte',subtitle:'Manuell übernommene Rezepte · Quellen · strukturierte Rezeptkarten'),
      Text('Rezept ins Compendium übernehmen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
      Text('Transkribiere Videos bei Bedarf außerhalb der App und füge den Text hier ein. Compendium führt keine kostenpflichtigen KI- oder Transkriptionsaufrufe aus.',style:TextStyle(color:C.blue,fontSize:12)),
      const SizedBox(height:12),
      _field(link,'Original-Link (optional)'),
      const SizedBox(height:13),
      _field(title,'Rezepttitel *'),_field(creator,'Creator / Kanalname'),_field(purpose,'Intention',lines:2),
      Row(children:[Expanded(child:_field(bestTime,'Bester Zeitpunkt')),Expanded(child:_field(moon,'Mondphase'))]),
      Row(children:[Expanded(child:_field(weekday,'Wochentag')),Expanded(child:_field(festival,'Fest / Jahreskreis'))]),
      _field(ingredients,'Zutaten / Materialien',lines:3),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:_chooseMaterials,icon:const Icon(Icons.inventory_2_outlined),label:Text('Bestand verknüpfen (${selectedEntries.length})'))),
      _field(method,'Strukturierte Schritt-für-Schritt-Anleitung',lines:5),
      _field(transcript,'Extern erstelltes Transkript (optional)',lines:6),
      Text('Herkunft wird beim Speichern mit Datum, Plattform, Creator und Original-Link dokumentiert.',style:TextStyle(color:C.muted,fontSize:11)),
      const SizedBox(height:9),
      FilledButton.icon(onPressed:busy?null:_saveRecipe,icon:busy?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:const Text('Als Ritual-Rezept speichern')),
      const Divider(height:30),
      Text('Deine Video-Rezepte',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:22)),
      TextField(controller:query,onChanged:(_)=>_load(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Rezepte durchsuchen')),
      const SizedBox(height:8),
      SegmentedButton<String>(segments:const [ButtonSegment(value:'all',label:Text('Alle')),ButtonSegment(value:'open',label:Text('Offen')),ButtonSegment(value:'transferred',label:Text('Übertragen'))],selected:{filter},onSelectionChanged:(v){setState(()=>filter=v.first);_load();}),
      const SizedBox(height:8),
      FutureBuilder<List<Map<String,Object?>>>(future:MediaRecipeService.instance.recipes(filter:filter,query:query.text),builder:(ctx,s){
        final rows=s.data??[];
        if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(rows.isEmpty)return Text('Noch keine passenden Rezepte.',style:TextStyle(color:C.muted));
        return Column(children:rows.map((r)=>Card(child:ExpansionTile(title:Text(r['title'] as String,style:TextStyle(color:C.paleGold)),subtitle:Text('${r['platform']??'Quelle unbekannt'} · ${r['creator']??''}',style:TextStyle(color:C.blue,fontSize:11)),children:[
          ListTile(leading:const Icon(Icons.auto_stories),title:const Text('Vollständige Grimoire-Ansicht öffnen'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeDetailPage(recipe:r)))),
          
          if((r['purpose'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Intention'),subtitle:Text(r['purpose'] as String)),
          if((r['best_time'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Bester Zeitpunkt'),subtitle:Text([r['best_time'],r['moon_phase'],r['weekday'],r['festival']].where((x)=>x!=null&&x.toString().isNotEmpty).join(' · '))),
          ListTile(title:const Text('Zutaten / Materialien'),subtitle:Text(r['ingredients'] as String? ?? '')),
          ListTile(title:const Text('Anleitung'),subtitle:Text(r['method'] as String? ?? '')),
          ListTile(title:const Text('Herkunft'),subtitle:Text('${r['creator']??''} · ${r['platform']??''}\n${r['original_url']??''}\nHinzugefügt: ${r['added_at']??r['created']??''}')),
          if((r['transferred_at'] as String? ?? '').isNotEmpty)ListTile(title:const Text('Ins physische Grimoire übertragen'),subtitle:Text('${r['transferred_at']} · ${r['physical_note']??''}')),
          Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>_transfer(r),icon:Icon(Icons.menu_book),label:Text((r['transferred_at'] as String? ?? '').isEmpty?'Als übertragen markieren':'Übertragungsnotiz bearbeiten'))),
        ]))).toList());
      }),
    ])),
  );
}
