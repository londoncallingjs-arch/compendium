part of '../../main.dart';

class BotanicalTeachingPlate extends StatelessWidget {
  final String title;
  final Map<String,String> profile;
  final List<String> imagePaths;
  const BotanicalTeachingPlate({super.key,required this.title,required this.profile,this.imagePaths=const []});

  String get _plateHeading {
    final type=(profile['botanical_name']??'').toLowerCase();
    final name=title.toLowerCase();
    if(type.contains('quarz')||type.contains('mineral')||type.contains('sio2')||
      ['amethyst','bergkristall','rosenquarz','citrin','fluorit','selenit','obsidian','labradorit','tigerauge','aventurin','achat','jaspis','karneol','mondstein','lapislazuli','sodalith','hämatit','pyrit','calcit','howlith','malachit','amazonit','granat','jade','türkis','unakit','rhodonit','schungit','turmalin'].any((item)=>name.contains(item)))return 'MINERALOGISCHE LEHRTAFEL';
    if(type.contains('mollusca')||type.contains('schalenmaterial')||type.contains('calciumcarbonat')||name.contains('muschel')||name.contains('schnecke'))return 'NATURFUND-LEHRTAFEL';
    if(type.contains('aves')||name.contains('feder'))return 'FEDER-LEHRTAFEL';
    if(type.contains('insecta')||type.contains('apis')||name.contains('biene')||name.contains('hummel'))return 'INSEKTEN-LEHRTAFEL';
    if(type.contains('lichen')||name.contains('moos'))return 'FLECHTEN- & MOOS-LEHRTAFEL';
    if(type.contains('harz')||type.contains('boswellia')||type.contains('commiphora')||
      ['weihrauch','myrrhe','bienenwachs','sojawachs','harz','meersalz','steinsalz','tonerde','kaolin','lehm'].any(name.contains))return 'MATERIAL-LEHRTAFEL';
    return 'BOTANISCHE LEHRTAFEL';
  }

  @override
  Widget build(BuildContext context) {
    final botanicalName=(profile['botanical_name']??'').trim();
    final displayTitle=_plateHeading=='BOTANISCHE LEHRTAFEL'&&botanicalName.isNotEmpty
      ? '$title ($botanicalName)' : title;
    final parts=(profile['parts_used']??'').trim();
    final safety=(profile['safety']??'Keine spezifischen Hinweise hinterlegt.').trim();
    final body=(profile['body']??profile['properties']??'').trim();
    final botanical=_plateHeading=='BOTANISCHE LEHRTAFEL';
    final mineral=_plateHeading=='MINERALOGISCHE LEHRTAFEL';
    final referenceQuery=Uri.encodeQueryComponent(profile['botanical_name']??title);
    return Container(
      margin:const EdgeInsets.only(bottom:14),
      padding:const EdgeInsets.all(14),
      decoration:BoxDecoration(
        color:const Color(0xFF17191D),
        borderRadius:BorderRadius.circular(17),
        border:Border.all(color:C.gold.withValues(alpha:.72)),
        boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.08),blurRadius:16)],
      ),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Icon(_plateHeading.contains('BOTANISCHE')?Icons.local_florist_outlined:_plateHeading.contains('MINERAL')?Icons.diamond:Icons.nature_outlined,color:C.paleGold,size:25),
          const SizedBox(width:9),
          Expanded(child:Text(_plateHeading,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18))),
          Text('✧  ✧',style:TextStyle(color:C.gold)),
        ]),
        const SizedBox(height:10),
        Container(
          width:double.infinity,
          padding:const EdgeInsets.fromLTRB(14,12,14,13),
          decoration:BoxDecoration(
            color:const Color(0xFF29221D),
            borderRadius:BorderRadius.circular(12),
            border:Border.all(color:C.gold,width:1.3),
            boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.13),blurRadius:10)],
          ),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('DAS IST DAS MATERIAL',style:TextStyle(
              color:C.gold,fontSize:11,fontWeight:FontWeight.w800,letterSpacing:1.6)),
            const SizedBox(height:5),
            Text(displayTitle,softWrap:true,
              style:TextStyle(color:Colors.white,fontFamily:C.headingFont,
                fontStyle:FontStyle.italic,fontWeight:FontWeight.w700,
                fontSize:32,height:1.08,shadows:C.headingGlow)),
            const SizedBox(height:5),

          ]),
        ),
        const SizedBox(height:13),
        CategoryTeachingPlateArtwork(title:title,scientificName:profile['botanical_name']??'',kind:_plateHeading),
        const SizedBox(height:10),
        _plateRow(botanical?'BOTANISCHER NAME':'FACHBEZEICHNUNG',profile['botanical_name']??'Noch nicht bestimmt'),
        _plateRow('STANDORT',profile['habitat']??'Keine Angabe'),
        _plateRow('ERKENNUNG',profile['properties']??'Keine Beschreibung hinterlegt'),
        _plateRow(botanical?'BETRACHTETE PFLANZENTEILE':'DOKUMENTIERTES MATERIAL',parts.isEmpty?'Keine Angabe':parts),
        _plateRow('SAISON',profile['season']??'Keine Angabe'),
        if(body.isNotEmpty)_plateRow('TAFELNOTIZ',body),
        if((profile['traditional_uses']??'').isNotEmpty)_plateRow('TRADITIONELLE ZUORDNUNGEN',profile['traditional_uses']!),
        if((profile['pairings']??'').isNotEmpty)_plateRow('KOMBINATIONEN & VERTRÄGLICHKEIT',profile['pairings']!),
        if((profile['care']??'').isNotEmpty)_plateRow('REINIGUNG & PFLEGE',profile['care']!),
        if((profile['charging']??'').isNotEmpty)_plateRow('SYMBOLISCHES ENTLADEN & AUFLADEN',profile['charging']!),
        if((profile['wearing']??'').isNotEmpty)_plateRow('TRAGEN & VERWENDEN',profile['wearing']!),
        Container(
          margin:const EdgeInsets.only(top:10),
          padding:const EdgeInsets.all(11),
          decoration:BoxDecoration(color:const Color(0xFF29221D),borderRadius:BorderRadius.circular(10),border:Border.all(color:C.gold.withValues(alpha:.45))),
          child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Icon(Icons.warning_amber_rounded,color:Color(0xFFE5B86B),size:19),
            const SizedBox(width:8),
            Expanded(child:Text(safety,style:TextStyle(color:C.cream,fontSize:12,height:1.35))),
          ]),
        ),
        const SizedBox(height:10),
        Text('QUELLEN ZUR PRÜFUNG',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:15)),
        const SizedBox(height:4),
        if(botanical)...[
          _sourceLink(context,'Kew POWO · botanische Taxonomie','https://powo.science.kew.org/results?q=$referenceQuery'),
          _sourceLink(context,'FloraWeb · Bundesamt für Naturschutz','https://www.floraweb.de/'),
          _sourceLink(context,'BfR · Pflanzen und gesundheitliche Risiken','https://www.bfr.bund.de/'),
        ] else if(mineral)...[
          _sourceLink(context,'Mindat · Mineral- und Fundortdatenbank','https://www.mindat.org/search.php?search=$referenceQuery'),
          _sourceLink(context,'BGR · Bundesanstalt für Geowissenschaften und Rohstoffe','https://www.bgr.bund.de/'),
        ] else ...[
          _sourceLink(context,'GBIF · globale Arten- und Funddaten','https://www.gbif.org/occurrence/search?scientific_name=$referenceQuery'),
          _sourceLink(context,'BfN · Bundesamt für Naturschutz','https://www.bfn.de/'),
        ],
        const SizedBox(height:4),
        Text('Historische bzw. wissenschaftliche Lehrtafel aus Wikimedia Commons. Bildnachweis und Lizenz werden direkt an der Abbildung angezeigt. Fachangaben und Artbestimmung bitte anhand der angegebenen Fachquellen prüfen.',style:TextStyle(color:C.blue,fontSize:10,height:1.3)),
      ]),
    );
  }

  Widget _realPhotoGallery(BuildContext context) {
    final photos=imagePaths.where((path)=>path.trim().isNotEmpty).toList();
    return Container(
      height:320,width:double.infinity,
      decoration:BoxDecoration(
        color:const Color(0xFF101722),
        borderRadius:BorderRadius.circular(13),
        border:Border.all(color:C.gold.withValues(alpha:.72),width:1.2),
      ),
      clipBehavior:Clip.antiAlias,
      child:photos.isEmpty
        ? Stack(children:[
            Positioned.fill(child:CustomPaint(painter:_PhotoFrameOrnamentPainter())),
            Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(
              mainAxisSize:MainAxisSize.min,children:[
                Icon(Icons.add_photo_alternate_outlined,color:C.paleGold,size:48),
                const SizedBox(height:12),
                Text('ECHTES MATERIALFOTO',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:19,fontStyle:FontStyle.italic)),
                const SizedBox(height:6),
                Text('Hier erscheint ein echtes Foto dieses Materials. Noch wurde keines hinzugefügt.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12,height:1.4)),
                const SizedBox(height:8),
                Text('Keine schematische Ersatzzeichnung.',style:TextStyle(color:C.gold,fontSize:10,letterSpacing:.5)),
              ],
            ))),
          ])
        : Stack(children:[
            PageView.builder(itemCount:photos.length,itemBuilder:(context,index)=>GestureDetector(
              onTap:()=>showDialog<void>(context:context,barrierColor:Colors.black.withValues(alpha:.96),
                builder:(dialogContext)=>Dialog(backgroundColor:const Color(0xFF101722),insetPadding:const EdgeInsets.all(10),
                  child:SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
                    Padding(padding:const EdgeInsets.fromLTRB(14,8,4,8),child:Row(children:[
                      Expanded(child:Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:20,fontStyle:FontStyle.italic))),
                      IconButton(onPressed:()=>Navigator.pop(dialogContext),icon:Icon(Icons.close,color:C.paleGold)),
                    ])),
                    Flexible(child:InteractiveViewer(minScale:1,maxScale:5,child:Image.file(File(photos[index]),fit:BoxFit.contain))),
                    Padding(padding:const EdgeInsets.all(10),child:Text('Foto ${index+1} von ${photos.length}',style:TextStyle(color:C.blue,fontSize:11))),
                  ])))),
              child:Image.file(File(photos[index]),fit:BoxFit.contain,width:double.infinity,
                errorBuilder:(_,__,___)=>Center(child:Text('Foto konnte nicht geladen werden.',style:TextStyle(color:C.cream)))),
            )),
            Positioned(right:9,bottom:9,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),
              decoration:BoxDecoration(color:Colors.black.withValues(alpha:.78),borderRadius:BorderRadius.circular(18),border:Border.all(color:C.gold.withValues(alpha:.65))),
              child:Text('${photos.length} echte Fotos · antippen zum Vergrößern',style:TextStyle(color:C.paleGold,fontSize:10)))),
          ]),
    );
  }

  Widget _plateRow(String label,String value)=>Padding(
    padding:const EdgeInsets.only(bottom:6),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:TextStyle(color:C.gold,fontSize:9,letterSpacing:1.1,fontWeight:FontWeight.w700)),
      const SizedBox(height:1),
      Text(value,style:TextStyle(color:C.cream,fontSize:12,height:1.3)),
    ]),
  );

  Widget _sourceLink(BuildContext context,String label,String url)=>InkWell(
    onTap:()async{
      final uri=Uri.parse(url);
      if(await canLaunchUrl(uri))await launchUrl(uri,mode:LaunchMode.externalApplication);
    },
    child:Padding(padding:const EdgeInsets.symmetric(vertical:3),child:Row(children:[
      Icon(Icons.open_in_new,color:C.blue,size:13),
      const SizedBox(width:6),
      Expanded(child:Text(label,style:TextStyle(color:C.blue,fontSize:11,decoration:TextDecoration.underline))),
    ])),
  );
}

class _PhotoFrameOrnamentPainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size){
    final p=Paint()..color=C.gold.withValues(alpha:.30)..style=PaintingStyle.stroke..strokeWidth=1;
    final inset=12.0;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(inset,inset,size.width-inset*2,size.height-inset*2),const Radius.circular(9)),p);
    final text=TextPainter(text:TextSpan(text:'✦     ❧     ✦',style:TextStyle(color:C.gold.withValues(alpha:.55),fontSize:18)),textDirection:TextDirection.ltr)..layout();
    text.paint(canvas,Offset((size.width-text.width)/2,24));
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}




class CategoryTeachingPlateArtwork extends StatefulWidget {
  final String title;
  final String scientificName;
  final String kind;
  const CategoryTeachingPlateArtwork({super.key,required this.title,required this.scientificName,required this.kind});
  @override State<CategoryTeachingPlateArtwork> createState()=>_CategoryTeachingPlateArtworkState();
}

class _CategoryTeachingPlateArtworkState extends State<CategoryTeachingPlateArtwork> {
  Future<Map<String,String>?>? _future;
  @override void initState(){super.initState();_future=_findPlate();}
  @override void didUpdateWidget(covariant CategoryTeachingPlateArtwork oldWidget){
    super.didUpdateWidget(oldWidget);
    if(oldWidget.title!=widget.title||oldWidget.scientificName!=widget.scientificName||oldWidget.kind!=widget.kind)_future=_findPlate();
  }
  String get _group {
    final k=widget.kind.toLowerCase();
    if(k.contains('botan'))return 'botanical illustration';
    if(k.contains('mineral'))return 'mineralogical plate';
    if(k.contains('insekten'))return 'entomological plate';
    if(k.contains('feder'))return 'ornithological feather plate';
    if(k.contains('naturfund'))return 'conchology shell plate';
    if(k.contains('flechten'))return 'lichen botanical plate';
    final n=widget.title.toLowerCase();
    if(n.contains('weihrauch')||n.contains('myrrhe')||n.contains('harz'))return 'resin botanical identification plate';
    if(n.contains('salz'))return 'salt mineralogical scientific plate';
    if(n.contains('ton')||n.contains('lehm')||n.contains('kaolin')||n.contains('erde'))return 'soil mineralogical profile plate';
    if(n.contains('wachs')||n.contains('kerze'))return 'wax material scientific plate';
    if(n.contains('räucher')||n.contains('rauch'))return 'incense plant identification plate';
    if(n.contains('spelljar')||n.contains('zauberglas')||n.contains('hexenglas'))return 'historical ethnology illustration';
    return 'natural history scientific plate';
  }
  Future<Map<String,String>?> _findPlate() async {
    final subject=widget.scientificName.trim().isNotEmpty?widget.scientificName.trim():widget.title.trim();
    final query='$subject $_group';
    final uri=Uri.https('commons.wikimedia.org','/w/api.php',{
      'action':'query','format':'json','generator':'search','gsrsearch':query,
      'gsrnamespace':'6','gsrlimit':'12','prop':'imageinfo',
      'iiprop':'url|extmetadata','iiurlwidth':'1600','origin':'*'
    });
    try {
      final response=await http.get(uri,headers:{'User-Agent':'CompendiumArchive/1.0 (educational reference app)'});
      if(response.statusCode!=200)return null;
      final decoded=jsonDecode(response.body) as Map<String,dynamic>;
      final pages=(decoded['query']?['pages'] as Map<String,dynamic>?)?.values.toList()??[];
      for(final raw in pages){
        final page=raw as Map<String,dynamic>;
        final infos=page['imageinfo'] as List?;
        if(infos==null||infos.isEmpty)continue;
        final info=infos.first as Map<String,dynamic>;
        final imageUrl=(info['thumburl']??info['url'])?.toString()??'';
        final pageUrl=(info['descriptionurl'])?.toString()??'';
        if(imageUrl.isEmpty||pageUrl.isEmpty)continue;
        final meta=info['extmetadata'] as Map<String,dynamic>? ?? {};
        String metaValue(String key)=>((meta[key] as Map<String,dynamic>?)?['value']??'').toString().replaceAll(RegExp(r'<[^>]*>'),' ').replaceAll('&nbsp;',' ').trim();
        final license=metaValue('LicenseShortName');
        final artist=metaValue('Artist');
        return {'image':imageUrl,'page':pageUrl,'license':license.isEmpty?'Lizenzangabe auf der Quelldatei':license,'artist':artist.isEmpty?'Urheberangabe siehe Quelldatei':artist,'name':(page['title']??subject).toString()};
      }
    } catch (_) {}
    return null;
  }
  @override Widget build(BuildContext context)=>FutureBuilder<Map<String,String>?>(
    future:_future,
    builder:(context,snapshot){
      final data=snapshot.data;
      return Container(
        width:double.infinity,
        decoration:BoxDecoration(color:const Color(0xFF101722),borderRadius:BorderRadius.circular(13),border:Border.all(color:C.gold.withValues(alpha:.72),width:1.2)),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          SizedBox(height:320,child:data==null
            ? Center(child:Padding(padding:const EdgeInsets.all(22),child:Column(mainAxisSize:MainAxisSize.min,children:[
                if(snapshot.connectionState==ConnectionState.waiting)const CircularProgressIndicator()
                else Icon(Icons.menu_book_outlined,color:C.paleGold,size:42),
                const SizedBox(height:12),
                Text(snapshot.connectionState==ConnectionState.waiting?'Passende wissenschaftliche Lehrtafel wird gesucht …':'Keine passende Lehrtafel gefunden',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18,fontStyle:FontStyle.italic),textAlign:TextAlign.center),
                const SizedBox(height:6),
                Text('Es wird keine Ersatzzeichnung eingesetzt. Die Suche nutzt den konkreten Materialnamen und die passende Fachkategorie.',style:TextStyle(color:C.blue,fontSize:12,height:1.4),textAlign:TextAlign.center),
              ])))
            :GestureDetector(
              onTap:()=>showDialog<void>(context:context,barrierColor:Colors.black.withValues(alpha:.96),builder:(ctx)=>Dialog(backgroundColor:const Color(0xFF101722),insetPadding:const EdgeInsets.all(8),child:SafeArea(child:InteractiveViewer(minScale:1,maxScale:5,child:Image.network(data['image']!,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox.shrink()))))),
              child:Image.network(data['image']!,fit:BoxFit.contain,errorBuilder:(_,__,___)=>Center(child:Text('Lehrtafel konnte nicht geladen werden.',style:TextStyle(color:C.cream)))),
            )),
          if(data!=null)Padding(padding:const EdgeInsets.fromLTRB(10,8,10,10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(data['name']!,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.paleGold,fontSize:11,fontWeight:FontWeight.w600)),
            Text('Urheber: ${data['artist']} · Lizenz: ${data['license']}',maxLines:3,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:10)),
            Align(alignment:Alignment.centerRight,child:TextButton.icon(onPressed:()=>launchUrl(Uri.parse(data['page']!),mode:LaunchMode.externalApplication),icon:const Icon(Icons.open_in_new,size:14),label:const Text('Originalquelle & Lizenz'))),
          ])),
        ]),
      );
    },
  );
}
