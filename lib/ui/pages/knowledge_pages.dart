part of '../../main.dart';

class KnowledgeMapPage extends StatefulWidget {
  const KnowledgeMapPage({super.key});
  @override State<KnowledgeMapPage> createState()=>_KnowledgeMapPageState();
}
class _KnowledgeMapPageState extends State<KnowledgeMapPage> {
  late Future<List<Map<String,Object?>>> _entries=EntryRepository.instance.all();
  late Future<List<Map<String,Object?>>> _links=EntryRepository.instance.allLinks();
  final search=TextEditingController();
  String selectedKind='Alle';
  void _reload(){setState((){_entries=EntryRepository.instance.all();_links=EntryRepository.instance.allLinks();});}
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(tr('knowledge_map')),actions:[IconButton(onPressed:_reload,icon:const Icon(Icons.refresh))]),
    body:FutureBuilder<List<Map<String,Object?>>>(
      future:_entries,builder:(context,entrySnap){
        if(!entrySnap.hasData)return const Center(child:CircularProgressIndicator());
        final allEntries=entrySnap.data!;
        final entries=allEntries.where((e)=>(selectedKind=='Alle'||e['kind']==selectedKind)&&
          (search.text.trim().isEmpty||['title','category','kind','tags'].any((k)=>(e[k] as String? ?? '').toLowerCase().contains(search.text.trim().toLowerCase())))).toList();
        return FutureBuilder<List<Map<String,Object?>>>(
          future:_links,builder:(context,linkSnap){
            if(!linkSnap.hasData)return const Center(child:CircularProgressIndicator());
            final links=linkSnap.data!;
            final ids=entries.map((e)=>e['id'] as int).toSet();
            final visibleLinks=links.where((l)=>ids.contains(l['source_id'])&&ids.contains(l['target_id'])).toList();
            final positions=<int,Offset>{};
            for(var i=0;i<entries.length;i++){
              final angle=(2*math.pi*i/math.max(1,entries.length))-math.pi/2;
              final radius=entries.length<=1?0.0:math.min(132.0,45.0+entries.length*5.0).toDouble();
              positions[entries[i]['id'] as int]=Offset(math.cos(angle)*radius,math.sin(angle)*radius);
            }
            return Column(children:[
              const IllustratedPageHeader(asset:'assets/illustrations/categories/collection.png',title:'Wissenslandkarte',subtitle:'Verbindungen zwischen Einträgen · Materialien · Ritualen und Quellen'),
              Padding(padding:const EdgeInsets.fromLTRB(13,2,13,7),child:TextField(
                controller:search,onChanged:(_)=>setState((){}),
                decoration:InputDecoration(prefixIcon:Icon(Icons.search),hintText:tr('search_knowledge')))),
              SizedBox(height:42,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12),
                children:['Alle',...kinds.where((k)=>k!='Import'&&k!='Journal')].map((k)=>Padding(
                  padding:const EdgeInsets.only(right:6),
                  child:ChoiceChip(label:Text(k),selected:selectedKind==k,onSelected:(_)=>setState(()=>selectedKind=k)))).toList())),
              Expanded(child:LayoutBuilder(builder:(context,constraints){
                final size=Size(constraints.maxWidth,constraints.maxHeight);
                final c=Offset(size.width/2,size.height/2);
                if(entries.isEmpty)return Center(child:Text(tr('no_knowledge'),style:TextStyle(color:C.blue)));
                return InteractiveViewer(minScale:.65,maxScale:2.8,boundaryMargin:const EdgeInsets.all(180),
                  child:SizedBox(width:size.width,height:size.height,child:Stack(children:[
                    Positioned.fill(child:CustomPaint(painter:KnowledgeLinksPainter(
                      positions:positions,links:visibleLinks,center:c,color:C.gold))),
                    for(final entry in entries)
                      Builder(builder:(context){
                        final id=entry['id'] as int;
                        final pos=positions[id]!;
                        final connected=visibleLinks.where((l)=>l['source_id']==id||l['target_id']==id).length;
                        final x=(c.dx+pos.dx-57).clamp(0.0,math.max(0.0,size.width-114)).toDouble();
                        final y=(c.dy+pos.dy-35).clamp(0.0,math.max(0.0,size.height-70)).toDouble();
                        return Positioned(left:x,top:y,width:114,height:70,child:GestureDetector(
                          onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:entry))).then((_)=>_reload()),
                          child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:5),
                            decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(13),
                              border:Border.all(color:C.gold.withValues(alpha:.75)),
                              boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.35),blurRadius:8)]),
                            child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                              Icon(entry['kind']=='Material'?Icons.eco_outlined:Icons.auto_awesome,color:C.paleGold,size:16),
                              Text(entry['title'] as String,maxLines:2,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,
                                style:TextStyle(color:C.cream,fontSize:10,fontWeight:FontWeight.w600)),
                              Text('$connected Verknüpfungen',style:TextStyle(color:C.blue,fontSize:8))
                            ]))));
                      }),
                    if(visibleLinks.isEmpty)Positioned(left:12,right:12,bottom:15,child:Container(padding:const EdgeInsets.all(12),
                      decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(12),border:Border.all(color:C.gold.withValues(alpha:.4))),
                      child:Text(tr('knowledge_tip'),
                        textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12))))
                  ])));
              })),
              Container(width:double.infinity,padding:const EdgeInsets.fromLTRB(14,9,14,12),decoration:BoxDecoration(
                color:C.panel,border:Border(top:BorderSide(color:C.gold.withValues(alpha:.35)))),
                child:Text('${entries.length} Einträge · ${visibleLinks.length} Verbindungen sichtbar · Zum Zoomen auseinanderziehen',
                  style:TextStyle(color:C.blue,fontSize:11),textAlign:TextAlign.center)),
            ]);
          });
      }),
  );
}

class KnowledgeLinksPainter extends CustomPainter {
  final Map<int,Offset> positions;
  final List<Map<String,Object?>> links;
  final Offset center;
  final Color color;
  KnowledgeLinksPainter({required this.positions,required this.links,required this.center,required this.color});
  @override void paint(Canvas canvas,Size size){
    final paint=Paint()..color=color.withValues(alpha:.7)..strokeWidth=1.5..style=PaintingStyle.stroke;
    for(final link in links){
      final a=positions[link['source_id'] as int],b=positions[link['target_id'] as int];
      if(a==null||b==null)continue;
      canvas.drawLine(center+a,center+b,paint);
      final mid=center+(a+b)/2;
      canvas.drawCircle(mid,2.4,Paint()..color=color);
    }
  }
  @override bool shouldRepaint(covariant KnowledgeLinksPainter old)=>old.positions!=positions||old.links!=links||old.center!=center||old.color!=color;
}
