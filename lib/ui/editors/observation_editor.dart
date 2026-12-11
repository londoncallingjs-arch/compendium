part of '../../main.dart';

class ObservationEditorPage extends StatefulWidget {
  final Map<String,Object?>? row;
  const ObservationEditorPage({super.key,this.row});
  @override State<ObservationEditorPage> createState()=>_ObservationEditorPageState();
}
class _ObservationEditorPageState extends State<ObservationEditorPage> {
  bool _hasUnsavedChanges = false;
  bool _skipUnsavedGuard = false;
  void _markDirty() { if (!_hasUnsavedChanges) setState(() => _hasUnsavedChanges = true); }
  final picker=ImagePicker();
  late final place=TextEditingController(text:widget.row?['place'] as String? ?? '');
  late final weather=TextEditingController(text:widget.row?['weather'] as String? ?? '');
  late final condition=TextEditingController(text:widget.row?['condition'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late DateTime observedAt=DateTime.tryParse(widget.row?['observed_at'] as String? ?? '')??DateTime.now();
  int? plantId;
  List<String> photos=[];
  late final Set<String> originalPhotos;
  final Set<String> newlyCreatedPhotos={};
  bool saved=false;
  bool saving=false;
  late Future<List<Map<String,Object?>>> archiveEntries=EntryRepository.instance.all(kind:'Material');
  @override void initState(){super.initState();plantId=widget.row?['plant_entry_id'] as int?;try{photos=(jsonDecode(widget.row?['photos'] as String? ?? '[]') as List).whereType<String>().toList();}catch(_){photos=[];}originalPhotos=Set<String>.from(photos);}
  @override void dispose(){
    for(final c in [place,weather,condition,notes]){c.dispose();}
    if(!saved){for(final path in newlyCreatedPhotos){try{final file=File(path);if(file.existsSync())file.deleteSync();}catch(_){}}}
    super.dispose();
  }
  Future<void> addPhotos()async{
    final copied=<String>[];
    try{
      final files=await picker.pickMultiImage(imageQuality:88,maxWidth:2200);if(files.isEmpty)return;
      final root=await getApplicationDocumentsDirectory();final folder=Directory(p.join(root.path,'observation_photos'));if(!await folder.exists())await folder.create(recursive:true);
      for(var i=0;i<files.length;i++){
        final ext=p.extension(files[i].path).isEmpty?'.jpg':p.extension(files[i].path);
        final target=p.join(folder.path,'observation_'+DateTime.now().microsecondsSinceEpoch.toString()+'_'+i.toString()+ext);
        final copiedPath=(await File(files[i].path).copy(target)).path;
        copied.add(copiedPath);
        newlyCreatedPhotos.add(copiedPath);
      }
      if(!mounted){
        for(final path in copied){try{final file=File(path);if(await file.exists())await file.delete();}catch(_){}}
        return;
      }
      setState(()=>photos.addAll(copied));_markDirty();
    }catch(e){
      if(mounted){
        if(copied.isNotEmpty){setState(()=>photos.addAll(copied.where((path)=>!photos.contains(path))));_markDirty();}
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Fotos konnten nicht vollständig hinzugefügt werden: '+e.toString())));
      }
    }
  }
  Future<void> removePhoto(String path)async{if(mounted){setState(()=>photos.remove(path));_markDirty();}}
  Future<void> save()async{
    if(saving)return;
    setState(()=>saving=true);
    try{
      await ObservationRepository.instance.saveObservation({'observed_at':observedAt.toIso8601String().substring(0,10),'place':place.text.trim(),'weather':weather.text.trim(),'condition':condition.text.trim(),'notes':notes.text.trim(),'plant_entry_id':plantId,'photos':jsonEncode(photos)},id:widget.row?['id'] as int?);
      saved=true;
      _hasUnsavedChanges=false;
      await PhotoRepository.instance.deleteUnusedPhotos(jsonEncode(removedPhotoPaths({...originalPhotos,...newlyCreatedPhotos},photos)));
      if(mounted){setState(()=>_skipUnsavedGuard=true);WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)Navigator.pop(context);});}
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Beobachtung konnte nicht gespeichert werden: $e')));
    }finally{
      if(mounted)setState(()=>saving=false);
    }
  }
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(top:10),child:TextField(controller:c,minLines:lines,maxLines:lines==1?2:lines,onChanged:(_)=>_markDirty(),decoration:InputDecoration(labelText:label)));
  @override Widget build(BuildContext context)=>UnsavedChangesGuard(hasUnsavedChanges:_hasUnsavedChanges&&!_skipUnsavedGuard,child:Scaffold(
    appBar:AppBar(title:Text(widget.row==null?'Neuer Sammel- oder Beobachtungseintrag':'Eintrag bearbeiten'),actions:[
      if(widget.row!=null)IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{final confirmed=await confirmPermanentDelete(context,title:'Beobachtung löschen?',message:'Die Beobachtung und ihre nicht anderweitig verwendeten Fotos werden dauerhaft gelöscht.');if(!confirmed||!mounted)return;await ObservationRepository.instance.deleteObservation(widget.row!['id'] as int);if(mounted){setState(()=>_skipUnsavedGuard=true);WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)Navigator.pop(context);});}})
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.all(14),children:[
        archivePanel('Sammeln & Beobachten','Datum, Fundort und Umstände festhalten',Icons.nature_people,[
          ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.calendar_month,color:C.gold),title:Text('Datum: ${observedAt.day.toString().padLeft(2,'0')}.${observedAt.month.toString().padLeft(2,'0')}.${observedAt.year}'),
            onTap:()async{final picked=await showDatePicker(context:context,initialDate:observedAt,firstDate:DateTime(1900),lastDate:DateTime(2100));if(picked!=null){setState(()=>observedAt=picked);_markDirty();}}),
          field(place,'Fundort / Standort / Sammelstelle'),field(weather,'Wetter / Umgebung / Bedingungen'),field(condition,'Fundbeschreibung / Zustand / Erscheinungsbild'),
          FutureBuilder<List<Map<String,Object?>>>(future:archiveEntries,builder:(context,snapshot){
            final options=snapshot.data??[];
            return DropdownButtonFormField<int>(initialValue:options.any((e)=>e['id']==plantId)?plantId:null,decoration:const InputDecoration(labelText:'Mit Lexikon-Eintrag verknüpfen'),
              items:[const DropdownMenuItem<int>(value:null,child:Text('Keine Verknüpfung')),...options.map((e)=>DropdownMenuItem<int>(value:e['id'] as int,child:Text(e['title'] as String,overflow:TextOverflow.ellipsis)))],onChanged:(v){setState(()=>plantId=v);_markDirty();});
          }),
          field(notes,'Beobachtungen, Verwendungsideen und persönliche Notizen',lines:5),
        ]),
        archivePanel('Dokumentationsfotos','Mehrere Fotos zum selben Fund oder zur Beobachtung speichern',Icons.photo_library_outlined,[
          if(photos.isNotEmpty)Wrap(spacing:8,runSpacing:8,children:photos.map((path)=>Stack(children:[
            ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.file(File(path),width:94,height:94,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image))),
            Positioned(right:2,top:2,child:InkWell(onTap:()=>removePhoto(path),child:const CircleAvatar(radius:10,child:Icon(Icons.close,size:12))))
          ])).toList()),
          OutlinedButton.icon(onPressed:addPhotos,icon:const Icon(Icons.add_a_photo_outlined),label:const Text('Fotos hinzufügen')),
        ]),
        FilledButton.icon(onPressed:saving?null:save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:Text(saving?'Wird gespeichert ...':'Beobachtung speichern'))
      ])),
  ));
}
