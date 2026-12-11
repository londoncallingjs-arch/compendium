part of '../../main.dart';

class SourceEditorPage extends StatefulWidget{
  final Map<String,Object?>? row;const SourceEditorPage({super.key,this.row});
  @override State<SourceEditorPage> createState()=>_SourceEditorPageState();
}
class _SourceEditorPageState extends State<SourceEditorPage>{
  bool _hasUnsavedChanges = false;
  bool _skipUnsavedGuard = false;
  void _markDirty() { if (!_hasUnsavedChanges) setState(() => _hasUnsavedChanges = true); }
  late final title=TextEditingController(text:widget.row?['title'] as String? ?? '');
  late final author=TextEditingController(text:widget.row?['author'] as String? ?? '');
  late final year=TextEditingController(text:widget.row?['year'] as String? ?? '');
  late final url=TextEditingController(text:widget.row?['url'] as String? ?? '');
  late final tradition=TextEditingController(text:widget.row?['tradition'] as String? ?? '');
  late final locator=TextEditingController(text:widget.row?['locator'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late final original=TextEditingController(text:widget.row?['original_text'] as String? ?? '');
  late String sourceType=widget.row?['source_type'] as String? ?? 'Buch';
  List<Map<String,Object?>> selectedTargets=[];
  bool saving=false;
  late Future<void> targetsLoadFuture;
  final sourceTypes=['Buch','Webseite','Video','TikTok / Social Media','Transkript','Mündliche Überlieferung','Zeitschrift / Artikel','Sonstiges'];
  @override void initState(){super.initState();targetsLoadFuture=_loadTargets();}
  Future<void> _loadTargets()async{
    final id=widget.row?['id'] as int?;if(id==null)return;
    final rows=await SourceRepository.instance.linkedItemsForSource(id);
    if(mounted)setState(()=>selectedTargets=rows.map((r)=>{'target_type':r['target_type'],'target_id':r['target_id'],'title':r['title'],'subtitle':r['subtitle']}).toList());
  }
  @override void dispose(){for(final c in [title,author,year,url,tradition,locator,notes,original]){c.dispose();}super.dispose();}
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(top:10),child:TextField(controller:c,minLines:lines,maxLines:lines==1?2:lines,onChanged:(_)=>_markDirty(),decoration:InputDecoration(labelText:label)));
  Widget panel(String heading,String subtitle,IconData icon,List<Widget> children)=>Container(margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(14),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.4))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon,color:C.paleGold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(heading,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))]))]),const Divider(),...children]));
  Future<void> chooseTargets()async{
    final entries=await EntryRepository.instance.all();final recipes=await RecipeRepository.instance.recipes();if(!mounted)return;
    final selected=Set<String>.from(selectedTargets.map((v)=>'${v['target_type']}:${v['target_id']}'));
    final result=await showDialog<List<String>>(context:context,builder:(dialogContext){var query='';return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(title:const Text('Einträge und Rezepte verknüpfen'),content:SizedBox(width:430,height:480,child:Column(children:[
      TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Archiv durchsuchen ...'),onChanged:(v)=>setDialogState(()=>query=v.toLowerCase())),
      Expanded(child:ListView(children:[
        Text('ARCHIVEINTRÄGE',style:TextStyle(color:C.gold,fontSize:11)),
        ...entries.where((e)=>query.isEmpty||['title','category','kind'].any((k)=>((e[k] as String?)??'').toLowerCase().contains(query))).map((e){final id=e['id'] as int,key='entry:$id';return CheckboxListTile(value:selected.contains(key),title:Text(e['title'] as String),subtitle:Text('Eintrag · ${e['kind']}'),onChanged:(v)=>setDialogState(()=>v==true?selected.add(key):selected.remove(key)));}),
        const Divider(),Text('REZEPTE',style:TextStyle(color:C.gold,fontSize:11)),
        ...recipes.where((e)=>query.isEmpty||['title','recipe_type'].any((k)=>((e[k] as String?)??'').toLowerCase().contains(query))).map((e){final id=e['id'] as int,key='recipe:$id';return CheckboxListTile(value:selected.contains(key),title:Text(e['title'] as String),subtitle:Text('Rezept · ${e['recipe_type']}'),onChanged:(v)=>setDialogState(()=>v==true?selected.add(key):selected.remove(key)));})
      ]))
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(dialogContext,selected.toList()),child:Text('Übernehmen (${selected.length})'))]));});
    if(result!=null&&mounted){final all=[...entries.map((e)=>{'target_type':'entry','target_id':e['id'],'title':e['title'],'subtitle':'Eintrag · ${e['kind']}'}),...recipes.map((e)=>{'target_type':'recipe','target_id':e['id'],'title':e['title'],'subtitle':'Rezept · ${e['recipe_type']}'})];setState(()=>selectedTargets=all.where((v)=>result.contains('${v['target_type']}:${v['target_id']}')).toList());_markDirty();}
  }
  @override Widget build(BuildContext context)=>UnsavedChangesGuard(hasUnsavedChanges:_hasUnsavedChanges&&!_skipUnsavedGuard,child:Scaffold(appBar:AppBar(title:Text(widget.row==null?'Neue Quelle':'Quelle bearbeiten'),actions:[if(widget.row!=null)IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{final ok=await confirmPermanentDelete(context,title:'Quelle löschen?',message:'Die Quelle und ihre Verknüpfungen werden dauerhaft gelöscht.');if(ok&&mounted){await SourceRepository.instance.deleteSource(widget.row!['id'] as int);if(mounted){setState(()=>_skipUnsavedGuard=true);WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)Navigator.pop(context);});}}})]),body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
    panel('Fundstelle','Was ist deine Quelle?',Icons.library_books,[field(title,'Titel / Bezeichnung *'),DropdownButtonFormField<String>(initialValue:sourceType,decoration:const InputDecoration(labelText:'Quellenart'),items:sourceTypes.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v){setState(()=>sourceType=v??sourceType);_markDirty();}),field(author,'Autor / Urheber / Kanal'),field(year,'Erscheinungsjahr / Datum'),field(url,'URL / Link'),field(locator,'Fundstelle: Seite, Kapitel, Abschnitt oder Zeitstempel'),field(tradition,'Tradition / Herkunft / kultureller Zusammenhang')]),
    panel('Inhalt & eigene Einordnung','Was möchtest du daraus bewahren?',Icons.auto_stories,[field(notes,'Zusammenfassung / eigene Notizen / interessante Bedeutungen',lines:5),field(original,'Originaltext / Transkript / Zitat-Auszug',lines:8)]),
    panel('Verknüpfungen','Eine Quelle kann mehreren Einträgen und Rezepten zugeordnet werden.',Icons.hub,[if(selectedTargets.isNotEmpty)Wrap(spacing:6,runSpacing:5,children:selectedTargets.map((v)=>InputChip(label:Text(v['title'] as String),onDeleted:(){setState(()=>selectedTargets.removeWhere((x)=>x['target_type']==v['target_type']&&x['target_id']==v['target_id']));_markDirty();})).toList()),if(selectedTargets.isEmpty)Text('Noch keine Verknüpfungen ausgewählt.',style:TextStyle(color:C.blue,fontSize:12)),OutlinedButton.icon(onPressed:chooseTargets,icon:const Icon(Icons.add_link),label:Text('Einträge & Rezepte auswählen (${selectedTargets.length})'))]),
    FilledButton.icon(onPressed:saving?null:save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:Text(saving?'Wird gespeichert ...':'Quelle speichern'))
  ]))),
  ));
  Future<void> save()async{
    if(saving)return;
    if(title.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel eingeben.')));return;}
    var sourceUrl=url.text.trim();
    if(sourceUrl.isNotEmpty){
      if(!sourceUrl.contains('://'))sourceUrl='https://$sourceUrl';
      final parsed=Uri.tryParse(sourceUrl);
      if(parsed==null||!parsed.hasAuthority||parsed.host.isEmpty||!['http','https'].contains(parsed.scheme.toLowerCase())||parsed.userInfo.isNotEmpty){
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte gib einen gültigen Weblink mit http:// oder https:// ein.')));
        return;
      }
      sourceUrl=parsed.toString();
    }
    setState(()=>saving=true);
    try{
      await targetsLoadFuture;
      if(!mounted)return;
      await SourceRepository.instance.saveSource({'title':title.text.trim(),'source_type':sourceType,'author':author.text.trim(),'year':year.text.trim(),'url':sourceUrl,'tradition':tradition.text.trim(),'locator':locator.text.trim(),'notes':notes.text,'original_text':original.text},id:widget.row?['id'] as int?,targets:selectedTargets);
      _hasUnsavedChanges=false;
      if(mounted){setState(()=>_skipUnsavedGuard=true);WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)Navigator.pop(context);});}
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Quelle konnte nicht gespeichert werden: $e')));
    }finally{
      if(mounted)setState(()=>saving=false);
    }
  }
}
