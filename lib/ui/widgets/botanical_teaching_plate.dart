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
        color:C.panel,
        borderRadius:BorderRadius.circular(17),
        border:Border.all(color:C.gold.withValues(alpha:0.72)),
        boxShadow:[BoxShadow(color:C.gold.withValues(alpha:0.08),blurRadius:16)],
      ),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
          Icon(_plateHeading.contains('BOTANISCHE')?Icons.local_florist_outlined:_plateHeading.contains('MINERAL')?Icons.diamond:Icons.nature_outlined,color:C.paleGold,size:25),
          const SizedBox(width:9),
          Expanded(child:Text(_plateHeading,style:TextStyle(color:C.paleGold,fontFamily:C.bodyFont,fontWeight:FontWeight.w700,fontSize:14,letterSpacing:1.0))),
          Text('✧  ✧',style:TextStyle(color:C.gold)),
        ]),
        const SizedBox(height:10),
        Container(
          width:double.infinity,
          padding:const EdgeInsets.fromLTRB(14,12,14,13),
          decoration:BoxDecoration(
            color:C.cardDeep,
            borderRadius:BorderRadius.circular(12),
            border:Border.all(color:C.gold,width:1.3),
            boxShadow:[BoxShadow(color:C.gold.withValues(alpha:0.13),blurRadius:10)],
          ),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('DAS IST DAS MATERIAL',style:TextStyle(
              color:C.gold,fontSize:11,fontWeight:FontWeight.w800,letterSpacing:1.6)),
            const SizedBox(height:5),
            Text(displayTitle,softWrap:true,
              style:TextStyle(color:C.cream,fontFamily:C.bodyFont,
                fontWeight:FontWeight.w600,fontSize:22,height:1.22)),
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
          decoration:BoxDecoration(color:C.cardDeep,borderRadius:BorderRadius.circular(10),border:Border.all(color:C.gold.withValues(alpha:0.45))),
          child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
            const Icon(Icons.warning_amber_rounded,color:Color(0xFFE5B86B),size:19),
            const SizedBox(width:8),
            Expanded(child:Text(safety,style:TextStyle(color:C.cream,fontSize:12,height:1.35))),
          ]),
        ),
        const SizedBox(height:10),
        Text('QUELLEN ZUR PRÜFUNG',style:TextStyle(color:C.paleGold,fontFamily:C.bodyFont,fontWeight:FontWeight.w700,fontSize:13,letterSpacing:0.8)),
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
    padding:const EdgeInsets.only(bottom:14),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:TextStyle(color:C.gold,fontSize:10,letterSpacing:1.0,fontWeight:FontWeight.w700,height:1.3)),
      const SizedBox(height:4),
      Text(value,style:TextStyle(color:C.cream,fontSize:13,height:1.5)),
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




class CategoryTeachingPlateArtwork extends StatefulWidget {
  final String title;
  final String scientificName;
  final String kind;
  final List<String> imagePaths;
  const CategoryTeachingPlateArtwork({super.key,required this.title,required this.scientificName,required this.kind,this.imagePaths=const []});

  @override
  State<CategoryTeachingPlateArtwork> createState()=>_CategoryTeachingPlateArtworkState();
}

class _CategoryTeachingPlateArtworkState extends State<CategoryTeachingPlateArtwork> {
  late Future<List<Map<String,String>>> _images;

  @override
  void initState(){
    super.initState();
    _images=_loadInternetImages();
  }

  Future<List<Map<String,String>>> _commonsSearch(String query) async {
    final uri=Uri.https('commons.wikimedia.org','/w/api.php',{
      'action':'query','generator':'search','gsrsearch':query,
      'gsrnamespace':'6','gsrlimit':'8','prop':'imageinfo',
      'iiprop':'url|extmetadata','iiurlwidth':'1400',
      'format':'json','origin':'*',
    });
    final response=await http.get(uri,headers:{'Accept':'application/json','User-Agent':'COMPENDIUM/1.0 (botanical reference app)'})
      .timeout(const Duration(seconds:15));
    if(response.statusCode!=200) return [];
    final data=jsonDecode(response.body);
    final pages=(data is Map && data['query'] is Map)?(data['query']['pages'] as Map?):null;
    if(pages==null)return [];
    final found=<Map<String,String>>[];
    for(final raw in pages.values){
      if(raw is! Map)continue;
      final info=(raw['imageinfo'] is List && (raw['imageinfo'] as List).isNotEmpty)?(raw['imageinfo'] as List).first:null;
      if(info is! Map)continue;
      final thumb=info['thumburl']?.toString()??info['url']?.toString()??'';
      final meta=info['extmetadata'] is Map?info['extmetadata'] as Map:{};
      String metaValue(String key)=>meta[key] is Map?(meta[key]['value']?.toString()??''):'';
      final artist=metaValue('Artist').replaceAll(RegExp(r'<[^>]*>'),' ').trim();
      final license=metaValue('LicenseShortName').trim();
      final page=raw['title']?.toString()??'Wikimedia Commons';
      if(thumb.startsWith('https://')){
        found.add({'url':thumb,'title':page,'artist':artist,'license':license,
          'page':'https://commons.wikimedia.org/wiki/${Uri.encodeComponent(page.replaceAll(' ','_'))}'});
      }
    }
    return found;
  }

  Future<List<Map<String,String>>> _loadInternetImages() async {
    final subject=widget.scientificName.trim().isNotEmpty?widget.scientificName:widget.title;
    final botanical=widget.kind.toLowerCase().contains('botanische');
    final queries=botanical
      ? ['"$subject" botanical watercolor illustration','"$subject" botanical illustration watercolor','"$subject" plant flowers photograph']
      : ['"$subject" botanical watercolor illustration','"$subject" nature photograph','"$subject" specimen photograph'];
    for(final query in queries){
      try{
        final results=await _commonsSearch(query);
        if(results.isNotEmpty)return results;
      }catch(_){}
    }
    return [];
  }

  @override
  Widget build(BuildContext context)=>Container(
    width:double.infinity,
    padding:const EdgeInsets.all(10),
    decoration:BoxDecoration(color:C.panel,border:Border.all(color:C.gold.withValues(alpha:0.62),width:0.8),borderRadius:BorderRadius.circular(12)),
    child:FutureBuilder<List<Map<String,String>>>(
      future:_images,
      builder:(context,snapshot){
        final images=snapshot.data??const <Map<String,String>>[];
        if(snapshot.connectionState==ConnectionState.waiting){
          return SizedBox(height:260,child:Center(child:CircularProgressIndicator(color:C.gold,strokeWidth:2)));
        }
        if(images.isEmpty){
          return SizedBox(height:220,child:Center(child:Text('Keine passende Internetabbildung gefunden. Bitte später erneut versuchen.',textAlign:TextAlign.center,style:TextStyle(color:C.muted,fontFamily:C.bodyFont,fontSize:13))));
        }
        return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          SizedBox(height:300,child:PageView.builder(
            itemCount:images.length,
            itemBuilder:(context,index){
              final item=images[index];
              return Padding(padding:const EdgeInsets.all(4),child:ClipRRect(
                borderRadius:BorderRadius.circular(8),
                child:Image.network(item['url']!,fit:BoxFit.contain,
                  errorBuilder:(_,__,___)=>Center(child:Text('Abbildung nicht ladbar',style:TextStyle(color:C.muted)))),
              ));
            },
          )),
          const SizedBox(height:8),
          Text('BOTANISCHE INTERNETABBILDUNGEN · WIKIMEDIA COMMONS',
            textAlign:TextAlign.center,style:TextStyle(color:C.paleGold,fontSize:9,letterSpacing:0.7)),
          const SizedBox(height:5),
          ...images.take(3).map((item)=>Padding(
            padding:const EdgeInsets.only(top:3),
            child:Text('${item['title']} · ${(item['artist']??'').isEmpty?'Urheberangabe nicht verfügbar':item['artist']} · ${(item['license']??'').isEmpty?'Lizenzangabe prüfen':item['license']}',
              maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.muted,fontSize:9)),
          )),
        ]);
      },
    ),
  );
}
