part of '../../main.dart';

class MediaRecipePage extends StatefulWidget {
  const MediaRecipePage({super.key});
  @override State<MediaRecipePage> createState()=>_MediaRecipePageState();
}
class _MediaRecipePageState extends State<MediaRecipePage> {
  final link=TextEditingController(),title=TextEditingController(),creator=TextEditingController(),purpose=TextEditingController(),bestTime=TextEditingController(),moon=TextEditingController(),weekday=TextEditingController(),festival=TextEditingController(),ingredients=TextEditingController(),method=TextEditingController(),transcript=TextEditingController(),physicalNote=TextEditingController(),query=TextEditingController();
  String platform='Manuell',filter='all';
  bool busy=false;
  String importNotice='';
  List<Map<String,Object?>> recipes=[],entries=[];
  Set<int> selectedEntries={};
  @override void initState(){super.initState();_load();}
  @override void dispose(){for(final c in [link,title,creator,purpose,bestTime,moon,weekday,festival,ingredients,method,transcript,physicalNote,query]){c.dispose();}super.dispose();}
  Future<void> _load()async{
    final data=await Future.wait([MediaRecipeService.instance.recipes(filter:filter,query:query.text),EntryRepository.instance.all(kind:'Material')]);
    if(mounted)setState((){recipes=data[0];entries=data[1];});
  }
  Future<void> _settings()async{
    final key=TextEditingController();
    final has=await MediaRecipeService.instance.hasApiKey();
    if(!mounted)return;
    final result=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Transkriptions-Einstellungen'),
      content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Optionaler OpenAI-API-Key. Er wird verschlüsselt auf diesem Gerät gespeichert und nicht in Backups übernommen. API-Aufrufe können kostenpflichtig sein.',style:TextStyle(color:C.cream,fontSize:13)),
        const SizedBox(height:10),
        TextField(controller:key,obscureText:true,decoration:InputDecoration(labelText:has?'Neuen Key eingeben (leer = löschen)':'API-Key',hintText:'sk-…')),
      ]),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),TextButton(onPressed:()=>Navigator.pop(ctx,'__delete__'),child:const Text('Key löschen')),FilledButton(onPressed:()=>Navigator.pop(ctx,key.text),child:const Text('Speichern'))],
    ));
    key.dispose();
    if(result==null)return;
    await MediaRecipeService.instance.saveApiKey(result=='__delete__'?'':result);
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Transkriptions-Key aktualisiert.')));
  }
  Future<void> _fetchMetadata()async{
    if(link.text.trim().isEmpty)return;
    setState(()=>busy=true);
    try{
      final data=await MediaRecipeService.instance.fetchVideoMetadata(link.text);
      title.text=data['title']??title.text;creator.text=data['creator']??creator.text;platform=data['platform']??platform;
      final description=data['description']??'';
      final captions=data['captions']??'';
      if(captions.isNotEmpty&&transcript.text.trim().isEmpty)transcript.text=captions;
      final isTikTok=platform.toLowerCase().contains('tiktok');
      importNotice=captions.isNotEmpty
        ?'Untertitel wurden als Ausgangstext übernommen. Bitte gleiche sie mit dem Video ab.'
        :isTikTok
          ?'TikTok-Link erkannt: Der Link liefert hier nur Videodaten, aber keine Audiospur. Speichere das Video auf deinem Gerät und nutze „Galerie-Video“ oder „Video / Audio-Datei“. Erst dann kann Whisper den gesprochenen Inhalt transkribieren.'
          :description.isNotEmpty
            ?'Die Videobeschreibung wurde gefunden, ist aber kein Transkript. Für den gesprochenen Inhalt wähle bitte die lokale Video- oder Audiodatei.'
            :'Keine öffentlichen Untertitel gefunden. Für eine echte Transkription wähle bitte die lokale Video- oder Audiodatei.';
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(captions.isNotEmpty?'Öffentlich verfügbare Untertitel geladen. Bitte prüfen.':'Videodaten geladen. '+(isTikTok?'TikTok-Audio muss als lokale Datei importiert werden.':'Für die Transkription wird eine lokale Mediendatei benötigt.'))));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> _transcribePath(String path)async{
    setState(()=>busy=true);
    try{
      final result=await MediaRecipeService.instance.transcribeFile(path);
      transcript.text=result;
      importNotice='Audio wurde transkribiert. Prüfe Namen, Mengen und einzelne Schritte anhand des Originalvideos.';
      if(title.text.trim().isEmpty)title.text=p.basenameWithoutExtension(path);
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Transkription abgeschlossen. Die temporäre Importdatei wird freigegeben.')));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally{
      if(path.contains('/cache/')||path.contains('\\cache\\')){
        try{final temp=File(path);if(await temp.exists())await temp.delete();}catch(_){}
      }
      if(mounted)setState(()=>busy=false);
    }
  }
  Future<void> _transcribeGallery()async{
    final video=await ImagePicker().pickVideo(source:ImageSource.gallery);
    if(video==null)return;
    await _transcribePath(video.path);
  }
  Future<void> _transcribe()async{
    final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['mp4','webm','m4a','mp3','wav'],allowMultiple:false,withData:false,withReadStream:false,dialogTitle:'Video oder Audiodatei auswählen');
    if(picked==null||picked.files.isEmpty)return;
    final path=picked.files.single.path;
    if(path==null){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Die ausgewählte Datei konnte nicht geöffnet werden.')));return;}
    await _transcribePath(path);
  }

  Future<void> _structure()async{
    if(transcript.text.trim().isEmpty)return;
    setState(()=>busy=true);
    try{
      final data=await MediaRecipeService.instance.structureTranscript(transcript.text);
      if(data['title']!.trim().isNotEmpty)title.text=data['title']!;
      purpose.text=data['purpose']!;bestTime.text=data['best_time']!;moon.text=data['moon_phase']!;weekday.text=data['weekday']!;festival.text=data['festival']!;ingredients.text=data['ingredients']!;method.text=data['method']!;
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Rezeptfelder strukturiert. Bitte alles mit dem Original abgleichen.')));
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> _chooseMaterials()async{
    final result=await showDialog<Set<int>>(context:context,builder:(ctx){final selected=Set<int>.from(selectedEntries);return StatefulBuilder(builder:(ctx,setLocal)=>AlertDialog(title:const Text('Bestandsmaterialien verknüpfen'),content:SizedBox(width:380,height:420,child:ListView(children:entries.map((e){final id=e['id'] as int;return CheckboxListTile(value:selected.contains(id),title:Text(e['title'] as String),subtitle:Text((e['category']??'').toString(),style:TextStyle(color:C.blue)),onChanged:(v)=>setLocal(()=>v==true?selected.add(id):selected.remove(id)));}).toList())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,selected),child:const Text('Übernehmen'))]));});
    if(result!=null)setState(()=>selectedEntries=result);
  }
  Future<void> _saveRecipe()async{
    if(title.text.trim().isEmpty||transcript.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Titel und Transkript sind erforderlich.')));return;}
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
    appBar:AppBar(title:const Text('TikTok- & Video-Rezepte'),actions:[IconButton(tooltip:'API-Key',onPressed:_settings,icon:const Icon(Icons.key))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
      const IllustratedPageHeader(asset:'assets/illustrations/categories/recipes.png',title:'Video-Rezepte',subtitle:'Inspiration aus Videos · Transkripte · strukturierte Rezeptkarten'),
      Text('Video in Grimoire-Rezept verwandeln',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
      Text('Linkdaten abrufen oder eine lokale Video-/Audiodatei transkribieren. Die temporäre Importkopie wird danach entfernt.',style:TextStyle(color:C.blue,fontSize:12)),
      const SizedBox(height:12),
      _field(link,'TikTok-, YouTube- oder Video-Link'),
      Wrap(spacing:8,runSpacing:8,children:[OutlinedButton.icon(onPressed:busy?null:_fetchMetadata,icon:const Icon(Icons.link),label:const Text('Linkdaten laden')),OutlinedButton.icon(onPressed:busy?null:_transcribeGallery,icon:const Icon(Icons.video_library),label:const Text('Galerie-Video')),FilledButton.icon(onPressed:busy?null:_transcribe,icon:const Icon(Icons.audio_file),label:const Text('Video / Audio-Datei'))]),
      if(importNotice.isNotEmpty)Padding(padding:const EdgeInsets.only(top:9),child:Container(padding:const EdgeInsets.all(11),decoration:BoxDecoration(color:C.navy.withOpacity(.72),border:Border.all(color:C.blue.withOpacity(.55)),borderRadius:BorderRadius.circular(12)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(Icons.info_outline,color:C.blue,size:19),const SizedBox(width:8),Expanded(child:Text(importNotice,style:TextStyle(color:C.cream,fontSize:12)))]))),
      const SizedBox(height:13),
      _field(title,'Rezepttitel *'),_field(creator,'Creator / Kanalname'),_field(purpose,'Intention',lines:2),
      Row(children:[Expanded(child:_field(bestTime,'Bester Zeitpunkt')),Expanded(child:_field(moon,'Mondphase'))]),
      Row(children:[Expanded(child:_field(weekday,'Wochentag')),Expanded(child:_field(festival,'Fest / Jahreskreis'))]),
      _field(ingredients,'Zutaten / Materialien',lines:3),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:_chooseMaterials,icon:const Icon(Icons.inventory_2_outlined),label:Text('Bestand verknüpfen (${selectedEntries.length})'))),
      _field(method,'Strukturierte Schritt-für-Schritt-Anleitung',lines:5),
      _field(transcript,'Original-Transkript / erkannter Text',lines:6),
      OutlinedButton.icon(onPressed:busy?null:_structure,icon:const Icon(Icons.auto_awesome),label:const Text('Mit KI in Rezeptfelder strukturieren (API-Kosten möglich)')),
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
