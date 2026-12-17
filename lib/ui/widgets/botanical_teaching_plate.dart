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
        border:Border.all(color:C.gold.withValues(alpha:0.72)),
        boxShadow:[BoxShadow(color:C.gold.withValues(alpha:0.08),blurRadius:16)],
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
            boxShadow:[BoxShadow(color:C.gold.withValues(alpha:0.13),blurRadius:10)],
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
        CategoryTeachingPlateArtwork(title:title,scientificName:profile['botanical_name']??'',kind:_plateHeading,imagePaths:imagePaths),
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
          decoration:BoxDecoration(color:const Color(0xFF29221D),borderRadius:BorderRadius.circular(10),border:Border.all(color:C.gold.withValues(alpha:0.45))),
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
          if(title=='Lavendel')_sourceLink(context,'EMA/HMPC · Lavendelblüten und traditionelle Anwendung','https://www.ema.europa.eu/en/medicines/herbal/lavandulae-flos'),
          if(title=='Rosmarin')_sourceLink(context,'EMA/HMPC · Rosmarinblätter und traditionelle Anwendung','https://www.ema.europa.eu/en/documents/herbal-summary/rosemary-leaf-assessment-report-summary-public-arsp_en.pdf'),
          if(title=='Echte Kamille')_sourceLink(context,'EMA/HMPC · Kamillenblüten und traditionelle Anwendung','https://www.ema.europa.eu/de/documents/herbal-summary/matricaria-flower-summary-public_de.pdf'),
          if(title=='Ringelblume')_sourceLink(context,'EMA/HMPC · Ringelblumenblüten und traditionelle Anwendung','https://www.ema.europa.eu/en/medicines/herbal/calendulae-flos'),
        ] else if(mineral)...[
          _sourceLink(context,'Mindat · Mineral- und Fundortdatenbank','https://www.mindat.org/search.php?search=$referenceQuery'),
          _sourceLink(context,'BGR · Bundesanstalt für Geowissenschaften und Rohstoffe','https://www.bgr.bund.de/'),
        ] else ...[
          _sourceLink(context,'GBIF · globale Arten- und Funddaten','https://www.gbif.org/occurrence/search?scientific_name=$referenceQuery'),
          _sourceLink(context,'BfN · Bundesamt für Naturschutz','https://www.bfn.de/'),
        ],
        const SizedBox(height:4),
        Text('Materialspezifische Abbildung aus Wikimedia Commons. Urheber, Lizenz und Originaldatei werden direkt an der Abbildung angezeigt. Fachangaben und Artbestimmung bitte anhand der angegebenen Fachquellen prüfen.',style:TextStyle(color:C.blue,fontSize:10,height:1.3)),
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
    final p=Paint()..color=C.gold.withValues(alpha:0.30)..style=PaintingStyle.stroke..strokeWidth=1;
    final inset=12.0;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(inset,inset,size.width-inset*2,size.height-inset*2),const Radius.circular(9)),p);
    final text=TextPainter(text:TextSpan(text:'✦     ❧     ✦',style:TextStyle(color:C.gold.withValues(alpha:0.55),fontSize:18)),textDirection:TextDirection.ltr)..layout();
    text.paint(canvas,Offset((size.width-text.width)/2,24));
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}




class CategoryTeachingPlateArtwork extends StatelessWidget {
  final String title;
  final String scientificName;
  final String kind;
  final List<String> imagePaths;
  const CategoryTeachingPlateArtwork({super.key,required this.title,required this.scientificName,required this.kind,this.imagePaths=const []});

  @override
  Widget build(BuildContext context) => Container(
    width:double.infinity,
    padding:const EdgeInsets.all(10),
    decoration:BoxDecoration(
      color:const Color(0xFF17191D),
      border:Border.all(color:C.gold.withValues(alpha:0.62),width:0.8),
      borderRadius:BorderRadius.circular(10),
    ),
    child:Column(children:[
      CustomPaint(
        size:const Size(double.infinity,286),
        painter:_CompendiumEtchingPainter(title:title,kind:kind),
      ),
      const SizedBox(height:6),
      Text('OFFLINE-KUPFERSTICH · SCHEMATISCHE SCHAUTAFEL',
        textAlign:TextAlign.center,
        style:TextStyle(color:C.paleGold,fontSize:9,letterSpacing:1.15)),
      if(imagePaths.isNotEmpty)...[
        const SizedBox(height:8),
        SizedBox(height:150,child:PageView(
          children:imagePaths.map((path)=>Image.file(File(path),fit:BoxFit.contain,
            errorBuilder:(_,__,___)=>Center(child:Text('Foto nicht verfügbar',style:TextStyle(color:C.cream))))).toList(),
        )),
      ],
    ]),
  );
}

class _CompendiumEtchingPainter extends CustomPainter {
  final String title;
  final String kind;
  _CompendiumEtchingPainter({required this.title,required this.kind});

  @override
  void paint(Canvas canvas,Size size) {
    final ink=Paint()..color=const Color(0xFFD8C39A)..style=PaintingStyle.stroke..strokeWidth=0.72..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
    final faint=Paint()..color=const Color(0xFFB99B69).withValues(alpha:0.52)..style=PaintingStyle.stroke..strokeWidth=0.42;
    final gold=Paint()..color=const Color(0xFFC5A46B)..style=PaintingStyle.stroke..strokeWidth=0.9;
    final frame=Rect.fromLTWH(5,5,size.width-10,size.height-10);
    canvas.drawRect(frame,gold);
    canvas.drawRect(frame.deflate(5),faint);
    for(final corner in [
      Offset(12,12),Offset(size.width-12,12),
      Offset(12,size.height-12),Offset(size.width-12,size.height-12),
    ]) {
      canvas.drawCircle(corner,3.2,ink);
      canvas.drawCircle(corner,1.1,gold);
    }
    final center=Offset(size.width*0.5,size.height*0.47);
    final kindLower=kind.toLowerCase();
    final name=title.toLowerCase();
    if(kindLower.contains('mineral')||kindLower.contains('material')&&
      ['quarz','pyrit','calcit','fluorit','obsidian','stein','kristall','achat','granat'].any(name.contains)) {
      _crystal(canvas,center,size,ink,faint);
    } else if(name.contains('öl')||name.contains('mazerat')||name.contains('jojoba')||name.contains('mandel')) {
      _bottle(canvas,center,size,ink,faint);
    } else if(name.contains('weihrauch')||name.contains('myrrhe')||name.contains('harz')||name.contains('benzoe')||name.contains('copal')) {
      _resin(canvas,center,size,ink,faint);
    } else if(kindLower.contains('insekten')||name.contains('biene')||name.contains('käfer')||name.contains('spinne')||name.contains('schmetterling')) {
      _insect(canvas,center,size,ink,faint);
    } else if(name.contains('zimt')||name.contains('pfeffer')||name.contains('kardamom')||name.contains('anis')||name.contains('nelke')||name.contains('gewürz')) {
      _spice(canvas,center,size,ink,faint);
    } else {
      _botanical(canvas,center,size,ink,faint);
    }
    final baseline=size.height-31;
    canvas.drawLine(Offset(23,baseline),Offset(size.width-23,baseline),faint);
    canvas.drawLine(Offset(23,baseline+4),Offset(size.width-23,baseline+4),faint);
    for(var x=26.0;x<size.width-24;x+=12) {
      canvas.drawLine(Offset(x,baseline-2),Offset(x,baseline+2),faint);
    }
    _label(canvas,title,Offset(size.width/2,size.height-20),size.width-36);
    // Fine engraved hatching gives the plate a printed, not icon-like finish.
    for(var j=0;j<7;j++) {
      final x=15.0+j*4;
      canvas.drawLine(Offset(x,size.height*0.22),Offset(x+12,size.height*0.22-12),faint);
      canvas.drawLine(Offset(size.width-x,size.height*0.68),Offset(size.width-x-10,size.height*0.68+10),faint);
    }
  }

  void _label(Canvas c,String text,Offset at,double maxWidth) {
    final tp=TextPainter(text:TextSpan(text:text.toUpperCase(),style:const TextStyle(color:Color(0xFFD8C39A),fontSize:8,letterSpacing:1.0)),textDirection:TextDirection.ltr,maxLines:1,ellipsis:'…')..layout(maxWidth:maxWidth);
    tp.paint(c,Offset(at.dx-tp.width/2,at.dy-tp.height/2));
  }

  void _crystal(Canvas c,Offset o,Size s,Paint p,Paint h) {
    final path=Path()..moveTo(o.dx-68,o.dy+72)..lineTo(o.dx-58,o.dy-25)..lineTo(o.dx-32,o.dy-91)..lineTo(o.dx-8,o.dy-27)..lineTo(o.dx+1,o.dy+72)..close();
    path.moveTo(o.dx-8,o.dy+72);
    path.lineTo(o.dx+9,o.dy-53);
    path.lineTo(o.dx+31,o.dy-111);
    path.lineTo(o.dx+53,o.dy-46);
    path.lineTo(o.dx+59,o.dy+72);
    path.moveTo(o.dx+34,o.dy+72);
    path.lineTo(o.dx+63,o.dy-7);
    path.lineTo(o.dx+79,o.dy+72);
    c.drawPath(path,p);
    c.drawLine(Offset(o.dx-32,o.dy-91),Offset(o.dx-29,o.dy+45),h);
    c.drawLine(Offset(o.dx+31,o.dy-111),Offset(o.dx+19,o.dy+48),h);
    c.drawLine(Offset(o.dx+31,o.dy-111),Offset(o.dx+53,o.dy-46),h);
    for(var i=0;i<8;i++) c.drawLine(Offset(o.dx-55+i*5,o.dy+53),Offset(o.dx-35+i*5,o.dy+33),h);
    c.drawOval(Rect.fromCenter(center:Offset(o.dx,o.dy+76),width:150,height:15),h);
  }

  void _bottle(Canvas c,Offset o,Size s,Paint p,Paint h) {
    final body=RRect.fromRectAndRadius(Rect.fromCenter(center:Offset(o.dx,o.dy+18),width:78,height:130),const Radius.circular(9));
    c.drawRRect(body,p);
    c.drawRect(Rect.fromLTWH(o.dx-17,o.dy-67,34,18),p);
    c.drawRect(Rect.fromLTWH(o.dx-12,o.dy-83,24,16),p);
    c.drawLine(Offset(o.dx-28,o.dy+30),Offset(o.dx+28,o.dy+30),h);
    c.drawOval(Rect.fromCenter(center:Offset(o.dx,o.dy+54),width:48,height:23),h);
    c.drawLine(Offset(o.dx-22,o.dy-28),Offset(o.dx-22,o.dy+57),h);
    for(var i=0;i<5;i++) c.drawLine(Offset(o.dx+43+i*3,o.dy-15+i*9),Offset(o.dx+52+i*3,o.dy-19+i*9),h);
  }

  void _resin(Canvas c,Offset o,Size s,Paint p,Paint h) {
    final shapes=[
      Rect.fromCenter(center:Offset(o.dx-42,o.dy+15),width:54,height:72),
      Rect.fromCenter(center:Offset(o.dx+19,o.dy+34),width:65,height:47),
      Rect.fromCenter(center:Offset(o.dx+44,o.dy-38),width:30,height:48),
    ];
    for(var i=0;i<shapes.length;i++) {
      c.drawOval(shapes[i],p);
      c.drawArc(shapes[i].deflate(5),-2.4,1.3,false,h);
      c.drawLine(Offset(shapes[i].left+9,shapes[i].bottom-8),Offset(shapes[i].right-8,shapes[i].top+9),h);
    }
    final drop=Path()..moveTo(o.dx-5,o.dy-86)..cubicTo(o.dx-34,o.dy-48,o.dx-30,o.dy-27,o.dx-5,o.dy-25)..cubicTo(o.dx+18,o.dy-28,o.dx+20,o.dy-51,o.dx-5,o.dy-86);
    c.drawPath(drop,p);
    for(var i=0;i<9;i++) c.drawLine(Offset(o.dx-62+i*13,o.dy+75),Offset(o.dx-55+i*13,o.dy+66),h);
  }

  void _spice(Canvas c,Offset o,Size s,Paint p,Paint h) {
    c.drawCircle(o,42,p);
    for(var i=0;i<8;i++) {
      final a=i*math.pi/4;
      final end=Offset(o.dx+math.cos(a)*76,o.dy+math.sin(a)*76);
      c.drawLine(o,end,p);
      c.drawOval(Rect.fromCenter(center:end,width:18,height:10),p);
      c.drawLine(Offset(o.dx+math.cos(a)*48,o.dy+math.sin(a)*48),Offset(o.dx+math.cos(a)*68,o.dy+math.sin(a)*68),h);
    }
    c.drawCircle(o,12,h);
    for(var i=0;i<6;i++) c.drawLine(Offset(o.dx-43+i*17,o.dy+88),Offset(o.dx-34+i*17,o.dy+78),h);
  }

  void _insect(Canvas c,Offset o,Size s,Paint p,Paint h) {
    c.drawOval(Rect.fromCenter(center:Offset(o.dx,o.dy+25),width:25,height:93),p);
    c.drawCircle(Offset(o.dx,o.dy-30),15,p);
    c.drawOval(Rect.fromCenter(center:Offset(o.dx-34,o.dy-4),width:49,height:75),p);
    c.drawOval(Rect.fromCenter(center:Offset(o.dx+34,o.dy-4),width:49,height:75),p);
    for(var side in [-1.0,1.0]) {
      for(var i=0;i<3;i++) {
        final y=o.dy+8+i*23;
        final knee=Offset(o.dx+side*(24+i*3),y+9);
        final foot=Offset(o.dx+side*(58+i*4),y+28);
        c.drawLine(Offset(o.dx+side*9,y),knee,p);
        c.drawLine(knee,foot,p);
        c.drawLine(foot,Offset(foot.dx+side*8,foot.dy+3),h);
      }
    }
    c.drawLine(Offset(o.dx-7,o.dy-41),Offset(o.dx-28,o.dy-66),p);
    c.drawLine(Offset(o.dx+7,o.dy-41),Offset(o.dx+28,o.dy-66),p);
    for(var i=0;i<9;i++) c.drawLine(Offset(o.dx-15+i*4,o.dy+14),Offset(o.dx-13+i*4,o.dy+43),h);
  }

  void _botanical(Canvas c,Offset o,Size s,Paint p,Paint h) {
    final stem=Path()..moveTo(o.dx,o.dy+94)..cubicTo(o.dx-9,o.dy+31,o.dx+13,o.dy-29,o.dx+3,o.dy-99);
    c.drawPath(stem,p);
    for(var i=0;i<6;i++) {
      final y=o.dy+55-i*25;
      final side=i.isEven?-1.0:1.0;
      final leaf=Path()..moveTo(o.dx,y)..quadraticBezierTo(o.dx+side*65,y-42,o.dx+side*77,y-5)..quadraticBezierTo(o.dx+side*43,y+23,o.dx,y)..close();
      c.drawPath(leaf,p);
      c.drawLine(Offset(o.dx,y),Offset(o.dx+side*68,y-5),h);
      for(var j=1;j<5;j++) c.drawLine(Offset(o.dx+side*j*13,y-1),Offset(o.dx+side*j*14,y-10),h);
    }
    for(var i=0;i<5;i++) {
      final a=i*math.pi*2/5;
      final end=Offset(o.dx+math.cos(a)*25,o.dy-112+math.sin(a)*22);
      c.drawOval(Rect.fromCenter(center:end,width:18,height:30),p);
    }
    c.drawCircle(Offset(o.dx,o.dy-112),8,p);
    c.drawLine(Offset(o.dx-55,o.dy+102),Offset(o.dx+55,o.dy+102),h);
  }

  @override bool shouldRepaint(covariant _CompendiumEtchingPainter oldDelegate)=>
    oldDelegate.title!=title||oldDelegate.kind!=kind;
}
