part of '../../main.dart';

class BotanicalTeachingPlate extends StatelessWidget {
  final String title;
  final Map<String,String> profile;
  const BotanicalTeachingPlate({super.key,required this.title,required this.profile});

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
          Icon(Icons.local_florist_outlined,color:C.paleGold),
          const SizedBox(width:9),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('BOTANISCHE LEHRTAFEL',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
            Text(title,style:TextStyle(color:C.blue,fontSize:12)),
          ])),
          Text('✧  ✧',style:TextStyle(color:C.gold)),
        ]),
        const SizedBox(height:10),
        ClipRRect(borderRadius:BorderRadius.circular(12),child:SizedBox(
          width:double.infinity,height:260,
          child:CustomPaint(painter:_BotanicalPlatePainter()),
        )),
        const SizedBox(height:10),
        _plateRow('BOTANISCHER NAME',profile['botanical_name']??'Nicht bestimmt'),
        _plateRow('STANDORT',profile['habitat']??'Keine Angabe'),
        _plateRow('ERKENNUNG',profile['properties']??'Keine Beschreibung hinterlegt'),
        _plateRow('BETRACHTETE PFLANZENTEILE',parts.isEmpty?'Keine Angabe':parts),
        _plateRow('SAISON',profile['season']??'Keine Angabe'),
        if(body.isNotEmpty)_plateRow('TAFELNOTIZ',body),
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
  @override
  void paint(Canvas canvas,Size size) {
    final bg=Paint()..shader=const LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[Color(0xFFEEE2C5),Color(0xFFD8C6A0),Color(0xFFE8D9B9)],
    ).createShader(Offset.zero&size);
    canvas.drawRect(Offset.zero&size,bg);
    final frame=Paint()..color=const Color(0xFF9A7540)..style=PaintingStyle.stroke..strokeWidth=1;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(7,7,size.width-14,size.height-14),const Radius.circular(7)),frame);
    final ink=Paint()..color=const Color(0xFF344A3B)..style=PaintingStyle.stroke..strokeWidth=2.1..strokeCap=StrokeCap.round;
    final fill=Paint()..color=const Color(0xFF71866A).withValues(alpha:.72)..style=PaintingStyle.fill;
    final stem=Path()..moveTo(size.width*.49,size.height*.79)..cubicTo(size.width*.43,size.height*.58,size.width*.57,size.height*.39,size.width*.50,size.height*.20);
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
    leaf(size.width*.48,size.height*.63,-.55);
    leaf(size.width*.51,size.height*.53,3.55);
    leaf(size.width*.49,size.height*.43,-.48);
    leaf(size.width*.51,size.height*.34,3.65);
    final flowerCenter=Offset(size.width*.50,size.height*.18);
    final petal=Paint()..color=const Color(0xFFB88C68)..style=PaintingStyle.fill;
    for(var i=0;i<8;i++){
      final a=i*math.pi/4;
      final p=Offset(flowerCenter.dx+math.cos(a)*10,flowerCenter.dy+math.sin(a)*10);
      canvas.drawCircle(p,6,petal);canvas.drawCircle(p,6,ink..style=PaintingStyle.stroke);
      ink.style=PaintingStyle.stroke;
    }
    canvas.drawCircle(flowerCenter,6,Paint()..color=const Color(0xFFC49A45));
    final root=Path()..moveTo(size.width*.49,size.height*.78)
      ..quadraticBezierTo(size.width*.42,size.height*.86,size.width*.38,size.height*.96)
      ..moveTo(size.width*.49,size.height*.78)..quadraticBezierTo(size.width*.53,size.height*.88,size.width*.56,size.height*.97)
      ..moveTo(size.width*.49,size.height*.82)..quadraticBezierTo(size.width*.47,size.height*.90,size.width*.46,size.height*.97);
    canvas.drawPath(root,ink);
    final textStyle=const TextStyle(color:Color(0xFF344A3B),fontSize:10,fontWeight:FontWeight.w600,letterSpacing:.5);
    void label(String text,Offset at,Offset to) {
      canvas.drawLine(at,to,Paint()..color=const Color(0xFF8A6738)..strokeWidth:1);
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
  bool shouldRepaint(covariant _BotanicalPlatePainter oldDelegate)=>false;
}
