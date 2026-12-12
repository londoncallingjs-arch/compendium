part of '../../main.dart';

class DiyWorkshopPage extends StatefulWidget {
  const DiyWorkshopPage({super.key});
  @override State<DiyWorkshopPage> createState()=>_DiyWorkshopPageState();
}
class _DiyWorkshopPageState extends State<DiyWorkshopPage> {
  final query=TextEditingController();
  bool busy=false;
  String error='';
  List<Map<String,String>> results=[];
  static const ideas=[
    'Botanisches Mondglas selber machen','Blüten und Kräuter richtig pressen',
    'Duftsäckchen mit getrockneten Kräutern','DIY Kräuter- und Pflanzenetiketten',
    'Grimoire Kräuterkarten gestalten','Upcycling alter Apothekerflaschen',
    'Botanisches Lesezeichen','Saisonaler Türkranz aus Naturmaterialien',
    'Kleine Trockenblumen-Girlande','Kräuter-Aufbewahrung aus alten Gläsern',
    'Halloween-Dekoration aus Papier und Naturmaterialien','DIY Mondphasen-Wandbild',
  ];
  @override void dispose(){query.dispose();super.dispose();}
  Future<void> searchIdeas([String? preset]) async {
    final term=(preset??query.text).trim();
    if(term.isEmpty)return;
    query.text=term;
    setState(() { busy=true; error=''; results=[]; });
    try{
      const profile=ResearchProfile(
        id:'diy_projects',
        label:'DIY & Projekte',
        queryTerms:['DIY tutorial','materials list','tools','step by step instructions','time required','safety precautions'],
        safetyTerms:['flammable','toxic','irritant','ventilation','heat','sharp tools','allergy'],
      );
      final found=await ResearchService.searchProfile(
        term:'DIY Anleitung Bastelidee zuhause Schritt für Schritt Materialien Werkzeuge Kosten Zeitaufwand ' + term,
        profile:profile,
      );
      if(!mounted)return;
      setState(()=>results=found);
      if(found.isEmpty)setState(()=>error='Keine passenden Ideen gefunden. Versuche einen anderen Begriff.');
    }catch(e){if(mounted)setState(()=>error='Die Online-Suche ist gerade nicht erreichbar: $e');}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Widget _panel(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
      borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:C.paleGold,size:24),const SizedBox(width:9),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
          Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
        ]))]),const SizedBox(height:10),...children]));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Werkstatt · DIY & Projekte'),actions:[
      IconButton(tooltip:'Online-Recherche',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const OnlineResearchPage())),icon:const Icon(Icons.travel_explore))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.all(14),children:[
        Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(
          gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),borderRadius:BorderRadius.circular(18),
          border:Border.all(color:C.gold.withValues(alpha:.65))),
          child:Column(children:[
            const Icon(Icons.handyman_outlined,color:C.paleGold,size:36),const SizedBox(height:8),
            Text('Die kleine Ideenwerkstatt',textAlign:TextAlign.center,
              style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:24)),
            const SizedBox(height:5),
            Text('Kreative Projekte für zuhause – mit Dingen, die du vielleicht schon da hast.',
              textAlign:TextAlign.center,style:TextStyle(color:C.cream,fontSize:13,height:1.35))])),
        const SizedBox(height:14),
        _panel('Finde dein nächstes Projekt','Suche Ideen und Anleitungen im Internet.',Icons.search,[
          TextField(controller:query,textInputAction:TextInputAction.search,onSubmitted:(_)=>searchIdeas(),
            decoration:const InputDecoration(labelText:'Was möchtest du machen?',hintText:'z. B. Kräuterglas, Monddeko, Blüten pressen',prefixIcon:Icon(Icons.auto_awesome))),
          const SizedBox(height:10),
          SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy?null:()=>searchIdeas(),
            icon:busy?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.travel_explore),
            label:Text(busy?'Ideen werden gesucht…':'Ideen online suchen')))]),
        _panel('Ideen zum Stöbern','Ein Tipp startet direkt eine passende Online-Suche.',Icons.lightbulb_outline,[
          Wrap(spacing:7,runSpacing:7,children:ideas.map((idea)=>ActionChip(
            avatar:const Icon(Icons.auto_awesome,size:15),label:Text(idea),
            onPressed:busy?null:()=>searchIdeas(idea))).toList())]),
        if(error.isNotEmpty)Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(12),
          decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(12)),child:Text(error,style:TextStyle(color:C.cream))),
        if(results.isNotEmpty)...[
          Padding(padding:const EdgeInsets.only(bottom:8),child:Text('Gefundene Anleitungen & Ideen',
            style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21))),
          ...results.map((result)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(13),
            decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
              borderRadius:BorderRadius.circular(14),border:Border.all(color:C.gold.withValues(alpha:.38))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(result['title']??'',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
              if((result['snippet']??'').isNotEmpty)...[
                const SizedBox(height:5),Text(result['snippet']!,maxLines:5,overflow:TextOverflow.ellipsis,
                  style:TextStyle(color:C.cream,fontSize:12,height:1.4))],
              const SizedBox(height:7),Text(result['host']??Uri.tryParse(result['url']??'')?.host??'',style:TextStyle(color:C.blue,fontSize:10)),
              Align(alignment:Alignment.centerRight,child:TextButton.icon(
                onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>WebResearchReader(
                  title:result['title']??'DIY-Anleitung',url:result['url']??'',topic:'DIY & Projekte',snippet:result['snippet']??''))),
                icon:const Icon(Icons.open_in_new),label:const Text('Anleitung öffnen')))])))],
        _panel('Deine Projekte','Lege Ideen in deinem Grimoire ab und ergänze später eigene Notizen.',Icons.bookmark_outline,[
          Text('Gefundene Webseiten kannst du in der Leseseite im Quellenarchiv speichern. Eigene Projekte und Materiallisten kannst du anschließend in deiner Sammlung dokumentieren.',
            style:TextStyle(color:C.cream,fontSize:12,height:1.4))]),
        Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(12),
          border:Border.all(color:C.gold.withValues(alpha:.25))),
          child:Text('Hinweis: Online-Treffer stammen von externen Webseiten. Prüfe Anleitungen, Materialverträglichkeit und Sicherheit vor dem Nachmachen. Bei Ölen, Kerzen, Hitze, Werkzeugen und Pflanzen besonders auf Warnhinweise achten.',
            style:TextStyle(color:C.cream,fontSize:11,height:1.45))),
      ])));
}
