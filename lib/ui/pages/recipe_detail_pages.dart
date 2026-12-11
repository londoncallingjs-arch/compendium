part of '../../main.dart';

class RecipeDetailPage extends StatefulWidget {
  final Map<String,Object?> recipe;
  const RecipeDetailPage({super.key,required this.recipe});
  @override State<RecipeDetailPage> createState()=>_RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  late Map<String,Object?> recipe=Map<String,Object?>.from(widget.recipe);
  final book=TextEditingController(),page=TextEditingController(),note=TextEditingController();
  late Future<List<Map<String,Object?>>> sources=SourceRepository.instance.sourcesForTarget('recipe',recipe['id'] as int);
  @override void dispose(){book.dispose();page.dispose();note.dispose();super.dispose();}

  Future<void> _reload() async {
    final rows=await ArchiveDb.instance.db.query('recipes',where:'id=?',whereArgs:[recipe['id']],limit:1);
    if(rows.isNotEmpty&&mounted)setState(()=>recipe=Map<String,Object?>.from(rows.first));
    sources=SourceRepository.instance.sourcesForTarget('recipe',recipe['id'] as int);
  }

  Future<void> _edit() async {
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeEditorPage(row:recipe)));
    await _reload();
    if(mounted)CompendiumWidgetService.instance.refresh();
  }

  String _formattedTransferDate() {
    final raw=recipe['transferred_at'] as String? ?? '';
    final date=DateTime.tryParse(raw);
    if(date==null)return raw;
    return '${date.day.toString().padLeft(2,'0')}.${date.month.toString().padLeft(2,'0')}.${date.year}';
  }

  Future<void> _transfer() async {
    book.text=recipe['physical_book'] as String? ?? '';
    page.text=recipe['physical_page'] as String? ?? '';
    note.text=recipe['physical_note'] as String? ?? '';
    final result=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('In mein physisches Grimoire übertragen'),
      content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextField(controller:book,decoration:const InputDecoration(labelText:'Buchname')),
        TextField(controller:page,decoration:const InputDecoration(labelText:'Seitenzahl'),keyboardType:TextInputType.text),
        TextField(controller:note,maxLines:3,decoration:const InputDecoration(labelText:'Notiz')),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Übertragen'))],
    ));
    if(result!=true)return;
    await MediaRecipeService.instance.setPhysicalTransfer(recipe['id'] as int,transferred:true,note:note.text,book:book.text,page:page.text);
    await _reload();
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Im physischen Grimoire vermerkt.')));
  }

  Widget _recipeImage() {
    final path = (recipe['image_asset'] as String? ?? '').trim();
    final fallback = CustomPaint(painter: BotanicalRecipePainter(),child:Center(child:Icon(Icons.local_florist,color:C.paleGold,size:42)));
    Widget image;
    if (path.isEmpty) {
      image = Image.asset('assets/illustrations/recipes/default_recipe.png',fit:BoxFit.cover,errorBuilder:(c,e,s)=>fallback);
    } else if (path.startsWith('assets/')) {
      image = Image.asset(path,fit:BoxFit.cover,errorBuilder:(c,e,s)=>fallback);
    } else {
      image = Image.file(File(path),fit:BoxFit.cover,errorBuilder:(c,e,s)=>fallback);
    }
    return ClipRRect(borderRadius:BorderRadius.circular(14),child:image);
  }

  Widget _section(String title,String content,IconData icon,{String? subtitle})=>Container(
    margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(
      color:C.panel,
      borderRadius:BorderRadius.circular(17),
      border:Border.all(color:C.gold.withValues(alpha:.62),width:1),
      boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.06),blurRadius:12)],
    ),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:C.paleGold,size:21),const SizedBox(width:9),Expanded(child:Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21,shadows:C.headingGlow)))]),
      if(subtitle!=null&&subtitle.isNotEmpty)Padding(padding:const EdgeInsets.only(top:3),child:Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))),
      const SizedBox(height:8),
      Text(content.trim().isEmpty?'Noch keine Angaben hinterlegt.':content,style:TextStyle(color:C.cream,fontSize:15,height:1.35)),
    ]),
  );

  Widget _overview()=>ListView(padding:const EdgeInsets.all(14),children:[
    _section('Intention',(recipe['purpose'] as String? ?? ''),Icons.favorite_border),
    _section('Magische Zuordnungen',[
      if((recipe['best_time'] as String? ?? '').trim().isNotEmpty)'Bester Zeitpunkt: ${recipe['best_time']}',
      if((recipe['moon_phase'] as String? ?? '').trim().isNotEmpty)'Mondphase: ${recipe['moon_phase']}',
      if((recipe['weekday'] as String? ?? '').trim().isNotEmpty)'Wochentag: ${recipe['weekday']}',
      if((recipe['festival'] as String? ?? '').trim().isNotEmpty)'Fest: ${recipe['festival']}',
    ].join('\n'),Icons.nightlight_round),
    _section('Aufbewahrung & Hinweise',[
      if((recipe['preparation_time'] as String? ?? '').trim().isNotEmpty)'Vorbereitung: ${recipe['preparation_time']}',
      if((recipe['steeping_time'] as String? ?? '').trim().isNotEmpty)'Ziehzeit: ${recipe['steeping_time']}',
      if((recipe['shelf_life'] as String? ?? '').trim().isNotEmpty)'Haltbarkeit: ${recipe['shelf_life']}',
      if((recipe['storage'] as String? ?? '').trim().isNotEmpty)'Lagerung: ${recipe['storage']}',
      if((recipe['notes'] as String? ?? '').trim().isNotEmpty)recipe['notes'] as String,
    ].join('\n'),Icons.spa),
  ]);

  Widget _recipe()=>ListView(padding:const EdgeInsets.all(14),children:[
    _section('Zutaten & Materialien',(recipe['ingredients'] as String? ?? ''),Icons.spa_outlined),
    _section('Anleitung',(recipe['method'] as String? ?? ''),Icons.menu_book),
    if((recipe['transcript'] as String? ?? '').trim().isNotEmpty)
      ExpansionTile(title:Text('Original-Transkript',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),children:[Padding(padding:const EdgeInsets.all(14),child:Text(recipe['transcript'] as String,style:TextStyle(color:C.cream)))])
  ]);

  Widget _usage()=>ListView(padding:const EdgeInsets.all(14),children:[
    _section('Verwendung & Zeitpunkt',[
      if((recipe['best_time'] as String? ?? '').trim().isNotEmpty)'Bester Zeitpunkt: ${recipe['best_time']}',
      if((recipe['moon_phase'] as String? ?? '').trim().isNotEmpty)'Mondphase: ${recipe['moon_phase']}',
      if((recipe['weekday'] as String? ?? '').trim().isNotEmpty)'Wochentag: ${recipe['weekday']}',
      if((recipe['festival'] as String? ?? '').trim().isNotEmpty)'Jahreskreis: ${recipe['festival']}',
      if((recipe['preparation_time'] as String? ?? '').trim().isNotEmpty)'Vorbereitungszeit: ${recipe['preparation_time']}',
      if((recipe['steeping_time'] as String? ?? '').trim().isNotEmpty)'Ziehzeit: ${recipe['steeping_time']}',
      if((recipe['shelf_life'] as String? ?? '').trim().isNotEmpty)'Haltbarkeit: ${recipe['shelf_life']}',
      if((recipe['storage'] as String? ?? '').trim().isNotEmpty)'Aufbewahrung: ${recipe['storage']}',
    ].join('\n'),Icons.auto_awesome),
  ]);

  Widget _sources()=>FutureBuilder<List<Map<String,Object?>>>(future:sources,builder:(context,snapshot){
    if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
    final rows=snapshot.data??[];
    return ListView(padding:const EdgeInsets.all(14),children:[
      if(rows.isEmpty)_section('Quellen','Für dieses Rezept sind noch keine Quellen verknüpft.',Icons.menu_book)
      else ...rows.map((r)=>_section(r['title'] as String,(r['author'] as String? ?? '')+'\n'+(r['url'] as String? ?? '')+'\n'+(r['locator'] as String? ?? ''),Icons.menu_book)),
    ]);
  });

  @override Widget build(BuildContext context) {
    final transferred=(recipe['transferred_at'] as String? ?? '').isNotEmpty;
    final id=recipe['id'] as int;
    return DefaultTabController(length:4,child:Scaffold(
      appBar:AppBar(title:const Text('Ritual'),actions:[IconButton(tooltip:'Bearbeiten',onPressed:_edit,icon:const Icon(Icons.edit_outlined)),const Icon(Icons.auto_awesome,color:C.gold)]),
      body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(14,12,14,10),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Container(width:116,height:128,decoration:BoxDecoration(borderRadius:BorderRadius.circular(15),gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),border:Border.all(color:C.gold,width:1.2)),child:_recipeImage()),
          const SizedBox(width:13),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(recipe['recipe_type'] as String? ?? 'Ritual',style:TextStyle(color:C.blue,fontSize:12,letterSpacing:1.4)),
            Text(recipe['title'] as String? ?? 'Unbenanntes Rezept',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:26,shadows:C.headingGlow,height:1.05)),
            const SizedBox(height:8),
            Text((recipe['platform'] as String? ?? '').isEmpty?'':(recipe['platform'] as String)+' · '+(recipe['creator'] as String? ?? ''),style:TextStyle(color:C.muted,fontSize:11)),
            Row(children:[Icon(transferred?Icons.check_circle:Icons.bookmark_border,color:C.gold,size:16),const SizedBox(width:5),Expanded(child:Text(transferred?'Ins physische Grimoire übertragen':'Noch nicht übertragen',style:TextStyle(color:C.cream,fontSize:11)))]),
          ])),
        ])),
        TabBar(isScrollable:true,tabAlignment:TabAlignment.center,indicatorColor:C.gold,labelColor:C.paleGold,unselectedLabelColor:C.blue,labelStyle:TextStyle(fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:16),tabs:const [Tab(text:'Überblick'),Tab(text:'Rezept'),Tab(text:'Verwendung'),Tab(text:'Quellen')]),
        Expanded(child:TabBarView(children:[_overview(),_recipe(),_usage(),_sources()])),
        Container(margin:const EdgeInsets.fromLTRB(12,8,12,12),padding:const EdgeInsets.all(12),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold,width:1.4),boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.12),blurRadius:14)]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[Icon(Icons.check_box_outlined,color:C.paleGold,size:22),const SizedBox(width:8),Expanded(child:Text('In mein physisches Grimoire übertragen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18,shadows:C.headingGlow))),IconButton(onPressed:_transfer,icon:const Icon(Icons.edit_outlined,color:C.gold),tooltip:'Übertragungsdaten bearbeiten')]),
          Text(transferred?'Am: ${_formattedTransferDate()}  ·  Buch: ${recipe['physical_book']??'—'}  ·  Seite: ${recipe['physical_page']??'—'}':'Noch nicht übertragen · Tippe auf das Häkchen, um den Eintrag zu dokumentieren.',style:TextStyle(color:C.cream,fontSize:11)),
          if((recipe['physical_note'] as String? ?? '').trim().isNotEmpty)Text(recipe['physical_note'] as String,style:TextStyle(color:C.blue,fontSize:11)),
          Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:_transfer,icon:Icon(transferred?Icons.edit:Icons.check,color:C.gold),label:Text(transferred?'Bearbeiten':'Übertragen'))),
        ])),
      ])),
    ));
  }
}

class BotanicalRecipePainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size) {
    final paint=Paint()..color=C.gold.withValues(alpha:.7)..style=PaintingStyle.stroke..strokeWidth=1.1;
    final leaf=Paint()..color=(C.dark ? C.gold.withValues(alpha:.72) : C.warmGlow.withValues(alpha:.72));
    for(var i=0;i<5;i++){
      final x=size.width*(.18+i*.16);
      final y=size.height*(.25+(i.isEven?.08:-.06));
      canvas.drawOval(Rect.fromCenter(center:Offset(x,y),width:13,height:24),leaf);
      canvas.drawLine(Offset(size.width*.12,size.height*.82),Offset(x,y),paint);
    }
    canvas.drawCircle(Offset(size.width*.5,size.height*.42),20,paint);
    canvas.drawCircle(Offset(size.width*.5,size.height*.42),9,paint);
    canvas.drawArc(Rect.fromLTWH(10,10,size.width-20,size.height-20),.2,2.1,false,paint);
  }
  @override bool shouldRepaint(covariant BotanicalRecipePainter oldDelegate)=>false;
}


class PhysicalGrimoirePage extends StatefulWidget {
  const PhysicalGrimoirePage({super.key});
  @override State<PhysicalGrimoirePage> createState()=>_PhysicalGrimoirePageState();
}
class _PhysicalGrimoirePageState extends State<PhysicalGrimoirePage> {
  late Future<List<dynamic>> future=_load();
  Future<List<dynamic>> _load() async {
    final results=await Future.wait([
      RecipeRepository.instance.recipes(),
      EntryRepository.instance.all(),
    ]);
    final recipes=results[0].where((r)=>(r['transferred_at'] as String? ?? '').isNotEmpty).toList();
    final entries=results[1].where((e)=>(e['transferred'] as int? ?? 0)==1).toList();
    return [...recipes.map((r)=>{'kind':'recipe','row':r}),...entries.map((e)=>{'kind':'entry','row':e})];
  }
  Future<void> _refresh()async{setState(()=>future=_load());}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Mein physisches Grimoire'),actions:[IconButton(onPressed:_refresh,icon:const Icon(Icons.refresh))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:FutureBuilder<List<dynamic>>(future:future,builder:(context,snapshot){
      if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
      if(snapshot.hasError)return Center(child:Text('Das Grimoire konnte nicht geladen werden: ${snapshot.error}'));
      final rows=snapshot.data??[];
      if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
        Icon(Icons.menu_book,color:C.gold,size:48),
        const SizedBox(height:12),
        Text('Dein physisches Grimoire wartet auf Einträge',textAlign:TextAlign.center,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:22)),
        const SizedBox(height:7),
        Text('Übertragene Rezepte und Archiv-Einträge erscheinen hier gesammelt.',textAlign:TextAlign.center,style:TextStyle(color:C.blue)),
      ])));
      return ListView(padding:const EdgeInsets.all(14),children:[
        Container(padding:const EdgeInsets.all(15),margin:const EdgeInsets.only(bottom:12),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.65))),child:Row(children:[
          Icon(Icons.auto_stories,color:C.paleGold,size:28),const SizedBox(width:11),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Deine übertragenen Seiten',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
            Text('${rows.length} Einträge im physischen Grimoire',style:TextStyle(color:C.blue,fontSize:11)),
          ]))
        ])),
        ...rows.map((item){
          final row=item['row'] as Map<String,Object?>;
          final isRecipe=item['kind']=='recipe';
          final detail=[if(isRecipe&&(row['physical_book'] as String? ?? '').isNotEmpty)row['physical_book'],if(isRecipe&&(row['physical_page'] as String? ?? '').isNotEmpty)'Seite ${row['physical_page']}',if(isRecipe)row['transferred_at'] else row['book'],if(!isRecipe)row['page']].where((v)=>v!=null&&v.toString().isNotEmpty).join(' · ');
          return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),child:ListTile(
            leading:Icon(isRecipe?Icons.spa_outlined:Icons.menu_book,color:C.paleGold),
            title:Text(row['title'] as String? ?? 'Ohne Titel',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18)),
            subtitle:Text(detail.isEmpty?'Übertragen':detail,style:TextStyle(color:C.blue,fontSize:11)),
            trailing:const Icon(Icons.chevron_right,color:C.gold),
            onTap:()async{
              if(isRecipe)await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeDetailPage(recipe:row)));
              else await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));
              if(mounted)_refresh();
            },
          ));
        }),
      ]);
    })),
  );
}
