part of '../main.dart';

class OrnamentalDivider extends StatelessWidget {
  OrnamentalDivider({super.key});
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
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(19),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.gradientStart,C.gradientEnd]),border:Border.all(color:C.gold.withValues(alpha:.68),width:1.1)),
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

class GrimoireTile extends StatelessWidget {
  final String title; final IconData icon; final VoidCallback onTap; final String? imageAsset;
  const GrimoireTile({super.key,required this.title,required this.icon,required this.onTap,this.imageAsset});
  @override Widget build(BuildContext context)=>Material(
    color:Colors.transparent,
    child:InkWell(
      borderRadius:BorderRadius.circular(17),onTap:onTap,
      child:Container(
        decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(17),
          gradient:LinearGradient(
            begin:Alignment.topLeft,end:Alignment.bottomRight,
            colors:[C.tileStart,C.tileEnd]),
          border:Border.all(color:C.gold.withValues(alpha:.8),width:1.15),
          boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.35),blurRadius:12,offset:Offset(0,5))]),
        child:Stack(children:[
          Positioned.fill(child:CustomPaint(painter:TileFiligreePainter())),
          Positioned.fill(child:CustomPaint(painter:BotanicalCornerPainter())),
          Positioned(top:7,left:0,right:0,child:Center(
            child:Text('✧  ❧  ✧',style:TextStyle(color:C.gold.withValues(alpha:.72),fontSize:11)))),
          Center(child:Padding(
            padding:EdgeInsets.symmetric(horizontal:6,vertical:18),
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              if(imageAsset==null)Icon(icon,color:C.paleGold,size:32) else SizedBox(width:58,height:58,child:Image.asset(imageAsset!,fit:BoxFit.contain,errorBuilder:(context,error,stack)=>Icon(icon,color:C.paleGold,size:32))),
              SizedBox(height:12),
              Text(title,textAlign:TextAlign.center,
                style:TextStyle(color:C.cream,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:14,
                  height:1.18,fontWeight:FontWeight.w500)),
            ]))),
          Positioned(bottom:5,left:0,right:0,child:Center(
            child:Text('✦',style:TextStyle(color:C.gold.withValues(alpha:.8),fontSize:10)))),
        ]),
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
    final hx=size.width*.38, hy=size.height*.43;
    canvas.drawRect(Rect.fromLTWH(hx,hy,88,68),house);
    final roof=Path()..moveTo(hx-12,hy+5)..lineTo(hx+44,hy-38)..lineTo(hx+101,hy+5)..close();
    canvas.drawPath(roof,Paint()..color=C.deepShadow);
    final glow=Paint()..color=C.warmGlow.withValues(alpha:.85);
    canvas.drawRect(Rect.fromLTWH(hx+15,hy+23,13,19),glow);
    canvas.drawRect(Rect.fromLTWH(hx+58,hy+23,13,19),glow);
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
    final vines=Paint()..color=C.gold.withValues(alpha:.75)..style=PaintingStyle.stroke..strokeWidth:1.5;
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
