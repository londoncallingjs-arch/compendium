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

class _PhotoFrameOrnamentPainter extends CustomPainter {\n  @override void paint(Canvas canvas,Size size){\n    final p=Paint()..color=C.gold.withValues(alpha:.30)..style=PaintingStyle.stroke..strokeWidth:1;\n    final inset=12.0;\n    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(inset,inset,size.width-inset*2,size.height-inset*2),const Radius.circular(9)),p);\n    final text=TextPainter(text:TextSpan(text:'✦     ❧     ✦',style:TextStyle(color:C.gold.withValues(alpha:.55),fontSize:18)),textDirection:TextDirection.ltr)..layout();\n    text.paint(canvas,Offset((size.width-text.width)/2,24));\n  }\n  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;\n}\n\nclass _BotanicalPlatePainter extends CustomPainter {
  final String title;
  final String category;
  const _BotanicalPlatePainter({this.title='',this.category=''});

  static const _ink=Color(0xFF344A3B);
  static const _gold=Color(0xFF8A6738);
  static const _green=Color(0xFF71866A);

  void _label(Canvas canvas,Size size,String text,double x,double y,double tx,double ty) {
    final at=Offset(size.width*x,size.height*y);
    canvas.drawLine(at,Offset(size.width*tx,size.height*ty),
      Paint()..color=_gold..strokeWidth=1);
    final tp=TextPainter(text:TextSpan(text:text,style:const TextStyle(
      color:_ink,fontSize:9,fontWeight:FontWeight.w700,letterSpacing:.6)),
      textDirection:TextDirection.ltr)..layout(maxWidth:size.width*.31);
    tp.paint(canvas,at.translate(0,-13));
  }

  void _leaf(Canvas canvas,Offset center,double scale,double angle,
      {Color color=_green,bool serrated=false,bool needle=false}) {
    canvas.save();
    canvas.translate(center.dx,center.dy);
    canvas.rotate(angle);
    final fill=Paint()..color=color.withValues(alpha:.82);
    final line=Paint()..color=_ink..style=PaintingStyle.stroke..strokeWidth=1.35;
    final p=Path();
    if(needle) {
      p.moveTo(-scale*.58,0);
      p.quadraticBezierTo(0,-scale*.13,scale*.62,0);
      p.quadraticBezierTo(0,scale*.13,-scale*.58,0);
    } else {
      p.moveTo(-scale*.58,0);
      if(serrated) {
        p.quadraticBezierTo(-scale*.36,-scale*.24,-scale*.18,-scale*.15);
        p.lineTo(-scale*.08,-scale*.32);
        p.lineTo(scale*.04,-scale*.16);
        p.lineTo(scale*.20,-scale*.30);
        p.quadraticBezierTo(scale*.42,-scale*.20,scale*.58,0);
        p.quadraticBezierTo(scale*.35,scale*.24,scale*.12,scale*.18);
        p.lineTo(0,scale*.31);
        p.lineTo(-scale*.12,scale*.16);
        p.quadraticBezierTo(-scale*.40,scale*.22,-scale*.58,0);
      } else {
        p.cubicTo(-scale*.30,-scale*.34,scale*.30,-scale*.34,scale*.58,0);
        p.cubicTo(scale*.30,scale*.34,-scale*.30,scale*.34,-scale*.58,0);
      }
    }
    p.close();
    canvas.drawPath(p,fill);
    canvas.drawPath(p,line);
    canvas.drawLine(Offset(-scale*.48,0),Offset(scale*.48,0),line);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas,Size size) {
    final bg=Paint()..shader=const LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[Color(0xFFEEE2C5),Color(0xFFD8C6A0),Color(0xFFE8D9B9)],
    ).createShader(Offset.zero&size);
    canvas.drawRect(Offset.zero&size,bg);
    final frame=Paint()..color=_gold..style=PaintingStyle.stroke..strokeWidth=1.15;
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(9,9,size.width-18,size.height-18),const Radius.circular(12)),frame);
    final inner=Paint()..color=_gold.withValues(alpha:.42)..style=PaintingStyle.stroke..strokeWidth:.65;
    canvas.drawRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(15,15,size.width-30,size.height-30),const Radius.circular(9)),inner);
    final ornament=Paint()..color=_gold.withValues(alpha:.8)..style=PaintingStyle.stroke..strokeWidth=1;
    for(final corner in [Offset(22,22),Offset(size.width-22,22),Offset(22,size.height-22),Offset(size.width-22,size.height-22)]) {
      final sx=corner.dx<size.width/2?1.0:-1.0, sy=corner.dy<size.height/2?1.0:-1.0;
      final curl=Path()..moveTo(corner.dx,corner.dy+sy*18)
        ..cubicTo(corner.dx,corner.dy+sy*5,corner.dx+sx*17,corner.dy+sy*5,corner.dx+sx*18,corner.dy+sy*17)
        ..cubicTo(corner.dx+sx*18,corner.dy+sy*24,corner.dx+sx*7,corner.dy+sy*24,corner.dx+sx*9,corner.dy+sy*15);
      canvas.drawPath(curl,ornament);
      canvas.drawCircle(Offset(corner.dx+sx*24,corner.dy+sy*24),2.1,Paint()..color=_gold);
    }
    final n=title.toLowerCase();
    final group=category.toLowerCase();
    final mineral=group.contains('mineral')||group.contains('gestein')||['amethyst','bergkristall','rosenquarz','citrin','fluorit','selenit','obsidian','labradorit','tigerauge','turmalin'].any(n.contains);
    final shell=group.contains('naturfund')||group.contains('muschel')||group.contains('schale')||n.contains('muschel')||n.contains('schnecke');
    final insect=group.contains('insekt')||n.contains('biene')||n.contains('insekt');
    final feather=group.contains('feder')||group.contains('knochen')||n.contains('feder');
    final resin=group.contains('material-lehrtafel')||group.contains('harz')||group.contains('wachs')||n.contains('weihrauch')||n.contains('myrrhe')||n.contains('harz')||n.contains('wachs');
    final earth=group.contains('salz')||group.contains('erde')||group.contains('naturmaterial')||
      ['meersalz','steinsalz','tonerde','heilerde','kaolin','lehm','quarzsand','holzkohle','birkenkohle','kork','baumwolle','leinen','jute','schafwolle','seide'].any(n.contains);
    final lichen=group.contains('moos')||group.contains('flecht')||n.contains('moos')||n.contains('flechte');
    final fruit=group.contains('frucht')||group.contains('beere')||n.contains('beere')||n.contains('hagebutte');
    final tree=group.contains('baum')||group.contains('strauch')||n.contains('eiche')||n.contains('birke')||n.contains('holunder');
    final herb=group.contains('botanische')||group.contains('kräuter')||group.contains('pflanze')||group.contains('blüten')||group.contains('zierpflanze')||n.contains('minze')||n.contains('melisse')||n.contains('salbei')||
      n.contains('brennnessel')||n.contains('bärlauch')||n.contains('spitzwegerich')||
      n.contains('rosmarin')||n.contains('thymian')||n.contains('wermut')||
      n.contains('beifuß')||n.contains('waldmeister');

    if(mineral) {
      final crystal=Paint()..color=n.contains('amethyst')?const Color(0xFF82709F):
        n.contains('rosenquarz')?const Color(0xFFD49D9D):
        n.contains('citrin')?const Color(0xFFD5A64E):
        n.contains('fluorit')?const Color(0xFF7FA99A):
        n.contains('obsidian')?const Color(0xFF41464D):
        n.contains('labradorit')?const Color(0xFF647D8B):const Color(0xFF71869B);
      final edge=Paint()..color=_ink..style=PaintingStyle.stroke..strokeWidth=1.8;
      final p=Path()..moveTo(size.width*.50,size.height*.12)
        ..lineTo(size.width*.68,size.height*.30)..lineTo(size.width*.63,size.height*.76)
        ..lineTo(size.width*.50,size.height*.86)..lineTo(size.width*.35,size.height*.72)
        ..lineTo(size.width*.32,size.height*.29)..close();
      canvas.drawPath(p,Paint()..color=crystal.color.withValues(alpha:.88));
      canvas.drawPath(p,edge);
      canvas.drawLine(Offset(size.width*.50,size.height*.12),Offset(size.width*.50,size.height*.86),edge);
      canvas.drawLine(Offset(size.width*.32,size.height*.29),Offset(size.width*.50,size.height*.44),edge);
      canvas.drawLine(Offset(size.width*.68,size.height*.30),Offset(size.width*.50,size.height*.44),edge);
      _label(canvas,size,'KRISTALLFLÄCHE',.69,.28,.59,.36);
      _label(canvas,size,'SPALTRICHTUNG',.10,.66,.37,.62);
      _label(canvas,size,'MINERAL · STRUKTUR',.30,.92,.50,.84);
      return;
    }

    if(shell) {
      final ink=Paint()..color=_gold..style=PaintingStyle.stroke..strokeWidth=2;
      final fill=Paint()..color=const Color(0xFFE0C99F);
      final p=Path()..moveTo(size.width*.18,size.height*.72)
        ..cubicTo(size.width*.15,size.height*.22,size.width*.83,size.height*.17,size.width*.82,size.height*.72)
        ..quadraticBezierTo(size.width*.50,size.height*.91,size.width*.18,size.height*.72)..close();
      canvas.drawPath(p,fill);canvas.drawPath(p,ink);
      for(var i=0;i<9;i++){
        final x=size.width*(.22+i*.07);
        canvas.drawLine(Offset(size.width*.50,size.height*.43),Offset(x,size.height*.73),ink);
      }
      final spiral=Path()..moveTo(size.width*.50,size.height*.43)
        ..cubicTo(size.width*.39,size.height*.34,size.width*.35,size.height*.51,size.width*.46,size.height*.56)
        ..cubicTo(size.width*.59,size.height*.62,size.width*.66,size.height*.47,size.width*.55,size.height*.39);
      canvas.drawPath(spiral,ink);
      _label(canvas,size,'WIRBEL',.68,.22,.56,.42);
      _label(canvas,size,'ZUWACHSRIPPEN',.08,.72,.28,.66);
      _label(canvas,size,'SCHALENRAND',.62,.84,.68,.70);
      return;
    }

    if(insect) {
      final body=Paint()..color=const Color(0xFFC99B36);
      final dark=Paint()..color=_ink..style=PaintingStyle.stroke..strokeWidth=1.8;
      canvas.drawOval(Rect.fromCenter(center:Offset(size.width*.50,size.height*.53),width:size.width*.18,height:size.height*.34),body);
      canvas.drawOval(Rect.fromCenter(center:Offset(size.width*.50,size.height*.53),width:size.width*.18,height:size.height*.34),dark);
      canvas.drawCircle(Offset(size.width*.50,size.height*.32),size.width*.07,body);
      canvas.drawCircle(Offset(size.width*.50,size.height*.32),size.width*.07,dark);
      for(final side in [-1,1]) {
        final wing=Path()..moveTo(size.width*.47,size.height*.43)
          ..quadraticBezierTo(size.width*(.12+(side==1 ? .0 : 0)),size.height*.18,size.width*(.50+side*.30),size.height*.34)
          ..quadraticBezierTo(size.width*.58,size.height*.48,size.width*.47,size.height*.43);
        canvas.drawPath(wing,Paint()..color=const Color(0xFFE8E1C9).withValues(alpha:.9));
        canvas.drawPath(wing,dark);
        for(var i=0;i<3;i++){
          final x=size.width*(.44+side*.04);
          canvas.drawLine(Offset(x,size.height*(.54+i*.08)),Offset(size.width*(.34+side*.18),size.height*(.66+i*.06)),dark);
        }
      }
      for(var i=0;i<3;i++)canvas.drawLine(Offset(size.width*(.43+i*.07),size.height*.43),
        Offset(size.width*(.43+i*.07),size.height*.65),dark);
      _label(canvas,size,'FLÜGEL',.68,.22,.62,.36);
      _label(canvas,size,'BRUSTSTÜCK',.08,.55,.42,.53);
      _label(canvas,size,'HINTERLEIB',.66,.76,.56,.63);
      return;
    }

    if(feather) {
      final shaft=Paint()..color=_gold..strokeWidth=2;
      final path=Path()..moveTo(size.width*.34,size.height*.84)
        ..quadraticBezierTo(size.width*.55,size.height*.47,size.width*.68,size.height*.15);
      canvas.drawPath(path,shaft);
      for(var i=0;i<19;i++){
        final t=i/19;
        final x=size.width*(.37+t*.29);
        final y=size.height*(.80-t*.62);
        final len=size.width*(.08*(1-t*.55));
        canvas.drawLine(Offset(x,y),Offset(x-len,y-size.height*.10),Paint()..color=_ink..strokeWidth=1.1);
        canvas.drawLine(Offset(x,y),Offset(x+len*.72,y-size.height*.07),Paint()..color=_ink..strokeWidth=1.1);
      }
      _label(canvas,size,'FAHNE',.08,.34,.39,.42);
      _label(canvas,size,'SCHAFT',.69,.58,.54,.60);
      _label(canvas,size,'KIEL',.12,.84,.36,.83);
      return;
    }

    if(resin) {
      final wax=n.contains('wachs');
      final fill=Paint()..color=wax ? const Color(0xFFE5C76F) : const Color(0xFF9A7045);
      final edge=Paint()..color=_gold..style=PaintingStyle.stroke..strokeWidth=1.7;
      final rng=[Offset(.34,.48),Offset(.51,.39),Offset(.62,.56),Offset(.43,.67),Offset(.68,.72)];
      for(var i=0;i<rng.length;i++){
        final p=Offset(size.width*rng[i].dx,size.height*rng[i].dy);
        canvas.drawOval(Rect.fromCenter(center:p,width:size.width*(.17-i*.012),height:size.height*(.14-i*.008)),fill);
        canvas.drawOval(Rect.fromCenter(center:p,width:size.width*(.17-i*.012),height:size.height*(.14-i*.008)),edge);
      }
      _label(canvas,size,wax?'WACHS':'HARZTROPFEN',.08,.22,.37,.43);
      _label(canvas,size,'MATERIALSTRUKTUR',.62,.84,.60,.69);
      _label(canvas,size,'NATURMATERIAL',.29,.92,.49,.79);
      return;
    }

    if(earth) {
      final line=Paint()..color=_gold..style=PaintingStyle.stroke..strokeWidth=1.5;
      final fills=[const Color(0xFFB79A6C),const Color(0xFF8F7959),const Color(0xFFD8C39A)];
      for(var i=0;i<3;i++){
        final y=size.height*(.42+i*.13);
        final p=Path()..moveTo(size.width*.16,y)
          ..quadraticBezierTo(size.width*.32,y-size.height*.07,size.width*.50,y)
          ..quadraticBezierTo(size.width*.70,y+size.height*.06,size.width*.84,y-size.height*.01)
          ..lineTo(size.width*.84,y+size.height*.12)..lineTo(size.width*.16,y+size.height*.12)..close();
        canvas.drawPath(p,Paint()..color=fills[i]);
        canvas.drawPath(p,line);
      }
      for(var i=0;i<18;i++){
        final x=size.width*(.22+(i%6)*.105);
        final y=size.height*(.35+(i~/6)*.13);
        canvas.drawCircle(Offset(x,y),2.2,Paint()..color=_gold);
      }
      _label(canvas,size,'OBERFLÄCHE',.08,.22,.29,.39);
      _label(canvas,size,'SCHICHTEN / KÖRNUNG',.58,.78,.62,.65);
      _label(canvas,size,'MATERIALPROBE',.32,.92,.50,.80);
      return;
    }

    if(lichen) {
      final p=Paint()..color=const Color(0xFF78866A)..style=PaintingStyle.fill;
      final line=Paint()..color=_ink..style=PaintingStyle.stroke..strokeWidth=1.3;
      for(var i=0;i<7;i++){
        final x=size.width*(.28+(i%3)*.17);
        final y=size.height*(.38+(i~/3)*.17);
        final blob=Path()..addOval(Rect.fromCenter(center:Offset(x,y),width:size.width*.22,height:size.height*.16));
        canvas.drawPath(blob,p);canvas.drawPath(blob,line);
      }
      _label(canvas,size,'LAGER / POLSTER',.08,.22,.34,.43);
      _label(canvas,size,'THALLUS',.66,.70,.58,.62);
      _label(canvas,size,'WUCHSFORM',.30,.92,.49,.77);
      return;
    }

    if(fruit) {
      final berry=n.contains('beere');
      final fruitPaint=Paint()..color=n.contains('hagebutte')?const Color(0xFFB64E3D):const Color(0xFF554A69);
      final edge=Paint()..color=_ink..style=PaintingStyle.stroke..strokeWidth=1.5;
      for(var i=0;i<5;i++){
        final x=size.width*(.34+(i%3)*.14);
        final y=size.height*(.42+(i~/3)*.17);
        canvas.drawCircle(Offset(x,y),size.width*(berry ? .085 : .10),fruitPaint);
        canvas.drawCircle(Offset(x,y),size.width*(berry ? .085 : .10),edge);
      }
      _label(canvas,size,'FRUCHT',.08,.30,.34,.44);
      _label(canvas,size,'KELCH / STIEL',.62,.68,.57,.60);
      _label(canvas,size,'SAMEN / FRUCHTTEILE',.20,.91,.47,.68);
      return;
    }

    // Botanical plate: species-dependent silhouette and leaf form.
    final stem=Paint()..color=_ink..style=PaintingStyle.stroke..strokeWidth=2.2..strokeCap=StrokeCap.round;
    final isLavender=n.contains('lavendel');
    final isRosemary=n.contains('rosmarin');
    final isSage=n.contains('salbei');
    final isMint=n.contains('minze')||n.contains('melisse')||n.contains('brennnessel');
    final isDaisy=n.contains('gänseblümchen');
    final isDandelion=n.contains('löwenzahn');
    final isChamomile=n.contains('kamille');
    final isCalendula=n.contains('ringelblume');
    final isLilac=n.contains('flieder');
    final isYarrow=n.contains('schafgarbe');
    final isTree=tree;
    final stemPath=Path()..moveTo(size.width*.50,size.height*.84)
      ..cubicTo(size.width*.42,size.height*.62,size.width*.58,size.height*.39,size.width*.50,size.height*.22);
    canvas.drawPath(stemPath,stem);

    if(isTree) {
      final leafColor=n.contains('birke')?const Color(0xFF8B9A63):const Color(0xFF607B4D);
      for(var i=0;i<7;i++){
        final y=.36+i*.065;
        final side=i.isEven?-1.0:1.0;
        _leaf(canvas,Offset(size.width*(.50+side*.15),size.height*y),size.width*.19,
          side*.20,color:leafColor,serrated:n.contains('birke')||n.contains('eiche'));
      }
      _label(canvas,size,'BLATT / BLATTRAND',.07,.27,.36,.40);
      _label(canvas,size,'ZWEIG',.70,.57,.55,.58);
      _label(canvas,size,'KNOSPEN / FRÜCHTE',.08,.83,.43,.78);
    } else if(isLavender) {
      for(var i=0;i<8;i++){
        final y=.22+i*.055;
        canvas.drawOval(Rect.fromCenter(center:Offset(size.width*(.50+(i.isEven?-.035:.035)),size.height*y),
          width:size.width*.075,height:size.height*.045),Paint()..color=const Color(0xFF8872A3));
      }
      for(var i=0;i<5;i++)_leaf(canvas,Offset(size.width*(.43+i*.035),size.height*(.55+i*.055)),
        size.width*.22, i.isEven?-.35:3.45,needle:true,color:const Color(0xFF71816B));
      _label(canvas,size,'BLÜTENÄHRE',.67,.20,.54,.28);
      _label(canvas,size,'SCHMALE BLÄTTER',.07,.58,.40,.59);
      _label(canvas,size,'VERHOLZTE BASIS',.62,.84,.51,.79);
    } else if(isRosemary||n.contains('thymian')) {
      for(var i=0;i<10;i++){
        final y=.34+i*.045;
        _leaf(canvas,Offset(size.width*(i.isEven ? .42 : .58),size.height*y),size.width*.23,
          i.isEven?-.18:3.30,needle:true,color:const Color(0xFF71816B));
      }
      _label(canvas,size,'AROMATISCHE BLÄTTER',.06,.28,.39,.38);
      _label(canvas,size,'HOLZIGER STÄNGEL',.63,.72,.52,.70);
      _label(canvas,size,'TRIEBSPITZE',.33,.91,.50,.76);
    } else if(isLilac) {
      for(var i=0;i<5;i++){
        final x=size.width*(.30+i*.10);
        final y=size.height*(.30+(i.isEven ? .025 : .0));
        for(var j=0;j<7;j++){
          final angle=(j/7)*math.pi*2;
          canvas.drawCircle(Offset(x+math.cos(angle)*size.width*.035,
            y+math.sin(angle)*size.height*.035),size.width*.018,
            Paint()..color=const Color(0xFF9A79B7));
        }
        canvas.drawCircle(Offset(x,y),size.width*.021,Paint()..color=const Color(0xFFE0C9E8));
      }
      _leaf(canvas,Offset(size.width*.39,size.height*.59),size.width*.29,-.25,
        color:const Color(0xFF71866A));
      _leaf(canvas,Offset(size.width*.62,size.height*.70),size.width*.29,3.35,
        color:const Color(0xFF71866A));
      _label(canvas,size,'BLÜTENRISPE',.66,.19,.57,.29);
      _label(canvas,size,'GEGENSTÄNDIGE BLÄTTER',.05,.55,.39,.61);
      _label(canvas,size,'VERHOLZTER ZWEIG',.61,.87,.51,.78);
    } else if(isSage||isMint||herb) {
      final leafColor=isSage?const Color(0xFF87917B):const Color(0xFF66805D);
      for(var i=0;i<8;i++){
        final y=.34+i*.065;
        final side=i.isEven?-1.0:1.0;
        _leaf(canvas,Offset(size.width*(.50+side*.12),size.height*y),size.width*(isSage ? .30 : .26),
          side*.26,color:leafColor,serrated:isMint||n.contains('brennnessel'));
      }
      _label(canvas,size,'BLATT / BLATTRAND',.06,.25,.38,.39);
      _label(canvas,size,'GEGENSTÄNDIGE BLÄTTER',.62,.55,.55,.56);
      _label(canvas,size,'STÄNGEL',.15,.84,.46,.76);
    } else {
      final variant=title.runes.fold<int>(17,(value,unit)=>(value*31+unit)&0x7fffffff);
      final leafCount=5+(variant%4);
      final leafWidth=.19+(variant%5)*.018;
      final leafColor=Color.lerp(const Color(0xFF526D50),const Color(0xFF9A9B6B),(variant%7)/6)!;
      final serrated=(variant%3)==0;
      for(var i=0;i<leafCount;i++){
        final y=.35+i*(.48/leafCount);
        final side=i.isEven?-1.0:1.0;
        _leaf(canvas,Offset(size.width*(.50+side*(.10+(variant%3)*.012)),size.height*y),
          size.width*leafWidth,side*(.18+(variant%4)*.045),
          color:leafColor,serrated:serrated);
      }
      _label(canvas,size,'BLATTSTELLUNG',.06,.29,.39,.41);
      _label(canvas,size,'BLATT / FORM',.68,.54,.56,.56);
      _label(canvas,size,'STÄNGEL',.13,.83,.47,.75);
    }

    if(isDaisy||isDandelion||isChamomile||isCalendula||isYarrow||n.contains('johanniskraut')) {
      final center=Offset(size.width*.50,size.height*.20);
      final petals=Paint()..color=isCalendula?const Color(0xFFE5A94A):
        isDandelion?const Color(0xFFE3B84F):
        isYarrow?const Color(0xFFF0E8D4):const Color(0xFFF3EBDD);
      final count=isDandelion?28:isChamomile?16:isCalendula?14:12;
      for(var i=0;i<count;i++){
        final a=i*math.pi*2/count;
        final p=Offset(center.dx+math.cos(a)*size.width*.075,
          center.dy+math.sin(a)*size.height*.045);
        canvas.drawOval(Rect.fromCenter(center:p,width:size.width*.035,height:size.height*.025),petals);
      }
      canvas.drawCircle(center,size.width*.035,Paint()..color=const Color(0xFFC49A45));
      _label(canvas,size,'BLÜTENKÖRBCHEN',.66,.13,.54,.20);
    } else if(isLavender==false&&n.contains('holunderblüten')) {
      for(var i=0;i<13;i++){
        final a=i*math.pi*2/13;
        canvas.drawCircle(Offset(size.width*(.50+math.cos(a)*.12),
          size.height*(.22+math.sin(a)*.07)),size.width*.018,Paint()..color=Colors.white);
      }
    }
    final root=Path()..moveTo(size.width*.50,size.height*.82)
      ..quadraticBezierTo(size.width*.40,size.height*.89,size.width*.38,size.height*.97)
      ..moveTo(size.width*.50,size.height*.82)
      ..quadraticBezierTo(size.width*.57,size.height*.90,size.width*.61,size.height*.97);
    canvas.drawPath(root,stem);
    final footer=TextPainter(text:const TextSpan(text:'COMPENDIUM  ·  NATURKUNDE & MATERIALKUNDE',
      style:TextStyle(color:_gold,fontSize:8,fontWeight:FontWeight.w700,letterSpacing:1.15)),
      textDirection:TextDirection.ltr)..layout(maxWidth:size.width*.76);
    footer.paint(canvas,Offset((size.width-footer.width)/2,size.height-22));
    final seal=Paint()..color=_gold.withValues(alpha:.7)..style=PaintingStyle.stroke..strokeWidth:.8;
    canvas.drawCircle(Offset(size.width/2,size.height*.10),size.width*.018,seal);
    canvas.drawCircle(Offset(size.width/2,size.height*.10),size.width*.009,Paint()..color=_gold);
  }

  @override
  bool shouldRepaint(covariant _BotanicalPlatePainter oldDelegate)=>oldDelegate.title!=title||oldDelegate.category!=category;
}

