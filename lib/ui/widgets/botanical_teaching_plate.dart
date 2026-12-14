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
        _realPhotoGallery(context),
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
        Text('Die Grafik ist eine schematische Lernillustration, keine maßstabsgetreue Bestimmungstafel. Artbestimmung immer anhand mehrerer Merkmale und geeigneter Fachliteratur prüfen.',
          style:TextStyle(color:C.blue,fontSize:10,height:1.3)),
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

class _PhotoFrameOrnamentPainter extends CustomPainter {\n  @override void paint(Canvas canvas,Size size){\n    final p=Paint()..color=C.gold.withValues(alpha:.30)..style=PaintingStyle.stroke..strokeWidth:1;\n    final inset=12.0;\n    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(inset,inset,size.width-inset*2,size.height-inset*2),const Radius.circular(9)),p);\n    final text=TextPainter(text:TextSpan(text:'✦     ❧     ✦',style:TextStyle(color:C.gold.withValues(alpha:.55),fontSize:18)),textDirection:TextDirection.ltr)..layout();\n    text.paint(canvas,Offset((size.width-text.width)/2,24));\n  }\n  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;\n}\n\n
