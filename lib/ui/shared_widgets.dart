part of '../main.dart';

class OrnamentalDivider extends StatelessWidget {
  const OrnamentalDivider({super.key});
  @override Widget build(BuildContext context)=>Row(children:[
    Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.45))),
    Padding(padding:EdgeInsets.symmetric(horizontal:10),
      child:Text('✦  ☾  ✦',style:TextStyle(color:C.gold,fontSize:13,letterSpacing:2))),
    Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.45))),
  ]);
}

class MoonPhaseCard extends StatefulWidget {
  const MoonPhaseCard({super.key});
  @override State<MoonPhaseCard> createState()=>_MoonPhaseCardState();
}
class _MoonPhaseCardState extends State<MoonPhaseCard> {
  late LunarPhaseData phase=LunarPhaseData.now(); Timer? timer;
  @override void initState(){super.initState();timer=Timer.periodic(Duration(minutes:15),(_){if(mounted)setState(()=>phase=LunarPhaseData.now());});}
  @override void dispose(){timer?.cancel();super.dispose();}
  @override Widget build(BuildContext context){
    final percent=(phase.illumination*100).round();
    return Container(margin:EdgeInsets.only(bottom:19),padding:const EdgeInsets.fromLTRB(16,14,16,14),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.gradientStart,C.gradientEnd]),border:Border.all(color:C.gold.withValues(alpha:.68),width:1.1)),
      child:Row(children:[
        SizedBox(width:76,height:76,child:CustomPaint(painter:MoonDiskPainter(elongation:phase.elongation))),
        SizedBox(width:15),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('DER MOND HEUTE',style:TextStyle(color:C.blue,fontSize:10,letterSpacing:1.8,fontWeight:FontWeight.w600)),
          SizedBox(height:3),
          Text(phase.name,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),
          SizedBox(height:2),
          Text('$percent % beleuchtet · ${phase.waxing?'zunehmend':'abnehmend'}',style:TextStyle(color:C.cream,fontSize:12)),
          SizedBox(height:7),
          ClipRRect(borderRadius:BorderRadius.circular(5),child:LinearProgressIndicator(value:phase.illumination,minHeight:5,backgroundColor:C.blue.withValues(alpha:.22),valueColor:AlwaysStoppedAnimation<Color>(C.paleGold))),
          SizedBox(height:4),
          Text('Mondalter: ${phase.ageDays.toStringAsFixed(1)} Tage',style:TextStyle(color:C.blue,fontSize:10)),
        ])),SizedBox(width:4),Text('✧',style:TextStyle(color:C.gold,fontSize:18)),
      ]));
  }
}
class MoonDiskPainter extends CustomPainter {
  final double elongation; MoonDiskPainter({required this.elongation});
  @override void paint(Canvas canvas,Size size){
    final r=math.min(size.width,size.height)/2-3,center=Offset(size.width/2,size.height/2);
    canvas.drawCircle(center,r,Paint()..color=C.deepShadow);
    final e=elongation*math.pi/180,tx=center.dx+r*(elongation<=180?math.cos(e):-math.cos(e));
    final lit=Path()..moveTo(center.dx,center.dy-r)..cubicTo(tx,center.dy-r*.55,tx,center.dy+r*.55,center.dx,center.dy+r);
    if(elongation<=180){lit.cubicTo(center.dx+r,center.dy+r*.72,center.dx+r,center.dy-r*.72,center.dx,center.dy-r);}
    else{lit.cubicTo(center.dx-r,center.dy+r*.72,center.dx-r,center.dy-r*.72,center.dx,center.dy-r);}
    canvas.save();canvas.clipPath(Path()..addOval(Rect.fromCircle(center:center,radius:r)));
    canvas.drawPath(lit,Paint()..color=C.moon);canvas.restore();
    canvas.drawCircle(center,r,Paint()..color=C.gold.withValues(alpha:.8)..style=PaintingStyle.stroke..strokeWidth=1.1);
  }
  @override bool shouldRepaint(covariant MoonDiskPainter old)=>old.elongation!=elongation;
}

class IllustratedPageHeader extends StatelessWidget {
  final String asset,title,subtitle;
  const IllustratedPageHeader({super.key,required this.asset,required this.title,required this.subtitle});
  @override Widget build(BuildContext context)=>Container(
    height:148,margin:const EdgeInsets.fromLTRB(14,14,14,12),padding:const EdgeInsets.all(3),
    decoration:BoxDecoration(
      borderRadius:BorderRadius.circular(22),
      gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.paleGold,C.gold,C.blue.withValues(alpha:.72),C.gold]),
      boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.48),blurRadius:15,offset:const Offset(0,5))],
    ),
    child:Container(
      clipBehavior:Clip.antiAlias,
      decoration:BoxDecoration(
        borderRadius:BorderRadius.circular(22),
        border:Border.all(color:C.gold.withValues(alpha:.62),width:.8),
      ),
      child:Stack(fit:StackFit.expand,children:[
        Image.asset(asset,fit:BoxFit.cover,errorBuilder:(_,__,___)=>DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd])))),
        DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.centerLeft,end:Alignment.centerRight,
          colors:C.dark
            ? [C.black.withValues(alpha:.94),C.black.withValues(alpha:.76),C.black.withValues(alpha:.28)]
            : [const Color(0xFFFFF0D8).withValues(alpha:.94),const Color(0xFFFFF0D8).withValues(alpha:.78),const Color(0xFFFFF0D8).withValues(alpha:.22)]))),
        Positioned.fill(child:IgnorePointer(child:CustomPaint(painter:BotanicalCornerPainter()))),
        Positioned(left:13,right:13,top:7,child:IgnorePointer(child:Row(children:[
          Expanded(child:Container(height:.7,color:C.gold.withValues(alpha:.55))),
          Padding(padding:const EdgeInsets.symmetric(horizontal:8),child:Text('❧  ✦  ❧',style:TextStyle(color:C.gold.withValues(alpha:.85),fontSize:11))),
          Expanded(child:Container(height:.7,color:C.gold.withValues(alpha:.55))),
        ]))),
        Positioned(left:13,right:13,bottom:7,child:IgnorePointer(child:Row(children:[
          Expanded(child:Container(height:.7,color:C.gold.withValues(alpha:.42))),
          Padding(padding:const EdgeInsets.symmetric(horizontal:8),child:Icon(Icons.auto_awesome,color:C.gold.withValues(alpha:.8),size:11)),
          Expanded(child:Container(height:.7,color:C.gold.withValues(alpha:.42))),
        ]))),
        Padding(padding:const EdgeInsets.fromLTRB(19,15,54,18),child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[
            Container(width:24,height:1,color:C.gold.withValues(alpha:.9)),
            const SizedBox(width:7),
            Text('COMPENDIUM  ·  WISSENSARCHIV',style:TextStyle(color:C.blue,fontSize:9,letterSpacing:1.7,fontWeight:FontWeight.w700)),
          ]),
          const SizedBox(height:7),
          Text(title,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:27,height:1.02,shadows:C.headingGlow)),
          const SizedBox(height:6),
          Text(subtitle,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.cream,fontSize:12,height:1.28)),
          const SizedBox(height:9),
          Row(children:[
            Container(width:36,height:1,color:C.gold.withValues(alpha:.72)),
            Padding(padding:const EdgeInsets.symmetric(horizontal:7),child:Icon(Icons.auto_awesome,color:C.gold,size:11)),
            Container(width:20,height:1,color:C.gold.withValues(alpha:.42)),
          ]),
        ])),
        Positioned(right:13,top:11,child:Icon(Icons.nightlight_round,color:C.paleGold.withValues(alpha:.92),size:23)),
        Positioned(right:13,bottom:10,child:Text('✧  ✦  ✧',style:TextStyle(color:C.gold,fontSize:11,letterSpacing:2))),
      ]),
    ),
  );
}

class GrimoireTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final String? imageAsset;
  final String? fallbackImageAsset;
  const GrimoireTile({super.key,required this.title,required this.icon,required this.onTap,this.imageAsset,this.fallbackImageAsset});

  @override Widget build(BuildContext context)=>Material(
    color:Colors.transparent,
    child:InkWell(
      borderRadius:BorderRadius.circular(22),
      onTap:onTap,
      child:Container(
        clipBehavior:Clip.antiAlias,
        decoration:BoxDecoration(
          gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
            colors:C.dark
              ? const [Color(0xFF17243A),Color(0xFF0A111D)]
              : const [Color(0xFFFFF3DF),Color(0xFFE9D3AC),Color(0xFFFFF0D5)]),
          borderRadius:BorderRadius.circular(22),
          border:Border.all(color:C.gold.withValues(alpha:C.dark ? .92 : .98),width:1.25),
          boxShadow:[
            BoxShadow(color:C.deepShadow.withValues(alpha:C.dark ? .58 : .42),blurRadius:11,offset:const Offset(0,4)),
            BoxShadow(color:C.gold.withValues(alpha:.13),blurRadius:5,spreadRadius:.4),
          ],
        ),
        child:LayoutBuilder(builder:(context,constraints){
          final imageHeight=constraints.maxHeight*.58;
          Widget fallback()=>Container(
            color:C.tileStart,alignment:Alignment.center,
            child:Image.asset(fallbackImageAsset??imageAsset??'',fit:BoxFit.contain,
              errorBuilder:(context,error,stack)=>Icon(icon,color:C.paleGold,size:38)),
          );
          return Stack(fit:StackFit.expand,children:[
            Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(
              gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
                colors:[C.tileStart,C.tileEnd,C.tileStart])))),
            Positioned(left:7,right:7,top:8,height:imageHeight-7,
              child:imageAsset==null?fallback():Image.asset(imageAsset!,fit:BoxFit.contain,
                errorBuilder:(context,error,stack)=>fallback())),
            Positioned(left:7,right:7,bottom:8,height:constraints.maxHeight-imageHeight,
              child:Center(child:Padding(
                padding:const EdgeInsets.symmetric(horizontal:3),
                child:Text(title,textAlign:TextAlign.center,maxLines:3,
                  overflow:TextOverflow.ellipsis,
                  style:TextStyle(color:C.dark ? C.cream : const Color(0xFF49321F),
                    fontFamily:C.headingFont,fontStyle:FontStyle.italic,
                    shadows:C.dark ? C.headingGlow : const [],
                    fontSize:constraints.maxWidth<105?13:16,
                    height:1.02,fontWeight:FontWeight.w700,letterSpacing:.15)),
              ))),
            Positioned.fill(child:IgnorePointer(child:CustomPaint(painter:TileFiligreePainter()))),
            Positioned(top:5,left:0,right:0,child:Center(
              child:Text('❧  ✦  ❧',style:TextStyle(color:C.gold.withValues(alpha:.9),fontSize:9,letterSpacing:1.5)))),
            Positioned(bottom:3,left:0,right:0,child:Center(
              child:Container(width:30,height:1,color:C.gold.withValues(alpha:.65)))),
          ]);
        }),
      ),
    ),
  );
}

class TileFiligreePainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size) {
    final p=Paint()..color=C.gold.withValues(alpha:.62)..style=PaintingStyle.stroke..strokeWidth=1;
    final path=Path()
      ..moveTo(8,28)..cubicTo(8,10,20,8,28,8)
      ..moveTo(size.width-8,28)..cubicTo(size.width-8,10,size.width-20,8,size.width-28,8)
      ..moveTo(8,size.height-28)..cubicTo(8,size.height-10,20,size.height-8,28,size.height-8)
      ..moveTo(size.width-8,size.height-28)..cubicTo(size.width-8,size.height-10,size.width-20,size.height-8,size.width-28,size.height-8);
    canvas.drawPath(path,p);
    final dot=Paint()..color=C.gold.withValues(alpha:.8);
    canvas.drawCircle(Offset(10,10),1.6,dot);
    canvas.drawCircle(Offset(size.width-10,10),1.6,dot);
    canvas.drawCircle(Offset(10,size.height-10),1.6,dot);
    canvas.drawCircle(Offset(size.width-10,size.height-10),1.6,dot);
    final curl=Paint()..color=C.gold.withValues(alpha:.72)..style=PaintingStyle.stroke..strokeWidth=.8;
    for(final corner in [
      Offset(8,8),Offset(size.width-8,8),
      Offset(8,size.height-8),Offset(size.width-8,size.height-8),
    ]){
      final sx=corner.dx<size.width/2?1.0:-1.0;
      final sy=corner.dy<size.height/2?1.0:-1.0;
      final flourish=Path()
        ..moveTo(corner.dx+sx*5,corner.dy+sy*18)
        ..cubicTo(corner.dx+sx*4,corner.dy+sy*8,corner.dx+sx*17,corner.dy+sy*4,corner.dx+sx*18,corner.dy+sy*13)
        ..cubicTo(corner.dx+sx*19,corner.dy+sy*21,corner.dx+sx*8,corner.dy+sy*22,corner.dx+sx*10,corner.dy+sy*14);
      canvas.drawPath(flourish,curl);
      canvas.drawOval(Rect.fromCenter(center:Offset(corner.dx+sx*23,corner.dy+sy*23),width:4,height:8),
        Paint()..color=C.dark ? const Color(0xFF91A17A) : const Color(0xFF8C9A70));
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class BotanicalCornerPainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size){
    final stem=Paint()..color=C.gold.withValues(alpha:.42)..style=PaintingStyle.stroke..strokeWidth=1;
    final leaf=Paint()..color=(C.dark?const Color(0xFF758A70):const Color(0xFF8C9A70)).withValues(alpha:.42);
    for(final corner in [Offset(0,0),Offset(size.width,0),Offset(0,size.height),Offset(size.width,size.height)]){
      final sx=corner.dx==0?1.0:-1.0,sy=corner.dy==0?1.0:-1.0;
      final start=Offset(corner.dx+sx*9,corner.dy+sy*18);
      final end=Offset(corner.dx+sx*30,corner.dy+sy*38);
      canvas.drawLine(start,end,stem);
      for(var i=0;i<3;i++){final t=.35+i*.22;final p=Offset(start.dx+(end.dx-start.dx)*t,start.dy+(end.dy-start.dy)*t);canvas.save();canvas.translate(p.dx,p.dy);canvas.rotate(sx*sy*.65);canvas.drawOval(Rect.fromCenter(center:Offset.zero,width:6,height:13),leaf);canvas.restore();}
    }
  }
  @override bool shouldRepaint(covariant BotanicalCornerPainter oldDelegate)=>false;
}

class NightGardenPainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size) {
    final rect=Offset.zero&size;
    canvas.drawRect(rect,Paint()..shader=LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[C.nightTop,C.nightMiddle,C.nightBottom]).createShader(rect));
    final moon=Paint()..color=C.moon.withValues(alpha:.9);
    canvas.drawCircle(Offset(size.width*.78,size.height*.23),27,moon);
    canvas.drawCircle(Offset(size.width*.80,size.height*.20),25,Paint()..color=C.cardStart);
    final stars=Paint()..color=C.paleGold.withValues(alpha:.9);
    for(final pt in [Offset(.12,.18),Offset(.25,.12),Offset(.44,.2),Offset(.61,.1),Offset(.91,.17),Offset(.86,.34),Offset(.2,.34)]) {
      final c=Offset(size.width*pt.dx,size.height*pt.dy);
      canvas.drawCircle(c,1.7,stars);
      canvas.drawLine(c-Offset(4,0),c+const Offset(4,0),stars..strokeWidth=.7);
      canvas.drawLine(c-Offset(0,4),c+const Offset(0,4),stars);
    }
    final trees=Paint()..color=C.tree;
    void tree(double x,double y,double h) {
      final w=h*.42;
      final path=Path()..moveTo(x,y-h)..lineTo(x-w*.55,y-h*.55)..lineTo(x-w*.24,y-h*.55)
        ..lineTo(x-w*.8,y-h*.12)..lineTo(x-w*.3,y-h*.12)..lineTo(x-w,y)
        ..lineTo(x+w,y)..lineTo(x+w*.3,y-h*.12)..lineTo(x+w*.8,y-h*.12)
        ..lineTo(x+w*.24,y-h*.55)..lineTo(x+w*.55,y-h*.55)..close();
      canvas.drawPath(path,trees);
    }
    for(var i=0;i<8;i++){tree(size.width*(i/7),size.height*.58,55+(i%3)*17);}
    final house=Paint()..color=C.house;
    final hx=size.width*.34, hy=size.height*.39, hw=size.width*.32, hh=size.height*.47;
    canvas.drawRect(Rect.fromLTWH(hx,hy,hw,hh),house);
    final roof=Path()..moveTo(hx-hw*.12,hy+hh*.12)..lineTo(hx+hw*.5,hy-hh*.48)
      ..lineTo(hx+hw*1.12,hy+hh*.12)..close();
    canvas.drawPath(roof,Paint()..color=C.deepShadow);
    canvas.drawLine(Offset(hx-hw*.12,hy+hh*.12),Offset(hx+hw*1.12,hy+hh*.12),
      Paint()..color=C.gold..strokeWidth=2);
    final chimney=Rect.fromLTWH(hx+hw*.72,hy-hh*.43,hw*.12,hh*.27);
    canvas.drawRect(chimney,Paint()..color=C.house);
    final glow=Paint()..color=C.warmGlow.withValues(alpha:.92);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(hx+hw*.15,hy+hh*.35,hw*.19,hh*.29),Radius.circular(3)),glow);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(hx+hw*.64,hy+hh*.35,hw*.19,hh*.29),Radius.circular(3)),glow);
    canvas.drawRect(Rect.fromLTWH(hx+hw*.42,hy+hh*.52,hw*.17,hh*.34),Paint()..color=C.deepShadow);
    final windowFrame=Paint()..color=C.gold..style=PaintingStyle.stroke..strokeWidth=1.5;
    for(final x in [hx+hw*.15,hx+hw*.64]){
      canvas.drawRect(Rect.fromLTWH(x,hy+hh*.35,hw*.19,hh*.29),windowFrame);
      canvas.drawLine(Offset(x+hw*.095,hy+hh*.35),Offset(x+hw*.095,hy+hh*.64),windowFrame);
      canvas.drawLine(Offset(x,hy+hh*.495),Offset(x+hw*.19,hy+hh*.495),windowFrame);
    }
    // Warm lantern and a small seated cat silhouette in the moonlit garden.
    final lanternX=size.width*.13, lanternY=size.height*.43;
    canvas.drawCircle(Offset(lanternX,lanternY+14),24,
      Paint()..color=Color(0xFFE3A64D).withValues(alpha:.12)..maskFilter=const MaskFilter.blur(BlurStyle.normal,13));
    final lantern=Paint()..color=Color(0xFF172235);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(lanternX-12,lanternY,24,31),Radius.circular(5)),lantern);
    canvas.drawRect(Rect.fromLTWH(lanternX-9,lanternY+6,18,18),glow);
    final lanternLine=Paint()..color=C.gold..style=PaintingStyle.stroke..strokeWidth=1.5;
    canvas.drawArc(Rect.fromLTWH(lanternX-8,lanternY-10,16,16),math.pi,math.pi, false,lanternLine);
    canvas.drawLine(Offset(lanternX-15,lanternY+32),Offset(lanternX+15,lanternY+32),lanternLine);
    final cat=Paint()..color=const Color(0xFF050911);
    final cx=size.width*.67, cy=size.height*.56;
    canvas.drawOval(Rect.fromCenter(center:Offset(cx,cy+14),width:38,height:31),cat);
    canvas.drawCircle(Offset(cx,cy-5),15,cat);
    final ears=Path()..moveTo(cx-13,cy-13)..lineTo(cx-11,cy-31)..lineTo(cx-1,cy-18)
      ..moveTo(cx+2,cy-18)..lineTo(cx+13,cy-31)..lineTo(cx+14,cy-11);
    canvas.drawPath(ears,cat);
    final tail=Path()..moveTo(cx+14,cy+20)..cubicTo(cx+39,cy+20,cx+33,cy-4,cx+23,cy+2);
    canvas.drawPath(tail,Paint()..color=const Color(0xFF050911)..style=PaintingStyle.stroke..strokeWidth=5..strokeCap=StrokeCap.round);
    final flower=Paint()..color=Color(0xFF8F72A9).withValues(alpha:.85);
    for(var i=0;i<5;i++){
      final x=size.width*(.08+i*.035), y=size.height*(.62+(i%2)*.025);
      canvas.drawCircle(Offset(x,y),2.5,flower);
      canvas.drawCircle(Offset(x+3,y-3),2,flower);
    }
    final gold=Paint()..color=C.gold.withValues(alpha:.8)..style=PaintingStyle.stroke..strokeWidth=1;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(1,1,size.width-2,size.height-2),Radius.circular(20)),gold);
    final vines=Paint()..color=C.gold.withValues(alpha:.75)..style=PaintingStyle.stroke..strokeWidth=1.5;
    for(final side in [0.0,1.0]){
      final x=side==0?12.0:size.width-12;
      final path=Path()..moveTo(x,size.height*.15)..quadraticBezierTo(x+(side==0?18:-18),size.height*.24,x,size.height*.34)
        ..quadraticBezierTo(x+(side==0?18:-18),size.height*.43,x,size.height*.52);
      canvas.drawPath(path,vines);
      for(var i=0;i<3;i++){
        final y=size.height*(.2+i*.13);
        canvas.drawOval(Rect.fromCenter(center:Offset(x+(side==0?8:-8),y),width:8,height:15),
          Paint()..color=C.gold.withValues(alpha:.58));
      }
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}


class GlobalGrimoireFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = C.gold.withValues(alpha: C.dark ? .34 : .48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const inset = 5.0;
    const length = 25.0;
    final rect = Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(15)), line);
    for (final corner in <Offset>[
      const Offset(inset, inset),
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      Offset(size.width - inset, size.height - inset),
    ]) {
      final sx = corner.dx < size.width / 2 ? 1.0 : -1.0;
      final sy = corner.dy < size.height / 2 ? 1.0 : -1.0;
      final path = Path()
        ..moveTo(corner.dx + sx * length, corner.dy)
        ..quadraticBezierTo(corner.dx + sx * 8, corner.dy + sy * 2, corner.dx + sx * 2, corner.dy + sy * 8)
        ..quadraticBezierTo(corner.dx, corner.dy + sy * 16, corner.dx, corner.dy + sy * length);
      canvas.drawPath(path, line);
      final star = Paint()..color = C.gold.withValues(alpha: C.dark ? .72 : .82);
      canvas.drawCircle(Offset(corner.dx + sx * 5, corner.dy + sy * 5), 1.4, star);
    }
  }

  @override
  bool shouldRepaint(covariant GlobalGrimoireFramePainter oldDelegate) => true;
}


class ArchiveSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction textInputAction;
  const ArchiveSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction=TextInputAction.search,
  });
  @override Widget build(BuildContext context)=>TextField(
    controller:controller,
    onChanged:onChanged,
    onSubmitted:onSubmitted,
    textInputAction:textInputAction,
    decoration:InputDecoration(
      prefixIcon:const Icon(Icons.search),
      hintText:hintText,
      suffixIcon:controller.text.isEmpty?null:IconButton(
        tooltip:'Suche löschen',
        onPressed:(){controller.clear();onChanged?.call('');},
        icon:const Icon(Icons.close),
      ),
    ),
  );
}
