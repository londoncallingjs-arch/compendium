part of '../../main.dart';

class DiyWorkshopPage extends StatefulWidget {
  const DiyWorkshopPage({super.key});
  @override State<DiyWorkshopPage> createState()=>_DiyWorkshopPageState();
}
class _DiyWorkshopPageState extends State<DiyWorkshopPage> {
  final query=TextEditingController();
  late Future<List<Map<String,Object?>>> future;
  bool busy=false;
  String error='';
  List<Map<String,String>> results=[];
  static const ideas=['Botanisches Mondglas','Blüten pressen','Kräuter-Duftsäckchen','Grimoire-Kräuterkarten','Apothekerflaschen upcyceln','Botanisches Lesezeichen','Trockenblumen-Girlande','Saisonaler Naturkranz','Kräutergläser beschriften','Mondphasen-Wandbild','Halloween-Naturdeko','DIY-Laterne'];
  @override void initState(){super.initState();future=DiyProjectRepository.instance.projects();}
  @override void dispose(){query.dispose();super.dispose();}
  Future<void> refresh()async{setState(()=>future=DiyProjectRepository.instance.projects());}
  Future<void> searchIdeas([String? preset])async{
    final term=(preset??query.text).trim();if(term.isEmpty)return;
    query.text=term;setState((){busy=true;error='';results=[];});
    try{
      const profile=ResearchProfile(id:'diy_projects',label:'DIY & Projekte',
        queryTerms:['DIY tutorial','materials list','tools','step by step instructions','time required','safety precautions'],
        safetyTerms:['flammable','toxic','irritant','ventilation','heat','sharp tools','allergy']);
      final found=await ResearchService.searchProfile(term:'DIY Anleitung Bastelidee Materialien Werkzeuge Schritt für Schritt '+term,profile:profile);
      if(!mounted)return;setState(()=>results=found);
      if(found.isEmpty)setState(()=>error='Keine passenden Ideen gefunden.');
    }catch(e){if(mounted)setState(()=>error='Online-Suche fehlgeschlagen: '+e.toString());}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> editProject([Map<String,Object?>? row])async{
    final saved=await showModalBottomSheet<bool>(context:context,isScrollControlled:true,backgroundColor:C.panel,
      shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(22))),
      builder:(_)=>DiyProjectEditor(row:row));
    if(saved==true)await refresh();
  }
  Widget panel(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:C.paleGold,size:24),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
        Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))]))]),const SizedBox(height:10),...children]));
  Widget projectCard(Map<String,Object?> row){
    List<String> photos=[];try{photos=(jsonDecode(row['photo_paths'] as String? ?? '[]') as List).whereType<String>().toList();}catch(_){}
    return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(14),border:Border.all(color:C.gold.withValues(alpha:.4))),
      child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:4),
        leading:photos.isEmpty?Icon(Icons.handyman_outlined,color:C.paleGold):ClipRRect(borderRadius:BorderRadius.circular(8),child:Image.file(File(photos.first),width:54,height:54,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Icon(Icons.broken_image,color:C.gold))),
        title:Text(row['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
        subtitle:Text((row['category']??'Sonstiges').toString()+' · '+(row['difficulty']??'Einfach').toString()+' · '+(row['status']??'Idee').toString(),style:TextStyle(color:C.blue,fontSize:11)),
        trailing:Icon(Icons.chevron_right,color:C.gold),onTap:()=>editProject(row)));
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Werkstatt · DIY & Projekte'),actions:[
      IconButton(tooltip:'Online-Recherche',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const OnlineResearchPage())),icon:const Icon(Icons.travel_explore)),
      IconButton(tooltip:'Projekt anlegen',onPressed:()=>editProject(),icon:const Icon(Icons.add))]),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>editProject(),icon:const Icon(Icons.add),label:const Text('Projekt anlegen')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.fromLTRB(0,0,0,90),children:[
        const IllustratedPageHeader(asset:'assets/illustrations/categories/workshop.png',title:'Die kleine Ideenwerkstatt',subtitle:'Ideen entdecken · Projekte planen · eigene Werke festhalten'),
        Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:panel('Die kleine Ideenwerkstatt','Ideen entdecken, eigene Projekte planen und fertige Werke fotografieren.',Icons.handyman_outlined,[
          TextField(controller:query,textInputAction:TextInputAction.search,onSubmitted:(_)=>searchIdeas(),decoration:const InputDecoration(labelText:'Was möchtest du machen?',hintText:'z. B. Kräuterglas, Monddeko, Blüten pressen',prefixIcon:Icon(Icons.auto_awesome))),
          const SizedBox(height:9),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy?null:()=>searchIdeas(),
            icon:busy?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.travel_explore),
            label:Text(busy?'Suche läuft…':'Ideen online suchen')))])),
        panel('Ideen zum Stöbern','Antippen startet eine Online-Suche.',Icons.lightbulb_outline,[
          Wrap(spacing:7,runSpacing:7,children:ideas.map((v)=>ActionChip(label:Text(v),onPressed:busy?null:()=>searchIdeas(v))).toList())]),
        if(error.isNotEmpty)Padding(padding:const EdgeInsets.only(bottom:10),child:Text(error,style:TextStyle(color:C.cream))),
        if(results.isNotEmpty)...[
          Text('Gefundene Anleitungen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:21)),
          ...results.map((r)=>Container(margin:const EdgeInsets.only(top:8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(12),border:Border.all(color:C.gold.withValues(alpha:.3))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(r['title']??'',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
              Text(r['snippet']??'',maxLines:4,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.cream,fontSize:12)),
              TextButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WebResearchReader(title:r['title']??'DIY-Anleitung',url:r['url']??'',topic:'DIY & Projekte',snippet:r['snippet']??''))),icon:const Icon(Icons.open_in_new),label:const Text('Anleitung öffnen'))
            ])))],
        panel('Meine Projekte','Entwürfe, laufende Arbeiten und fertige Werke.',Icons.collections_bookmark_outlined,[
          FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,s){
            if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
            if(s.hasError)return Text('Laden fehlgeschlagen: '+s.error.toString(),style:TextStyle(color:C.cream));
            final rows=s.data??[];
            if(rows.isEmpty)return Text('Noch keine Projekte angelegt. Tippe auf „Projekt anlegen“.',style:TextStyle(color:C.cream));
            return Column(children:rows.map(projectCard).toList());
          })]),
        Text('Online-Anleitungen bitte auf Materialverträglichkeit und Sicherheit prüfen – besonders bei Ölen, Kerzen, Hitze, Werkzeugen und Pflanzen.',style:TextStyle(color:C.muted,fontSize:11)),
      ])));
}

class DiyProjectEditor extends StatefulWidget{
  final Map<String,Object?>? row;
  const DiyProjectEditor({super.key,this.row});
  @override State<DiyProjectEditor> createState()=>_DiyProjectEditorState();
}
class _DiyProjectEditorState extends State<DiyProjectEditor>{
  late final title=TextEditingController(text:widget.row?['title'] as String? ?? '');
  late final description=TextEditingController(text:widget.row?['description'] as String? ?? '');
  late final materials=TextEditingController(text:widget.row?['materials'] as String? ?? '');
  late final tools=TextEditingController(text:widget.row?['tools'] as String? ?? '');
  late final steps=TextEditingController(text:_steps());
  late final duration=TextEditingController(text:widget.row?['duration'] as String? ?? '');
  late final safety=TextEditingController(text:widget.row?['safety'] as String? ?? '');
  late final variants=TextEditingController(text:widget.row?['variants'] as String? ?? '');
  late final source=TextEditingController(text:widget.row?['source_url'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late String category=widget.row?['category'] as String? ?? 'Sonstiges';
  late String difficulty=widget.row?['difficulty'] as String? ?? 'Einfach';
  late String status=widget.row?['status'] as String? ?? 'Idee';
  late List<String> photos=_photos();
  bool saving=false;
  String _steps(){try{return (jsonDecode(widget.row?['steps'] as String? ?? '[]') as List).whereType<String>().join('\n');}catch(_){return '';}}
  List<String> _photos(){try{return (jsonDecode(widget.row?['photo_paths'] as String? ?? '[]') as List).whereType<String>().toList();}catch(_){return [];}}
  @override void dispose(){for(final c in [title,description,materials,tools,steps,duration,safety,variants,source,notes]){c.dispose();}super.dispose();}
  Future<void> addPhoto()async{
    final picked=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:88,maxWidth:1800);
    if(picked==null)return;
    final root=await getApplicationDocumentsDirectory();final folder=Directory(p.join(root.path,'diy_project_photos'));
    await folder.create(recursive:true);
    final target=p.join(folder.path,'project_'+DateTime.now().microsecondsSinceEpoch.toString()+p.extension(picked.path));
    await File(picked.path).copy(target);if(mounted)setState(()=>photos.add(target));
  }
  Future<void> save()async{
    if(title.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte gib deinem Projekt einen Titel.')));return;}
    setState(()=>saving=true);
    try{
      final values=<String,Object?>{
        'title':title.text.trim(),'description':description.text.trim(),'category':category,
        'materials':materials.text.trim(),'tools':tools.text.trim(),
        'steps':jsonEncode(steps.text.split('\n').map((v)=>v.trim()).where((v)=>v.isNotEmpty).toList()),
        'duration':duration.text.trim(),'difficulty':difficulty,'safety':safety.text.trim(),
        'variants':variants.text.trim(),'source_url':source.text.trim(),'photo_paths':jsonEncode(photos),
        'status':status,'notes':notes.text.trim(),
      };
      await DiyProjectRepository.instance.save(values,id:widget.row?['id'] as int?);
      if(mounted)Navigator.pop(context,true);
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Speichern fehlgeschlagen: '+e.toString())));}
    finally{if(mounted)setState(()=>saving=false);}
  }
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(bottom:9),child:TextField(controller:c,maxLines:lines,decoration:InputDecoration(labelText:label)));
  @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.only(left:16,right:16,top:18,bottom:MediaQuery.of(context).viewInsets.bottom+18),
    child:SafeArea(child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Center(child:Container(width:42,height:4,decoration:BoxDecoration(color:C.gold.withValues(alpha:.6),borderRadius:BorderRadius.circular(9)))),
      const SizedBox(height:14),Text(widget.row==null?'Neues DIY-Projekt':'Projekt bearbeiten',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:23,fontStyle:FontStyle.italic)),
      const SizedBox(height:12),field(title,'Projektname *'),field(description,'Beschreibung',lines:2),
      DropdownButtonFormField<String>(initialValue:category,decoration:const InputDecoration(labelText:'Kategorie'),
        items:const ['Botanik & Kräuter','Öle & Düfte','Dekoration','Grimoire & Papier','Kerzen & Licht','Naturmaterialien','Jahreskreis & Feste','Upcycling','Sonstiges'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>category=v??category)),
      const SizedBox(height:9),field(materials,'Materialien und Mengen',lines:3),field(tools,'Werkzeuge',lines:2),
      field(steps,'Schritte – jeden Schritt in eine eigene Zeile',lines:5),
      field(duration,'Zeitaufwand'),
      DropdownButtonFormField<String>(initialValue:difficulty,decoration:const InputDecoration(labelText:'Schwierigkeit'),
        items:const ['Einfach','Mittel','Anspruchsvoll'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>difficulty=v??difficulty)),
      DropdownButtonFormField<String>(initialValue:status,decoration:const InputDecoration(labelText:'Projektstatus'),
        items:const ['Idee','Geplant','In Arbeit','Pausiert','Fertig'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>status=v??status)),
      const SizedBox(height:9),field(safety,'Sicherheitshinweise',lines:3),field(variants,'Varianten',lines:2),field(source,'Quellen-URL'),field(notes,'Eigene Notizen',lines:3),
      Text('Eigene Projektfotos',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
      Wrap(spacing:8,runSpacing:8,children:[
        ...photos.map((path)=>Stack(children:[
          ClipRRect(borderRadius:BorderRadius.circular(8),child:Image.file(File(path),width:76,height:76,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(width:76,height:76,color:C.navy,child:Icon(Icons.broken_image,color:C.gold)))),
          Positioned(right:0,top:0,child:IconButton(onPressed:()=>setState(()=>photos.remove(path)),icon:const Icon(Icons.close,color:Colors.white,size:18))),
        ])),
        InkWell(onTap:addPhoto,child:Container(width:76,height:76,decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(8),border:Border.all(color:C.gold)),child:Icon(Icons.add_a_photo_outlined,color:C.paleGold))),
      ]),
      const SizedBox(height:15),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:saving?null:save,
        icon:saving?const SizedBox(width:16,height:16,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:const Text('Projekt speichern'))),
      if(widget.row!=null)Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:saving?null:()async{
        final yes=await confirmPermanentDelete(context,title:'Projekt löschen?',message:'Dieses DIY-Projekt wird dauerhaft gelöscht.');
        if(yes&&mounted){await DiyProjectRepository.instance.delete(widget.row!['id'] as int);if(mounted)Navigator.pop(context,true);}
      },icon:const Icon(Icons.delete_outline),label:const Text('Projekt löschen'))),
    ]))));
}
