part of '../../main.dart';

class FestivalPage extends StatefulWidget {
  const FestivalPage({super.key});
  @override State<FestivalPage> createState()=>_FestivalPageState();
}

class _FestivalPageState extends State<FestivalPage> {
  int? selectedTradition;
  String query='';
  final searchController=TextEditingController();
  List<Map<String,Object?>> traditions=[];
  List<Map<String,Object?>> festivals=[];
  bool loading=true;

  @override void initState(){super.initState();_load();}
  @override void dispose(){searchController.dispose();super.dispose();}
  Future<void> _load() async {
    setState(()=>loading=true);
    try{
      final loadedTraditions=await FestivalRepository.instance.traditions();
      final loadedFestivals=await FestivalRepository.instance.festivals(traditionId:selectedTradition,query:query);
      if(!mounted)return;
      setState((){
        traditions=loadedTraditions;
        festivals=loadedFestivals;
        if(selectedTradition!=null&&!traditions.any((t)=>t['id']==selectedTradition))selectedTradition=null;
        loading=false;
      });
      CompendiumWidgetService.instance.refresh();
    }catch(e){
      if(mounted)setState(()=>loading=false);
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Feste konnten nicht geladen werden: $e')));
    }
  }

  Future<void> _createTradition() async {
    final name=TextEditingController(),region=TextEditingController(),description=TextEditingController();
    final saved=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Eigene Tradition anlegen'),
      content:SizedBox(width:420,child:SingleChildScrollView(child:Column(children:[
        TextField(controller:name,decoration:const InputDecoration(labelText:'Name der Tradition / Kategorie')),
        TextField(controller:region,decoration:const InputDecoration(labelText:'Region / kultureller Bezug')),
        TextField(controller:description,maxLines:3,decoration:const InputDecoration(labelText:'Beschreibung')),
      ]))),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Abbrechen')),
        FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Anlegen')),
      ],
    ));
    if(saved==true){
      try{
        final id=await FestivalRepository.instance.saveTradition(name:name.text,region:region.text,description:description.text);
        if(mounted)setState(()=>selectedTradition=id);
      }catch(e){
        if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));
      }
      await _load();
    }
    name.dispose();region.dispose();description.dispose();
  }

  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Feste & Jahreskreis'),actions:[
      IconButton(tooltip:'Eigene Tradition anlegen',onPressed:_createTradition,icon:const Icon(Icons.category_outlined)),
      IconButton(tooltip:'Fest anlegen',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const FestivalEditorPage())).then((_)=>_load()),icon:const Icon(Icons.add_circle_outline)),
    ]),
    body:Container(
      decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.navy,C.black])),
      child:Column(children:[
        const IllustratedPageHeader(asset:'assets/illustrations/categories/moon_calendar.png',title:'Mondarchiv',subtitle:'Mondphasen · Jahreskreis · Feste und Traditionen'),
        Padding(padding:const EdgeInsets.fromLTRB(14,2,14,8),child:Column(children:[
          ArchiveSearchField(controller:searchController,hintText:'Feste, Bräuche oder Regionen suchen',onChanged:(v){query=v;_load();}),
          const SizedBox(height:9),
          DropdownButtonFormField<int?>(
            initialValue:selectedTradition,
            decoration:const InputDecoration(labelText:'Tradition / Kultur filtern'),
            items:[
              const DropdownMenuItem<int?>(value:null,child:Text('Alle Traditionen')),
              ...traditions.map((t)=>DropdownMenuItem<int?>(value:t['id'] as int,child:Text(t['name'] as String))),
            ],
            onChanged:(v){setState(()=>selectedTradition=v);_load();},
          ),
          const SizedBox(height:6),
          Row(children:[
            Expanded(child:Text('${festivals.length} Feste im Archiv',style:TextStyle(color:C.blue,fontSize:11))),
            TextButton.icon(onPressed:_createTradition,icon:const Icon(Icons.add,size:16),label:const Text('Tradition')),
            TextButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const FestivalEditorPage())).then((_)=>_load()),icon:const Icon(Icons.add,size:16),label:const Text('Fest')),
          ]),
        ])),
        Expanded(child:loading?const Center(child:CircularProgressIndicator()):festivals.isEmpty
          ?Center(child:Text('Keine Feste für diesen Filter gefunden.',style:TextStyle(color:C.blue)))
          :Builder(builder:(context){
            final todayItems=festivals.where((f)=>f['occurrence_status']=='today').toList();
            final upcomingItems=festivals.where((f)=>f['occurrence_status']=='upcoming').toList();
            final pastItems=festivals.where((f)=>f['occurrence_status']=='past').toList();
            final undatedItems=festivals.where((f)=>f['occurrence_status']=='undated').toList();
            final rows=<Widget>[];
            void heading(String label,int count) {
              rows.add(Padding(
                padding:const EdgeInsets.fromLTRB(4,12,4,8),
                child:Row(children:[
                  Expanded(child:Text(label,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19))),
                  Text('$count',style:TextStyle(color:C.blue,fontSize:11)),
                ]),
              ));
            }
            void addCards(List<Map<String,Object?>> items) {
              for(final festival in items) {
                final rawDate=(festival['occurrence_date']??'').toString();
                final parsed=DateTime.tryParse(rawDate);
                final date=parsed==null?'':' · ${parsed.day.toString().padLeft(2,'0')}.${parsed.month.toString().padLeft(2,'0')}.${parsed.year}';
                rows.add(Card(
                  margin:const EdgeInsets.only(bottom:10),
                  child:InkWell(
                    borderRadius:BorderRadius.circular(15),
                    onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>FestivalDetailPage(festivalId:festival['id'] as int))).then((_)=>_load()),
                    child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                      Row(children:[
                        Expanded(child:Text(festival['name'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20))),
                        if((festival['is_custom'] as int? ?? 0)==1)const Chip(label:Text('Eigenes Fest')),
                        Icon(Icons.chevron_right,color:C.gold),
                      ]),
                      Text(festival['tradition_name'] as String,style:TextStyle(color:C.blue,fontSize:11)),
                      const SizedBox(height:5),
                      Text('${festival['date_value']}$date',style:TextStyle(color:C.cream,fontSize:12)),
                      if((festival['seasonal_background'] as String).isNotEmpty)
                        Padding(padding:const EdgeInsets.only(top:6),child:Text(festival['seasonal_background'] as String,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.muted,fontSize:12))),
                    ])),
                  ),
                ));
              }
            }
            heading('Heute',todayItems.length); addCards(todayItems);
            heading('Kommende Feste',upcomingItems.length); addCards(upcomingItems);
            heading('Vergangene Feste',pastItems.length); addCards(pastItems);
            if(undatedItems.isNotEmpty){heading('Ohne berechenbaren Termin',undatedItems.length);addCards(undatedItems);}
            return ListView(padding:const EdgeInsets.fromLTRB(14,4,14,20),children:rows);
          })),

      ]),
    ),
    floatingActionButton:FloatingActionButton.extended(
      onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const FestivalEditorPage())).then((_)=>_load()),
      icon:const Icon(Icons.add),label:const Text('Fest hinzufügen'),
    ),
  );
}

class FestivalDetailPage extends StatefulWidget {
  final int festivalId;
  const FestivalDetailPage({super.key,required this.festivalId});
  @override State<FestivalDetailPage> createState()=>_FestivalDetailPageState();
}
class _FestivalDetailPageState extends State<FestivalDetailPage> {
  Map<String,Object?>? festival;
  List<Map<String,Object?>> materials=[],sources=[];
  @override void initState(){super.initState();_load();}
  Future<void> _load()async{
    final row=await FestivalRepository.instance.festival(widget.festivalId);
    final linkedMaterials=await FestivalRepository.instance.linkedMaterials(widget.festivalId);
    final linkedSources=await FestivalRepository.instance.linkedSources(widget.festivalId);
    if(mounted)setState((){festival=row;materials=linkedMaterials;sources=linkedSources;});
  }
  Widget _section(String title,String value,IconData icon){
    if(value.trim().isEmpty)return const SizedBox.shrink();
    return Padding(padding:const EdgeInsets.only(bottom:14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:C.paleGold,size:18),const SizedBox(width:8),Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:17,fontStyle:FontStyle.italic))]),
      const SizedBox(height:5),Text(value,style:TextStyle(color:C.cream,height:1.45,fontSize:13)),
    ]));
  }
  @override Widget build(BuildContext context){
    final f=festival;
    return Scaffold(
      appBar:AppBar(title:Text((f?['name'] as String?)??'Fest')),
      body:f==null?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
        Text(f['tradition_name'] as String,style:TextStyle(color:C.blue,fontSize:12)),
        const SizedBox(height:8),
        Text(f['date_value'] as String,style:TextStyle(color:C.paleGold,fontSize:18)),
        Text(f['date_rule'] as String,style:TextStyle(color:C.muted,fontSize:12)),
        const Divider(height:25),
        _section('Region / kultureller Kontext',f['region'] as String,Icons.public),
        _section('Regionale Bräuche',f['customs'] as String,Icons.local_florist),
        _section('Saisonaler Hintergrund',f['seasonal_background'] as String,Icons.wb_twilight),
        _section('Historische Einordnung',f['historical_context'] as String,Icons.history_edu),
        _section('Quellenhinweise',f['source_notes'] as String,Icons.menu_book),
        if(materials.isNotEmpty)...[
          Text('Verknüpfte Archivmaterialien',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
          ...materials.map((m)=>ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.eco,color:C.gold),title:Text(m['title'] as String,style:TextStyle(color:C.cream)),subtitle:Text('${m['kind']} · ${m['category']??''}',style:TextStyle(color:C.blue,fontSize:11)))),
        ],
        if(sources.isNotEmpty)...[
          Text('Quellen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
          ...sources.map((s)=>ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.menu_book,color:C.gold),title:Text(s['title'] as String,style:TextStyle(color:C.cream)),subtitle:Text('${s['author']??''} · ${s['year']??''}',style:TextStyle(color:C.blue,fontSize:11)))),
        ],
        const SizedBox(height:10),
        FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>FestivalEditorPage(festivalId:widget.festivalId))).then((_)=>_load()),icon:const Icon(Icons.edit),label:const Text('Fest bearbeiten')),
      ]),
    );
  }
}

class FestivalEditorPage extends StatefulWidget {
  final int? festivalId;
  const FestivalEditorPage({super.key,this.festivalId});
  @override State<FestivalEditorPage> createState()=>_FestivalEditorPageState();
}
class _FestivalEditorPageState extends State<FestivalEditorPage> {
  final name=TextEditingController(),region=TextEditingController(),dateValue=TextEditingController(),dateRule=TextEditingController(),customs=TextEditingController(),seasonal=TextEditingController(),history=TextEditingController(),sourceNotes=TextEditingController();
  List<Map<String,Object?>> traditions=[],entries=[],sources=[];
  int? traditionId;
  String dateType='fixed';
  Set<int> materialIds={},sourceIds={};
  bool loading=true,saving=false;
  bool isCustom=true;
  @override void initState(){super.initState();_load();}
  @override void dispose(){for(final c in [name,region,dateValue,dateRule,customs,seasonal,history,sourceNotes]){c.dispose();}super.dispose();}
  Future<void> _load()async{
    final data=await Future.wait([
      FestivalRepository.instance.traditions(),
      EntryRepository.instance.all(),
      SourceRepository.instance.sources(),
    ]);
    traditions=data[0];entries=data[1];sources=data[2];
    if(widget.festivalId!=null){
      final f=await FestivalRepository.instance.festival(widget.festivalId!);
      if(f!=null){
        name.text=f['name'] as String? ?? '';
        region.text=f['region'] as String? ?? '';
        dateValue.text=f['date_value'] as String? ?? '';
        dateRule.text=f['date_rule'] as String? ?? '';
        customs.text=f['customs'] as String? ?? '';
        seasonal.text=f['seasonal_background'] as String? ?? '';
        history.text=f['historical_context'] as String? ?? '';
        sourceNotes.text=f['source_notes'] as String? ?? '';
        traditionId=f['tradition_id'] as int?;
        dateType=f['date_type'] as String? ?? 'fixed';
        materialIds=Set<int>.from((f['material_ids'] as List?)??[]);
        sourceIds=Set<int>.from((f['source_ids'] as List?)??[]);
        isCustom=(f['is_custom'] as int? ?? 0)==1;
      }
    }
    if(traditionId==null&&traditions.isNotEmpty)traditionId=traditions.first['id'] as int;
    if(mounted)setState(()=>loading=false);
  }
  Widget _field(TextEditingController c,String label,{int lines=1})=>Padding(
    padding:const EdgeInsets.only(bottom:10),
    child:TextField(controller:c,maxLines:lines,decoration:InputDecoration(labelText:label)),
  );
  Future<void> _save()async{
    if(saving||traditionId==null)return;
    setState(()=>saving=true);
    try{
      await FestivalRepository.instance.saveFestival(
        id:widget.festivalId,name:name.text,traditionId:traditionId!,
        region:region.text,dateType:dateType,dateValue:dateValue.text,
        dateRule:dateRule.text,customs:customs.text,seasonalBackground:seasonal.text,
        historicalContext:history.text,sourceNotes:sourceNotes.text,
        materialIds:materialIds.toList(),sourceIds:sourceIds.toList(),isCustom:isCustom,
      );
      if(mounted)Navigator.pop(context);
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Fest konnte nicht gespeichert werden: $e')));
    }finally{if(mounted)setState(()=>saving=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.festivalId==null?'Eigenes Fest anlegen':'Fest bearbeiten')),
    body:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(15),children:[
      _field(name,'Name des Festes *'),
      DropdownButtonFormField<int>(
        initialValue:traditionId,decoration:const InputDecoration(labelText:'Tradition / Kultur'),
        items:traditions.map((t)=>DropdownMenuItem(value:t['id'] as int,child:Text(t['name'] as String))).toList(),
        onChanged:(v)=>setState(()=>traditionId=v),
      ),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(
        onPressed:()async{
          final c=TextEditingController();
          final result=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(
            title:const Text('Neue Tradition'),content:TextField(controller:c,decoration:const InputDecoration(labelText:'Name')),
            actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,c.text),child:const Text('Anlegen'))],
          ));
          if(result!=null&&result.trim().isNotEmpty){
            try{
              final id=await FestivalRepository.instance.saveTradition(name:result);
              await _load();
              if(mounted)setState(()=>traditionId=id);
            }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.toString())));}
          }
          c.dispose();
        },icon:const Icon(Icons.add),label:const Text('Eigene Tradition hinzufügen'))),
      _field(region,'Region / kultureller Bezug'),
      const SizedBox(height:8),
      DropdownButtonFormField<String>(
        initialValue:dateType,decoration:const InputDecoration(labelText:'Datumsberechnung'),
        items:const [
          DropdownMenuItem(value:'fixed',child:Text('Festes Kalenderdatum')),
          DropdownMenuItem(value:'solar',child:Text('Sonnenstand / Sonnenwende / Tagundnachtgleiche')),
          DropdownMenuItem(value:'lunar',child:Text('Mondphase / Mondkalender')),
          DropdownMenuItem(value:'seasonal',child:Text('Saisonaler Zeitraum')),
          DropdownMenuItem(value:'variable',child:Text('Regional / beweglich')),
        ],onChanged:(v)=>setState(()=>dateType=v??dateType),
      ),
      const SizedBox(height:8),
      _field(dateValue,'Datum / Zeitraum / Mondphase'),
      _field(dateRule,'Berechnungsregel / regionale Terminvariante',lines:2),
      _field(customs,'Regionale Bräuche und eigene Ergänzungen',lines:4),
      _field(seasonal,'Saisonaler Hintergrund',lines:3),
      _field(history,'Historische Einordnung und Quellenkritik',lines:4),
      _field(sourceNotes,'Quellenangaben / Literatur / Links',lines:3),
      const Divider(height:25),
      Text('Mit Wissensarchiv verknüpfen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:20)),
      Text('Wähle Kräuter, Steine, Materialien oder andere vorhandene Einträge.',style:TextStyle(color:C.blue,fontSize:12)),
      ExpansionTile(
        title:Text('Materialien und Einträge (${materialIds.length})'),
        children:entries.map((e){
          final id=e['id'] as int;
          return CheckboxListTile(
            value:materialIds.contains(id),title:Text(e['title'] as String),
            subtitle:Text('${e['kind']} · ${e['category']??''}',style:TextStyle(color:C.blue,fontSize:11)),
            onChanged:(v)=>setState(()=>v==true?materialIds.add(id):materialIds.remove(id)),
          );
        }).toList(),
      ),
      ExpansionTile(
        title:Text('Quellen verknüpfen (${sourceIds.length})'),
        children:sources.map((s){
          final id=s['id'] as int;
          return CheckboxListTile(
            value:sourceIds.contains(id),title:Text(s['title'] as String),
            subtitle:Text('${s['author']??''} · ${s['year']??''}',style:TextStyle(color:C.blue,fontSize:11)),
            onChanged:(v)=>setState(()=>v==true?sourceIds.add(id):sourceIds.remove(id)),
          );
        }).toList(),
      ),
      SwitchListTile(
        contentPadding:EdgeInsets.zero,value:isCustom,
        title:const Text('Eigenes Fest / eigener Eintrag'),
        onChanged:(v)=>setState(()=>isCustom=v),
      ),
      const SizedBox(height:10),
      FilledButton.icon(onPressed:saving?null:_save,
        icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),
        label:Text(saving?'Wird gespeichert …':'Fest speichern')),
    ]),
  );
}
