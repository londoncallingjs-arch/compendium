part of '../../main.dart';

class BotanicalTeachingPlate extends StatelessWidget {
  final String title;
  final Map<String,String> profile;
  const BotanicalTeachingPlate({super.key,required this.title,required this.profile});

  String get _plateHeading {
    final type=(profile['botanical_name']??'').toLowerCase();
    final name=title.toLowerCase();
    if(type.contains('quarz')||type.contains('mineral')||type.contains('sio2')||
      ['amethyst','bergkristall','rosenquarz','citrin','fluorit','selenit','obsidian','labradorit','tigerauge'].any((item)=>name.contains(item)))return 'MINERALOGISCHE LEHRTAFEL';
    if(type.contains('mollusca')||type.contains('schalenmaterial')||type.contains('calciumcarbonat')||name.contains('muschel')||name.contains('schnecke'))return 'NATURFUND-LEHRTAFEL';
    if(type.contains('harz')||type.contains('boswellia')||type.contains('commiphora'))return 'MATERIAL-LEHRTAFEL';
    return 'BOTANISCHE LEHRTAFEL';
  }

  @override
  Widget build(BuildContext context) {
    final parts=(profile['parts_used']??'').trim();
    final safety=(profile['safety']??'Keine spezifischen Hinweise hinterlegt.').trim();
    final body=(profile['body']??profile['properties']??'').trim();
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
        const SizedBox(height:8),
        Text(title.toUpperCase(),maxLines:2,overflow:TextOverflow.ellipsis,
          style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,
            fontSize:29,height:1.05,shadows:C.headingGlow,letterSpacing:.5)),
        const SizedBox(height:4),
        Text(profile['botanical_name']??'Botanischer Name nicht hinterlegt',
          style:TextStyle(color:C.cream,fontSize:15,fontStyle:FontStyle.italic)),
        const SizedBox(height:13),
        GestureDetector(
          onTap:()=>showDialog<void>(context:context,barrierColor:Colors.black.withValues(alpha:.94),
            builder:(dialogContext)=>Dialog(
              backgroundColor:const Color(0xFF17191D),
              insetPadding:const EdgeInsets.all(12),
              child:SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
                Padding(padding:const EdgeInsets.fromLTRB(16,14,8,6),child:Row(children:[
                  Expanded(child:Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:22,fontStyle:FontStyle.italic))),
                  IconButton(onPressed:()=>Navigator.pop(dialogContext),icon:const Icon(Icons.close,color:C.paleGold)),
                ])),
                Flexible(child:InteractiveViewer(minScale:1,maxScale:4,child:AspectRatio(
                  aspectRatio:3/4,child:CustomPaint(painter:_BotanicalPlatePainter(title:title),child:const SizedBox.expand())))),
                const Padding(padding:EdgeInsets.all(12),child:Text('Zum Vergrößern auseinanderziehen',
                  style:TextStyle(color:Color(0xFF9AABC0),fontSize:12))),
              ])),
            )),
          child:Stack(alignment:Alignment.bottomRight,children:[
            ClipRRect(borderRadius:BorderRadius.circular(12),child:SizedBox(
              width:double.infinity,height:320,
              child:CustomPaint(painter:_BotanicalPlatePainter(title:title)),
            )),
            Container(margin:const EdgeInsets.all(9),padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),
              decoration:BoxDecoration(color:Colors.black.withValues(alpha:.72),borderRadius:BorderRadius.circular(20),
                border:Border.all(color:C.gold.withValues(alpha:.7))),
              child:const Row(mainAxisSize:MainAxisSize.min,children:[
                Icon(Icons.zoom_in,color:Color(0xFFE7D09B),size:16),SizedBox(width:5),
                Text('Vergrößern',style:TextStyle(color:Color(0xFFE7D09B),fontSize:11)),
              ])),
          ]),
        ),
        const SizedBox(height:10),
        _plateRow('BOTANISCHER NAME',profile['botanical_name']??'Nicht bestimmt'),
        _plateRow('STANDORT',profile['habitat']??'Keine Angabe'),
        _plateRow('ERKENNUNG',profile['properties']??'Keine Beschreibung hinterlegt'),
        _plateRow('BETRACHTETE PFLANZENTEILE',parts.isEmpty?'Keine Angabe':parts),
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
        _sourceLink(context,'Kew POWO · Taxonomie-Suche: ${profile['botanical_name']??title}','https://powo.science.kew.org/results?q=${Uri.encodeQueryComponent(profile['botanical_name']??title)}'),
        _sourceLink(context,'FloraWeb · Bundesamt für Naturschutz (Deutschland)','https://www.floraweb.de/'),
        _sourceLink(context,'BfR · Informationen zu Pflanzen und gesundheitlichen Risiken','https://www.bfr.bund.de/'),
        const SizedBox(height:4),
        Text('Die Grafik ist eine schematische Lernillustration, keine maßstabsgetreue Bestimmungstafel. Artbestimmung immer anhand mehrerer Merkmale und geeigneter Fachliteratur prüfen.',
          style:TextStyle(color:C.blue,fontSize:10,height:1.3)),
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

class _BotanicalPlatePainter extends CustomPainter {
  final String title;
  const _BotanicalPlatePainter({this.title=''});
  @override
  void paint(Canvas canvas,Size size) {
    final bg=Paint()..shader=const LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[Color(0xFFEEE2C5),Color(0xFFD8C6A0),Color(0xFFE8D9B9)],
    ).createShader(Offset.zero&size);
    canvas.drawRect(Offset.zero&size,bg);
    final frame=Paint()..color=const Color(0xFF9A7540)..style=PaintingStyle.stroke..strokeWidth=1;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(7,7,size.width-14,size.height-14),const Radius.circular(7)),frame);
    final materialName=title.toLowerCase();
    final isMineral=['amethyst','bergkristall','rosenquarz','citrin','fluorit','selenit','obsidian','labradorit','tigerauge','stein','kristall'].any((name)=>materialName.contains(name));
    final isShell=title.toLowerCase().contains('muschel')||title.toLowerCase().contains('schnecke');
    if(isMineral){
      final crystal=Paint()..color=const Color(0xFF667D9B)..style=PaintingStyle.fill;
      final line=Paint()..color=const Color(0xFF344A3B)..style=PaintingStyle.stroke..strokeWidth=2;
      final path=Path()
        ..moveTo(size.width*.50,size.height*.12)..lineTo(size.width*.68,size.height*.28)
        ..lineTo(size.width*.66,size.height*.70)..lineTo(size.width*.50,size.height*.83)
        ..lineTo(size.width*.34,size.height*.70)..lineTo(size.width*.32,size.height*.28)..close();
      canvas.drawPath(path,crystal);canvas.drawPath(path,line);
      canvas.drawLine(Offset(size.width*.50,size.height*.12),Offset(size.width*.50,size.height*.83),line);
      canvas.drawLine(Offset(size.width*.32,size.height*.28),Offset(size.width*.50,size.height*.42),line);
      canvas.drawLine(Offset(size.width*.68,size.height*.28),Offset(size.width*.50,size.height*.42),line);
      canvas.drawLine(Offset(size.width*.34,size.height*.70),Offset(size.width*.50,size.height*.42),line);
      canvas.drawLine(Offset(size.width*.66,size.height*.70),Offset(size.width*.50,size.height*.42),line);
      final label=TextPainter(text:const TextSpan(text:'KRISTALLFORM · MINERAL',style:TextStyle(color:Color(0xFF8A6738),fontSize:9,letterSpacing:1)),textDirection:TextDirection.ltr)..layout();
      label.paint(canvas,Offset((size.width-label.width)/2,size.height*.91));
      return;
    }
    if(isShell){
      final inkShell=Paint()..color=const Color(0xFF8A6738)..style=PaintingStyle.stroke..strokeWidth=2;
      final shellFill=Paint()..color=const Color(0xFFE0C99F)..style=PaintingStyle.fill;
      final shell=Path()..moveTo(size.width*.22,size.height*.72)
        ..cubicTo(size.width*.20,size.height*.25,size.width*.80,size.height*.18,size.width*.78,size.height*.72)
        ..quadraticBezierTo(size.width*.50,size.height*.88,size.width*.22,size.height*.72)..close();
      canvas.drawPath(shell,shellFill);canvas.drawPath(shell,inkShell);
      for(var i=0;i<7;i++){
        final x=size.width*(.27+i*.075);
        canvas.drawLine(Offset(size.width*.50,size.height*.43),Offset(x,size.height*.73),inkShell);
      }
      final spiral=Path()..moveTo(size.width*.50,size.height*.43)
        ..cubicTo(size.width*.42,size.height*.36,size.width*.37,size.height*.48,size.width*.45,size.height*.53)
        ..cubicTo(size.width*.55,size.height*.60,size.width*.63,size.height*.48,size.width*.56,size.height*.40);
      canvas.drawPath(spiral,inkShell);
      final label=TextPainter(text:const TextSpan(text:'SCHALENFORM · ZUWACHS',style:TextStyle(color:Color(0xFF8A6738),fontSize:9,letterSpacing:1)),textDirection:TextDirection.ltr)..layout();
      label.paint(canvas,Offset((size.width-label.width)/2,size.height*.91));
      return;
    }
    final ink=Paint()..color=const Color(0xFF344A3B)..style=PaintingStyle.stroke..strokeWidth=2.1..strokeCap=StrokeCap.round;
    final fill=Paint()..color=const Color(0xFF71866A).withValues(alpha:.72)..style=PaintingStyle.fill;
    final isDaisy=title.toLowerCase().contains('gänseblümchen');
    final isDandelion=title.toLowerCase().contains('löwenzahn');
    final isLavender=title.toLowerCase().contains('lavendel');
    final stem=Path()..moveTo(size.width*.49,size.height*.80)
      ..cubicTo(size.width*(isDaisy?.49:.43),size.height*.58,size.width*.57,size.height*.39,size.width*.50,size.height*.20);
    canvas.drawPath(stem,ink);
    void leaf(double x,double y,double angle) {
      canvas.save();
      canvas.translate(x,y);
      canvas.rotate(angle);
      final path=Path()..moveTo(0,0)..quadraticBezierTo(22,-24,42,0)..quadraticBezierTo(20,22,0,0);
      canvas.drawPath(path,fill);canvas.drawPath(path,ink);
      canvas.drawLine(Offset.zero,const Offset(39,0),ink);
      canvas.restore();
    }
    if(isDaisy){
      // Bellis perennis: characteristic low basal rosette and one leafless flower stalk.
      for(var i=0;i<9;i++){
        final a=i*math.pi*2/9;
        final x=size.width*.49+math.cos(a)*size.width*.12;
        final y=size.height*.80+math.sin(a)*size.height*.045;
        canvas.save();canvas.translate(x,y);canvas.rotate(a);
        final rosette=Path()..moveTo(0,0)..quadraticBezierTo(12,-18,27,-4)..quadraticBezierTo(15,9,0,0);
        canvas.drawPath(rosette,fill);canvas.drawPath(rosette,ink);canvas.drawLine(Offset.zero,const Offset(25,-3),ink);canvas.restore();
      }
    }else{
      leaf(size.width*.48,size.height*.63,-.55);
      leaf(size.width*.51,size.height*.53,3.55);
      leaf(size.width*.49,size.height*.43,-.48);
      leaf(size.width*.51,size.height*.34,3.65);
    }
    final flowerCenter=Offset(size.width*.50,size.height*.18);
    final petal=Paint()..color=const Color(0xFFB88C68)..style=PaintingStyle.fill;
    final petalCount=isDaisy?18:(isLavender?6:8);
    for(var i=0;i<petalCount;i++){
      final a=i*math.pi*2/petalCount;
      final radius=isDaisy?11.0:10.0;
      final p=Offset(flowerCenter.dx+math.cos(a)*radius,flowerCenter.dy+math.sin(a)*radius);
      final petalRadius=isDaisy?4.2:6.0;
      canvas.drawCircle(p,petalRadius,petal);canvas.drawCircle(p,petalRadius,ink..style=PaintingStyle.stroke);
      ink.style=PaintingStyle.stroke;
    }
    canvas.drawCircle(flowerCenter,isDaisy?7:6,Paint()..color=const Color(0xFFC49A45));
    if(isDandelion){
      // Dandelion flower head is a dense yellow composite head, not a daisy-like pink flower.
      canvas.drawCircle(flowerCenter,12,Paint()..color=const Color(0xFFE3B84F));
      for(var i=0;i<24;i++){
        final a=i*math.pi*2/24;
        canvas.drawLine(flowerCenter,Offset(flowerCenter.dx+math.cos(a)*18,flowerCenter.dy+math.sin(a)*18),
          Paint()..color=const Color(0xFF9A7540)..strokeWidth=1.2);
      }
    }
    final root=Path()..moveTo(size.width*.49,size.height*.78)
      ..quadraticBezierTo(size.width*.42,size.height*.86,size.width*.38,size.height*.96)
      ..moveTo(size.width*.49,size.height*.78)..quadraticBezierTo(size.width*.53,size.height*.88,size.width*.56,size.height*.97)
      ..moveTo(size.width*.49,size.height*.82)..quadraticBezierTo(size.width*.47,size.height*.90,size.width*.46,size.height*.97);
    canvas.drawPath(root,ink);
    final textStyle=const TextStyle(color:Color(0xFF344A3B),fontSize:10,fontWeight:FontWeight.w600,letterSpacing:.5);
    void label(String text,Offset at,Offset to) {
      canvas.drawLine(at,to,Paint()..color=const Color(0xFF8A6738)..strokeWidth=1);
      final tp=TextPainter(text:TextSpan(text:text,style:textStyle),textDirection:TextDirection.ltr)..layout(maxWidth:size.width*.28);
      tp.paint(canvas,at.translate(0,-14));
    }
    label('BLÜTE',Offset(size.width*.68,size.height*.15),Offset(size.width*.55,size.height*.18));
    label('BLATT',Offset(size.width*.70,size.height*.43),Offset(size.width*.56,size.height*.47));
    label('STÄNGEL',Offset(size.width*.12,size.height*.60),Offset(size.width*.43,size.height*.58));
    label('WURZEL',Offset(size.width*.68,size.height*.88),Offset(size.width*.55,size.height*.88));
    final footer=TextPainter(text:const TextSpan(text:'SCHEMATISCHE PFLANZENMORPHOLOGIE',style:TextStyle(color:Color(0xFF8A6738),fontSize:8,letterSpacing:1.2)),textDirection:TextDirection.ltr)..layout();
    footer.paint(canvas,Offset((size.width-footer.width)/2,size.height-20));
  }
  @override
  bool shouldRepaint(covariant _BotanicalPlatePainter oldDelegate)=>oldDelegate.title!=title;
}
