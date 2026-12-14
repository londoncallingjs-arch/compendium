part of '../../main.dart';

class MediaRecipePage extends StatefulWidget {
  const MediaRecipePage({super.key});
  @override State<MediaRecipePage> createState()=>_MediaRecipePageState();
}
class _MediaRecipePageState extends State<MediaRecipePage> {
  final link=TextEditingController(),title=TextEditingController(),creator=TextEditingController(),purpose=TextEditingController(),bestTime=TextEditingController(),moon=TextEditingController(),weekday=TextEditingController(),festival=TextEditingController(),ingredients=TextEditingController(),method=TextEditingController(),transcript=TextEditingController(),warnings=TextEditingController(),physicalNote=TextEditingController(),query=TextEditingController();
  String platform='Manuell',filter='all';
  bool busy=false;
  List<Map<String,Object?>> recipes=[],entries=[];
  Set<int> selectedEntries={};
  @override void initState(){super.initState();_load();}
  @override void dispose(){for(final c in [link,title,creator,purpose,bestTime,moon,weekday,festival,ingredients,method,transcript,warnings,physicalNote,query]){c.dispose();}super.dispose();}
  Future<void> _load()async{
    final loadedRecipes=await MediaRecipeService.instance.recipes(filter:filter,query:query.text);
    final loadedEntries=await EntryRepository.instance.all(kind:'Material');
    if(mounted)setState((){
      recipes=loadedRecipes;
      entries=loadedEntries;
    });
  }
  void _structureLocally({bool showFeedback=true}){
    final raw=transcript.text;
    if(raw.trim().isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte zuerst ein extern erstelltes Transkript einfügen.')));
      return;
    }
    final lines=raw.split(RegExp(r'\r?\n'));
    const ingredientHeadings=['zutaten','zutatenliste','materialien','du brauchst','was du brauchst','ingredients','you will need'];
    const stepHeadings=['zubereitung','anleitung','vorgehen','schritte','herstellung','methode','arbeitsablauf','durchführung','instructions','directions'];
    const warningHeadings=['warnung','warnungen','achtung','sicherheit','sicherheitshinweise','hinweise','vorsicht','allergiehinweise','warnings','safety'];
    final foundIngredients=<String>[];
    final foundSteps=<String>[];
    final foundWarnings=<String>[];
    var section='unknown';
    String clean(String value)=>value.replaceFirst(RegExp(r'^\s*(?:[-*•▪◦]+|\d+[.)、])\s*'),'').trim();
    bool isBullet(String value)=>RegExp(r'^\s*(?:[-*•▪◦]+|\d+[.)、])\s+').hasMatch(value);
    bool looksLikeQuantity(String value)=>RegExp(r'\b\d+(?:[.,]\d+)?\s*(?:g|kg|mg|ml|cl|l|tl|el|teelöffel|esslöffel|tassen?|tropfen|stücke?|stk\.?|blätter?|blatt|zweige?|zweig|cm|mm|oz|cups?|tbsp|tsp)\b',caseSensitive:false).hasMatch(value)
      || RegExp(r'^\s*\d+(?:[.,]\d+)?\s*(?:x|×)\s+',caseSensitive:false).hasMatch(value);
    bool isStep(String value)=>RegExp(r'^\s*(?:\d+[.)、]|schritt\s+\d+)\s*',caseSensitive:false).hasMatch(value)
      || RegExp(r'^(?:zuerst|danach|anschließend|anschliessend|nun|jetzt|zum schluss|abschließend|abschliessend|vermische|mische|füge|geben|erhitze|lasse|gieße|giesse|schneide|zerkleinere|drücke|druecke|press|place|mix|add|pour|stir|bake|heat|allow)\b',caseSensitive:false).hasMatch(value);
    for(final originalLine in lines){
      final line=originalLine.trim();
      if(line.isEmpty)continue;
      final heading=line.replaceAll(RegExp(r'[:：]$'),'').trim().toLowerCase();
      if(ingredientHeadings.contains(heading)){section='ingredients';continue;}
      if(stepHeadings.contains(heading)){section='steps';continue;}
      if(warningHeadings.contains(heading)){section='warnings';continue;}
      final warningInline=RegExp(r'^(?:achtung|warnung|hinweis|sicherheit|vorsicht|allergie)\s*[:：-]',caseSensitive:false).hasMatch(line);
      if(section=='warnings'||warningInline){foundWarnings.add(clean(line));continue;}
      final value=clean(line);
      if(section=='ingredients'){
        if(isStep(line)&&!looksLikeQuantity(line)){foundSteps.add(value);section='steps';}
        else foundIngredients.add(value);
      }else if(section=='steps'){
        foundSteps.add(value);
      }else if(section=='unknown'){
        if(looksLikeQuantity(line)|| (isBullet(line)&&!isStep(line)))foundIngredients.add(value);
        else if(isStep(line))foundSteps.add(value);
      }
    }
    if(title.text.trim().isEmpty){
      final candidate=lines.map((v)=>v.trim()).firstWhere((v)=>v.length>=4&&!isBullet(v)&&!ingredientHeadings.contains(v.toLowerCase())&&!stepHeadings.contains(v.toLowerCase()),orElse:()=> '');
      final sentence=(candidate.isNotEmpty?candidate:raw.trim().split(RegExp(r'[.!?\n]')).first)
        .replaceAll(RegExp(r'^(also|okay|ok|so|heute machen wir|heute zeige ich dir|willkommen)\b[:, -]*',caseSensitive:false),'').trim();
      if(sentence.isNotEmpty){
        final generated=sentence.length>68?sentence.substring(0,68).trimRight():sentence;
        title.text=generated.replaceAll(RegExp(r'[,:;.!?]+$'),'');
      }
    }
    final detected=<int>{...selectedEntries};
    for(final entry in entries){
      final id=entry['id'] as int?;
      if(id==null)continue;
      final names=[entry['title'],entry['botanical_name']]
        .whereType<String>().map((v)=>v.trim()).where((v)=>v.length>=4).toSet();
      for(final name in names){
        if(RegExp('(^|[^a-zA-Z0-9äöüÄÖÜß])'+RegExp.escape(name)+'([^a-zA-Z0-9äöüÄÖÜß]|$)',caseSensitive:false).hasMatch(raw)){
          detected.add(id);
          break;
        }
      }
    }
    const aliases=<String,List<String>>{
      'Lavendel':['lavendel','lavendelblüten','lavendelblüten'],
      'Rosmarin':['rosmarin','rosmarinzweige'],
      'Echter Salbei':['salbei','salbeiblätter','weisser salbei','weißer salbei'],
      'Ringelblume':['ringelblume','ringelblumenblüten','calendula'],
      'Echte Kamille':['kamille','kamillenblüten','kamillenblüten'],
      'Pfefferminze':['pfefferminze','minze','minzblätter'],
      'Thymian':['thymian'],
      'Weihrauch':['weihrauch','olibanum','frankincense'],
      'Myrrhe':['myrrhe'],
      'Zimt':['zimt','zimtstange','zimtpulver'],
      'Nelke':['nelken','gewürznelken'],
      'Lorbeer':['lorbeer','lorbeerblatt','lorbeerblätter'],
      'Honig':['honig'],
      'Salz':['salz','meersalz','salzkristalle'],
      'Mondwasser':['mondwasser'],
      'Regenwasser':['regenwasser'],
      'Rosenquarz':['rosenquarz'],
      'Amethyst':['amethyst'],
      'Bergkristall':['bergkristall','quarz']
    };
    for(final entry in entries){
      final id=entry['id'] as int?;
      if(id==null)continue;
      final title=(entry['title']??'').toString();
      final extra=aliases.entries.where((a)=>a.key.toLowerCase()==title.toLowerCase()).expand((a)=>a.value);
      final names=<String>{
        ...[entry['title'],entry['botanical_name']].whereType<String>(),
        ...extra,
      }.map((v)=>v.trim()).where((v)=>v.length>=3);
      for(final name in names){
        if(RegExp('(^|[^a-zA-Z0-9äöüÄÖÜß])'+RegExp.escape(name)+'([^a-zA-Z0-9äöüÄÖÜß]|$)',caseSensitive:false).hasMatch(raw)){
          detected.add(id);
          break;
        }
      }
    }
    selectedEntries=detected;
    final linkedNames=entries.where((e)=>detected.contains(e['id']))
      .map((e)=>(e['title']??'').toString()).where((v)=>v.isNotEmpty);
    final ingredientSet=<String>{...foundIngredients};
    for(final name in linkedNames){
      if(!ingredientSet.any((v)=>v.toLowerCase().contains(name.toLowerCase())))ingredientSet.add(name);
    }
    if(ingredientSet.isNotEmpty)ingredients.text=ingredientSet.join('\n');
    if(purpose.text.trim().isEmpty){
      const intents=<String,List<String>>{
        'Schutz':['schutz','schützen','abwehr','bann'],
        'Reinigung':['reinigung','reinigen','klären','loslassen'],
        'Liebe & Verbundenheit':['liebe','herz','verbundenheit','freundschaft'],
        'Mut & Stärke':['mut','stärke','kraft','selbstvertrauen'],
        'Wohlstand':['wohlstand','fülle','geld','glück'],
        'Ruhe & Ausgleich':['ruhe','frieden','ausgleich','gelassenheit'],
      };
      for(final intent in intents.entries){
        if(intent.value.any((word)=>RegExp(r'\b'+RegExp.escape(word)+r'\w*',caseSensitive:false).hasMatch(raw))){
          purpose.text=intent.key+' (aus dem Transkript abgeleitet)';
          break;
        }
      }
    }
    if(bestTime.text.trim().isEmpty){
      final match=RegExp(r'\b(morgen|morgens|abend|abends|mitternacht|sonnenaufgang|sonnenuntergang)\b',caseSensitive:false).firstMatch(raw);
      if(match!=null)bestTime.text=match.group(0)!;
    }
    if(moon.text.trim().isEmpty){
      final match=RegExp(r'\b(neumond|vollmond|zunehmender mond|abnehmender mond)\b',caseSensitive:false).firstMatch(raw);
      if(match!=null)moon.text=match.group(0)!;
    }
    if(weekday.text.trim().isEmpty){
      final match=RegExp(r'\b(montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonntag)\b',caseSensitive:false).firstMatch(raw);
      if(match!=null)weekday.text=match.group(0)!;
    }
    if(foundSteps.isNotEmpty)method.text=List.generate(foundSteps.length,(i)=>'${i+1}. ${foundSteps[i]}').join('\n');
    const safetyTerms=['giftig','toxisch','nicht einnehmen','nicht trinken','nicht auf die haut','nicht auf haut','reizend','entzündlich','entflammbar','allergie','allergisch','schimmel','insektenmittel','insektenspray','pestizid','ätzend','ätzende','nicht mischen','nicht kombinieren'];
    for(final line in lines){
      final value=line.trim();
      if(value.isNotEmpty&&safetyTerms.any((term)=>value.toLowerCase().contains(term))&&!foundWarnings.contains(clean(value))){
        foundWarnings.add(clean(value));
      }
    }
    if(foundWarnings.isNotEmpty)warnings.text=foundWarnings.toSet().join('\n');
    if(foundSteps.isEmpty&&method.text.trim().isEmpty)method.text=raw;
    final count=foundIngredients.length+foundSteps.length+foundWarnings.length;
    if(showFeedback)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(count==0?'Der Text wurde als Ritualentwurf übernommen. Materialien aus deinem Archiv: ${selectedEntries.length}.':'Automatisch übernommen: ${foundIngredients.length} Materialien/Zutaten, ${foundSteps.length} Schritte, ${foundWarnings.length} Hinweise. Bitte kurz prüfen.')));
  }

  Future<void> _chooseMaterials()async{
    final result=await showDialog<Set<int>>(context:context,builder:(ctx){final selected=Set<int>.from(selectedEntries);return StatefulBuilder(builder:(ctx,setLocal)=>AlertDialog(title:const Text('Bestandsmaterialien verknüpfen'),content:SizedBox(width:380,height:420,child:ListView(children:entries.map((e){final id=e['id'] as int;return CheckboxListTile(value:selected.contains(id),title:Text(e['title'] as String),subtitle:Text((e['category']??'').toString(),style:TextStyle(color:C.blue)),onChanged:(v)=>setLocal(()=>v==true?selected.add(id):selected.remove(id)));}).toList())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,selected),child:const Text('Übernehmen'))]));});
    if(result!=null)setState(()=>selectedEntries=result);
  }
  Future<void> _saveRecipe()async{
    if(transcript.text.trim().isNotEmpty)_structureLocally(showFeedback:false);
    if(title.text.trim().isEmpty||(transcript.text.trim().isEmpty&&ingredients.text.trim().isEmpty&&method.text.trim().isEmpty)){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel und Zutaten, Anleitung oder ein Transkript eintragen.')));return;}
    setState(()=>busy=true);
    try{
      final added=DateTime.now().toIso8601String();
      final rawTranscript=transcript.text;
      final url=link.text.trim();
      int? sourceId;
      if(url.isNotEmpty){
        final found=await SourceRepository.instance.sourcesByUrl(url);
        if(found.isNotEmpty)sourceId=found.first['id'] as int;
        else sourceId=await SourceRepository.instance.saveSource({'title':title.text.trim(),'source_type':platform,'author':creator.text.trim(),'url':url,'tradition':'Video-Rezept','locator':'Importiert am $added','notes':warnings.text.trim(),'original_text':rawTranscript});
      }
      final values=<String,Object?>{
        'title':title.text.trim(),'recipe_type':'Ritual-Rezept','purpose':purpose.text.trim(),
        'ingredients':ingredients.text.trim(),'method':method.text.trim().isEmpty?rawTranscript:method.text.trim(),
        'preparation_time':'','steeping_time':'','shelf_life':'','storage':'','notes':warnings.text.trim(),
        'sources':url,'ingredient_entry_ids':jsonEncode(selectedEntries.toList()),
        'best_time':bestTime.text.trim(),'moon_phase':moon.text.trim(),'weekday':weekday.text.trim(),'festival':festival.text.trim(),
        'platform':platform,'creator':creator.text.trim(),'original_url':url,'added_at':added,
        'transcript':rawTranscript,'transferred_at':null,'physical_note':'',
      };
      final id=await RecipeRepository.instance.saveRecipe(values,sourceIds:sourceId==null?[]:[sourceId]);
      title.clear();creator.clear();purpose.clear();bestTime.clear();moon.clear();weekday.clear();festival.clear();ingredients.clear();method.clear();transcript.clear();warnings.clear();link.clear();selectedEntries.clear();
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
      const IllustratedPageHeader(asset:'assets/illustrations/categories/recipes.png',title:'Video-Rezepte',subtitle:'Transkripte automatisch strukturieren · Materialien erkennen · Ritual-Rezepte erstellen'),
      Text('Rezept ins Compendium übernehmen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
      Text('Füge ein Transkript ein. Titel, erkannte Materialien und Arbeitsschritte werden beim Speichern automatisch in ein Ritual-Rezept übernommen.',style:TextStyle(color:C.blue,fontSize:12)),
      const SizedBox(height:12),
      _field(link,'Original-Link (optional)'),
      const SizedBox(height:13),
      _field(title,'Rezepttitel *'),_field(creator,'Creator / Kanalname'),_field(purpose,'Intention',lines:2),
      Row(children:[Expanded(child:_field(bestTime,'Bester Zeitpunkt')),Expanded(child:_field(moon,'Mondphase'))]),
      Row(children:[Expanded(child:_field(weekday,'Wochentag')),Expanded(child:_field(festival,'Fest / Jahreskreis'))]),
      _field(ingredients,'Zutaten / Materialien',lines:3),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:_chooseMaterials,icon:const Icon(Icons.inventory_2_outlined),label:Text('Bestand verknüpfen (${selectedEntries.length})'))),
      _field(method,'Strukturierte Schritt-für-Schritt-Anleitung',lines:5),
      _field(transcript,'Extern erstelltes Transkript (unverändert archiviert)',lines:6),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:_structureLocally,icon:const Icon(Icons.auto_fix_high),label:const Text('Text automatisch in Ritual umwandeln'))),
      _field(warnings,'Warnungen und Sicherheitshinweise',lines:3),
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
        return Column(
          children: rows.map<Widget>((r) {
            final recipeTitle = r['title'] as String? ?? 'Unbenanntes Rezept';
            final bestTimeParts = [
              r['best_time'],
              r['moon_phase'],
              r['weekday'],
              r['festival'],
            ].where((value) => value != null && value.toString().isNotEmpty);
            final cardChildren = <Widget>[
              ListTile(
                leading: const Icon(Icons.auto_stories),
                title: const Text('Vollständige Grimoire-Ansicht öffnen'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: r)),
                ),
              ),
              if ((r['purpose'] as String? ?? '').isNotEmpty)
                ListTile(
                  title: const Text('Intention'),
                  subtitle: Text(r['purpose'] as String),
                ),
              if ((r['best_time'] as String? ?? '').isNotEmpty)
                ListTile(
                  title: const Text('Bester Zeitpunkt'),
                  subtitle: Text(bestTimeParts.join(' · ')),
                ),
              ListTile(
                title: const Text('Zutaten / Materialien'),
                subtitle: Text(r['ingredients'] as String? ?? ''),
              ),
              ListTile(
                title: const Text('Anleitung'),
                subtitle: Text(r['method'] as String? ?? ''),
              ),
              if ((r['notes'] as String? ?? '').isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.warning_amber_outlined),
                  title: const Text('Warnungen & Sicherheit'),
                  subtitle: Text(r['notes'] as String),
                ),
              if ((r['transcript'] as String? ?? '').isNotEmpty)
                ExpansionTile(
                  title: const Text('Originaltranskript (unverändert)'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SelectableText(r['transcript'] as String),
                    ),
                  ],
                ),
              ListTile(
                title: const Text('Herkunft'),
                subtitle: Text(
                  "${r['creator'] ?? ''} · ${r['platform'] ?? ''}\n"
                  "${r['original_url'] ?? ''}\n"
                  "Hinzugefügt: ${r['added_at'] ?? r['created'] ?? ''}",
                ),
              ),
              if ((r['transferred_at'] as String? ?? '').isNotEmpty)
                ListTile(
                  title: const Text('Ins physische Grimoire übertragen'),
                  subtitle: Text(
                    "${r['transferred_at']} · ${r['physical_note'] ?? ''}",
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _transfer(r),
                  icon: const Icon(Icons.menu_book),
                  label: Text(
                    (r['transferred_at'] as String? ?? '').isEmpty
                        ? 'Als übertragen markieren'
                        : 'Übertragungsnotiz bearbeiten',
                  ),
                ),
              ),
            ];
            return Card(
              child: ExpansionTile(
                title: Text(
                  recipeTitle,
                  style: TextStyle(color: C.paleGold),
                ),
                subtitle: Text(
                  "${r['platform'] ?? 'Quelle unbekannt'} · ${r['creator'] ?? ''}",
                  style: TextStyle(color: C.blue, fontSize: 11),
                ),
                children: cardChildren,
              ),
            );
          }).toList(),
        );
      }),
    ])),
  );
}
),'');
    }
    // Match names and botanical names against the existing material archive.
    // Only actual archive entries are linked; no guessed material records are created.
    final detected=<int>{...selectedEntries};
    for(final entry in entries){
      final id=entry['id'] as int?;
      if(id==null)continue;
      final names=[entry['title'],entry['botanical_name']]
        .whereType<String>().map((v)=>v.trim()).where((v)=>v.length>=4).toSet();
      for(final name in names){
        final escaped=RegExp.escape(name);
        if(RegExp('(^|[^\\p{L}\\p{N}])'+escaped+'([^\\p{L}\\p{N}]|$)',caseSensitive:false,unicode:true).hasMatch(raw)){
          detected.add(id);
          break;
        }
      }
    }
    selectedEntries=detected;
    if(foundIngredients.isEmpty&&detected.isNotEmpty){
      foundIngredients.addAll(entries.where((e)=>detected.contains(e['id'])).map((e)=>e['title'] as String));
    }
    if(foundIngredients.isNotEmpty)ingredients.text=foundIngredients.toSet().join('\n');
    if(foundIngredients.isNotEmpty)ingredients.text=foundIngredients.join('\n');
    if(foundSteps.isNotEmpty)method.text=List.generate(foundSteps.length,(i)=>'${i+1}. ${foundSteps[i]}').join('\n');
    if(foundWarnings.isNotEmpty)warnings.text=foundWarnings.join('\n');
    if(foundSteps.isEmpty&&method.text.trim().isEmpty)method.text=raw;
    final count=foundIngredients.length+foundSteps.length+foundWarnings.length;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(count==0?'Keine Listenstruktur erkannt. Der Originaltext bleibt vollständig erhalten.':'Lokal sortiert: ${foundIngredients.length} Zutaten, ${foundSteps.length} Schritte, ${foundWarnings.length} Hinweise. Bitte prüfen.')));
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
      final rawTranscript=transcript.text;
      final url=link.text.trim();
      int? sourceId;
      if(url.isNotEmpty){
        final found=await SourceRepository.instance.sourcesByUrl(url);
        if(found.isNotEmpty)sourceId=found.first['id'] as int;
        else sourceId=await SourceRepository.instance.saveSource({'title':title.text.trim(),'source_type':platform,'author':creator.text.trim(),'url':url,'tradition':'Video-Rezept','locator':'Importiert am $added','notes':warnings.text.trim(),'original_text':rawTranscript});
      }
      final values=<String,Object?>{
        'title':title.text.trim(),'recipe_type':'Ritual-Rezept','purpose':purpose.text.trim(),
        'ingredients':ingredients.text.trim(),'method':method.text.trim().isEmpty?rawTranscript:method.text.trim(),
        'preparation_time':'','steeping_time':'','shelf_life':'','storage':'','notes':warnings.text.trim(),
        'sources':url,'ingredient_entry_ids':jsonEncode(selectedEntries.toList()),
        'best_time':bestTime.text.trim(),'moon_phase':moon.text.trim(),'weekday':weekday.text.trim(),'festival':festival.text.trim(),
        'platform':platform,'creator':creator.text.trim(),'original_url':url,'added_at':added,
        'transcript':rawTranscript,'transferred_at':null,'physical_note':'',
      };
      final id=await RecipeRepository.instance.saveRecipe(values,sourceIds:sourceId==null?[]:[sourceId]);
      title.clear();creator.clear();purpose.clear();bestTime.clear();moon.clear();weekday.clear();festival.clear();ingredients.clear();method.clear();transcript.clear();warnings.clear();link.clear();selectedEntries.clear();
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
      const IllustratedPageHeader(asset:'assets/illustrations/categories/recipes.png',title:'Video-Rezepte',subtitle:'Transkripte automatisch strukturieren · Materialien erkennen · Ritual-Rezepte erstellen'),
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
      _field(transcript,'Extern erstelltes Transkript (unverändert archiviert)',lines:6),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:_structureLocally,icon:const Icon(Icons.auto_fix_high),label:const Text('Transkript kostenlos lokal sortieren'))),
      _field(warnings,'Warnungen und Sicherheitshinweise',lines:3),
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
        return Column(
          children: rows.map<Widget>((r) {
            final recipeTitle = r['title'] as String? ?? 'Unbenanntes Rezept';
            final bestTimeParts = [
              r['best_time'],
              r['moon_phase'],
              r['weekday'],
              r['festival'],
            ].where((value) => value != null && value.toString().isNotEmpty);
            final cardChildren = <Widget>[
              ListTile(
                leading: const Icon(Icons.auto_stories),
                title: const Text('Vollständige Grimoire-Ansicht öffnen'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: r)),
                ),
              ),
              if ((r['purpose'] as String? ?? '').isNotEmpty)
                ListTile(
                  title: const Text('Intention'),
                  subtitle: Text(r['purpose'] as String),
                ),
              if ((r['best_time'] as String? ?? '').isNotEmpty)
                ListTile(
                  title: const Text('Bester Zeitpunkt'),
                  subtitle: Text(bestTimeParts.join(' · ')),
                ),
              ListTile(
                title: const Text('Zutaten / Materialien'),
                subtitle: Text(r['ingredients'] as String? ?? ''),
              ),
              ListTile(
                title: const Text('Anleitung'),
                subtitle: Text(r['method'] as String? ?? ''),
              ),
              if ((r['notes'] as String? ?? '').isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.warning_amber_outlined),
                  title: const Text('Warnungen & Sicherheit'),
                  subtitle: Text(r['notes'] as String),
                ),
              if ((r['transcript'] as String? ?? '').isNotEmpty)
                ExpansionTile(
                  title: const Text('Originaltranskript (unverändert)'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SelectableText(r['transcript'] as String),
                    ),
                  ],
                ),
              ListTile(
                title: const Text('Herkunft'),
                subtitle: Text(
                  "${r['creator'] ?? ''} · ${r['platform'] ?? ''}\n"
                  "${r['original_url'] ?? ''}\n"
                  "Hinzugefügt: ${r['added_at'] ?? r['created'] ?? ''}",
                ),
              ),
              if ((r['transferred_at'] as String? ?? '').isNotEmpty)
                ListTile(
                  title: const Text('Ins physische Grimoire übertragen'),
                  subtitle: Text(
                    "${r['transferred_at']} · ${r['physical_note'] ?? ''}",
                  ),
                ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _transfer(r),
                  icon: const Icon(Icons.menu_book),
                  label: Text(
                    (r['transferred_at'] as String? ?? '').isEmpty
                        ? 'Als übertragen markieren'
                        : 'Übertragungsnotiz bearbeiten',
                  ),
                ),
              ),
            ];
            return Card(
              child: ExpansionTile(
                title: Text(
                  recipeTitle,
                  style: TextStyle(color: C.paleGold),
                ),
                subtitle: Text(
                  "${r['platform'] ?? 'Quelle unbekannt'} · ${r['creator'] ?? ''}",
                  style: TextStyle(color: C.blue, fontSize: 11),
                ),
                children: cardChildren,
              ),
            );
          }).toList(),
        );
      }),
    ])),
  );
}
