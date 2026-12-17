part of '../../main.dart';

class CollectionManagementPage extends StatefulWidget {
  const CollectionManagementPage({super.key});
  @override State<CollectionManagementPage> createState()=>_CollectionManagementPageState();
}
class _CollectionManagementPageState extends State<CollectionManagementPage> {
  final search=TextEditingController();
  final collectionScrollController=ScrollController();
  String? status,category;
  int? listId;
  late Future<List<Map<String,Object?>>> future,listsFuture,categoriesFuture;
  @override void initState(){super.initState();_reload();}
  @override void dispose(){search.dispose();collectionScrollController.dispose();super.dispose();}
  void _reload(){future=CollectionRepository.instance.entries(query:search.text,status:status,category:category,listId:listId);listsFuture=CollectionRepository.instance.lists();categoriesFuture=CollectionRepository.instance.categories();}
  void refresh(){
    final offset=collectionScrollController.hasClients?collectionScrollController.offset:0.0;
    setState(_reload);
    WidgetsBinding.instance.addPostFrameCallback((_){
      if(!mounted||!collectionScrollController.hasClients)return;
      final position=collectionScrollController.position;
      collectionScrollController.jumpTo(offset.clamp(0.0,position.maxScrollExtent));
    });
  }
  Future<void> _addName(String title,Future<void> Function(String) save)async{
    final c=TextEditingController();
    final value=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:Text(title),content:TextField(controller:c,autofocus:true,decoration:const InputDecoration(labelText:'Name')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,c.text),child:const Text('Speichern'))]));
    c.dispose();if(value==null||value.trim().isEmpty)return;
    try{await save(value);if(mounted)refresh();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Speichern fehlgeschlagen: '+e.toString())));}
  }
  Future<void> _manageLists(Map<String,Object?> entry,List<Map<String,Object?>> lists)async{
    final selected=(await CollectionRepository.instance.listIdsForEntry(entry['id'] as int)).toSet();if(!mounted)return;
    final result=await showDialog<Set<int>>(context:context,builder:(ctx){final values=Set<int>.from(selected);return StatefulBuilder(builder:(ctx,setLocal)=>AlertDialog(title:Text('Listen für '+(entry['title'] as String)),content:SizedBox(width:360,child:lists.isEmpty?const Text('Lege zuerst eine eigene Liste an.'):Column(mainAxisSize:MainAxisSize.min,children:lists.map((l){final id=l['id'] as int;return CheckboxListTile(value:values.contains(id),title:Text(l['name'] as String),onChanged:(v)=>setLocal(()=>v==true?values.add(id):values.remove(id)));}).toList())),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,values),child:const Text('Übernehmen'))]));});
    if(result!=null){await CollectionRepository.instance.setEntryLists(entry['id'] as int,result.toList());if(mounted)refresh();}
  }
  Future<void> _changeStatus(Map<String,Object?> entry)async{
    final current=entry['inventory'] as String? ?? 'Unbekannt';
    final value=await showModalBottomSheet<String>(context:context,backgroundColor:C.panel,builder:(ctx)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:CollectionRepository.statuses.map((v)=>ListTile(title:Text(v),leading:Icon(v==current?Icons.radio_button_checked:Icons.radio_button_unchecked,color:C.gold),onTap:()=>Navigator.pop(ctx,v))).toList())));
    if(value!=null){await CollectionRepository.instance.setStatus(entry['id'] as int,value);if(mounted)refresh();}
  }
  Future<void> _changeCategory(Map<String,Object?> entry,List<Map<String,Object?>> cats)async{
    String value=entry['category'] as String? ?? '';
    final chosen=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Kategorie zuweisen'),content:DropdownButtonFormField<String>(initialValue:cats.any((c)=>c['name']==value)?value:null,decoration:const InputDecoration(labelText:'Kategorie'),items:[const DropdownMenuItem(value:'',child:Text('Keine Kategorie')),...cats.map((c)=>DropdownMenuItem(value:c['name'] as String,child:Text(c['name'] as String)))],onChanged:(v)=>value=v??''),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,value),child:const Text('Speichern'))]));
    if(chosen!=null){await CollectionRepository.instance.setCategory(entry['id'] as int,chosen);if(mounted)refresh();}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Sammlungen'),actions:[
      IconButton(tooltip:'Liste anlegen',onPressed:()=>_addName('Eigene Liste anlegen',(n) async {await CollectionRepository.instance.saveList(name:n);}),icon:const Icon(Icons.playlist_add)),
      IconButton(tooltip:'Kategorie anlegen',onPressed:()=>_addName('Eigene Kategorie anlegen',(n) async {await CollectionRepository.instance.saveCategory(name:n);}),icon:const Icon(Icons.create_new_folder_outlined)),
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
      if(MediaQuery.viewInsetsOf(context).bottom==0)Padding(padding:const EdgeInsets.fromLTRB(14,10,14,6),child:Row(children:[Icon(Icons.collections_bookmark_outlined,color:C.paleGold,size:25),const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Meine Sammlung',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:22)),Text('Listen · Kategorien · Bestandsstatus',style:TextStyle(color:C.blue,fontSize:11))]))])),
      Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:ArchiveSearchField(controller:search,hintText:'Einträge durchsuchen',onChanged:(_)=>refresh())),
      if(MediaQuery.viewInsetsOf(context).bottom==0)Padding(padding:const EdgeInsets.fromLTRB(14,8,14,0),child:FutureBuilder<List<Map<String,Object?>>>(future:listsFuture,builder:(ctx,s){final rows=s.data??[];return DropdownButtonFormField<int?>(initialValue:listId,decoration:const InputDecoration(labelText:'Eigene Liste'),items:[const DropdownMenuItem<int?>(value:null,child:Text('Alle Listen')),...rows.map((r)=>DropdownMenuItem<int?>(value:r['id'] as int,child:Text(r['name'] as String)))],onChanged:(v){setState((){listId=v;_reload();});});})),
      if(MediaQuery.viewInsetsOf(context).bottom==0)Padding(padding:const EdgeInsets.fromLTRB(14,8,14,0),child:FutureBuilder<List<Map<String,Object?>>>(future:categoriesFuture,builder:(ctx,s){final rows=s.data??[];return DropdownButtonFormField<String?>(initialValue:category,decoration:const InputDecoration(labelText:'Kategorie'),items:[const DropdownMenuItem<String?>(value:null,child:Text('Alle Kategorien')),...rows.map((r)=>DropdownMenuItem<String?>(value:r['name'] as String,child:Text(r['name'] as String)))],onChanged:(v){setState((){category=v;_reload();});});})),
      if(MediaQuery.viewInsetsOf(context).bottom==0)Padding(padding:const EdgeInsets.fromLTRB(14,8,14,0),child:DropdownButtonFormField<String?>(initialValue:status,decoration:const InputDecoration(labelText:'Sammlungsstatus'),items:[const DropdownMenuItem<String?>(value:null,child:Text('Alle Status')),...CollectionRepository.statuses.map((v)=>DropdownMenuItem<String?>(value:v,child:Text(v)))],onChanged:(v){setState((){status=v;_reload();});})),
      Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(ctx,s){
        if(s.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(s.hasError)return Center(child:Text('Sammlung konnte nicht geladen werden: '+s.error.toString()));
        final rows=s.data??[];if(rows.isEmpty)return Center(child:Text('Keine passenden Einträge gefunden.',style:TextStyle(color:C.blue)));
        return FutureBuilder<List<Map<String,Object?>>>(future:listsFuture,builder:(ctx,ls)=>FutureBuilder<List<Map<String,Object?>>>(future:categoriesFuture,builder:(ctx,cs)=>ListView.builder(key:const PageStorageKey<String>('my-collection-entries'),controller:collectionScrollController,padding:const EdgeInsets.fromLTRB(14,8,14,24),itemCount:rows.length,itemBuilder:(ctx,index){
          final e=rows[index];
          return Card(child:ListTile(contentPadding:const EdgeInsets.fromLTRB(13,5,7,5),title:Text(e['title'] as String? ?? 'Ohne Titel',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),subtitle:Text((e['kind']??'').toString()+' · '+((e['category']??'Ohne Kategorie').toString()),style:TextStyle(color:C.blue,fontSize:11)),trailing:PopupMenuButton<String>(icon:Icon(Icons.more_vert,color:C.gold),onSelected:(v)async{if(v=='lists')await _manageLists(e,ls.data??[]);if(v=='category')await _changeCategory(e,cs.data??[]);if(v=='open'){await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:e)));if(mounted)refresh();}},itemBuilder:(_)=>const [PopupMenuItem(value:'lists',child:Text('Zu eigenen Listen hinzufügen')),PopupMenuItem(value:'category',child:Text('Kategorie ändern')),PopupMenuItem(value:'open',child:Text('Eintrag öffnen'))]),onTap:()=>_changeStatus(e)));
        })));
      })),
    ])),
  );
}
