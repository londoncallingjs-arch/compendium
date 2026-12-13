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
            final ids=visibleEntries.map((e)=>e['id'] as int).toSet();
            final visibleLinks=links.where((l)=>ids.contains(l['source_id'])&&ids.contains(l['target_id'])).toList();
            // Keep the map readable on phones: show a compact, scrollable
            // grid instead of forcing hundreds of labels onto one circular orbit.
            final visibleEntries=entries.take(16).toList();
            const nodeWidth=150.0,nodeHeight=78.0,hGap=12.0,vGap=14.0;
            final columns=constraints.maxWidth>=620?3:2;
            final rows=(visibleEntries.length/columns).ceil();
            final graphHeight=math.max(size.height,rows*(nodeHeight+vGap)+28.0);
            final graphSize=Size(size.width,graphHeight);
            final c=Offset(graphSize.width/2,graphSize.height/2);
            final positions=<int,Offset>{};
            for(var i=0;i<visibleEntries.length;i++){
              final col=i%columns,row=i~/columns;
              final totalWidth=columns*nodeWidth+(columns-1)*hGap;
              final left=(graphSize.width-totalWidth)/2+col*(nodeWidth+hGap);
              final top=14.0+row*(nodeHeight+vGap);
              positions[visibleEntries[i]['id'] as int]=Offset(left+nodeWidth/2-c.dx,top+nodeHeight/2-c.dy);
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
                if(visibleEntries.isEmpty)return Center(child:Text(tr('no_knowledge'),style:TextStyle(color:C.blue)));
                return InteractiveViewer(minScale:.65,maxScale:2.8,boundaryMargin:const EdgeInsets.all(180),
                  child:SizedBox(width:graphSize.width,height:graphSize.height,child:Stack(children:[
                    Positioned.fill(child:CustomPaint(painter:KnowledgeLinksPainter(
                      positions:positions,links:visibleLinks,center:c,color:C.gold))),
                    for(final entry in visibleEntries)
                      Builder(builder:(context){
                        final id=entry['id'] as int;
                        final pos=positions[id]!;
                        final connected=visibleLinks.where((l)=>l['source_id']==id||l['target_id']==id).length;
                        final x=(c.dx+pos.dx-nodeWidth/2).clamp(0.0,math.max(0.0,graphSize.width-nodeWidth)).toDouble();
                        final y=(c.dy+pos.dy-nodeHeight/2).clamp(0.0,math.max(0.0,graphSize.height-nodeHeight)).toDouble();
                        return Positioned(left:x,top:y,width:nodeWidth,height:nodeHeight,child:GestureDetector(
                          onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:entry))).then((_)=>_reload()),
                          child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:5),
                            decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(13),
                              border:Border.all(color:C.gold.withValues(alpha:.75)),
                              boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.35),blurRadius:8)]),
                            child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                              Icon(entry['kind']=='Material'?Icons.eco_outlined:Icons.auto_awesome,color:C.paleGold,size:16),
                              Text(entry['title'] as String,maxLines:2,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,
                                style:TextStyle(color:C.cream,fontSize:12,fontWeight:FontWeight.w600)),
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
                child:Text('${entries.length} Einträge · ${visibleEntries.length} Knoten angezeigt · ${visibleLinks.length} Verbindungen · Suche zum Eingrenzen',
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
