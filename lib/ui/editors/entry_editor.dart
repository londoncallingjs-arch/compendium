part of '../../main.dart';

class EntryPage extends StatefulWidget{
  final Map<String,Object?>? row; final String? initialKind; const EntryPage({super.key,this.row,this.initialKind});
  @override State<EntryPage> createState()=>_EntryPageState();
}
class _EntryPageState extends State<EntryPage>{
  bool _hasUnsavedChanges = false;
  bool _skipUnsavedGuard = false;
  void _markDirty() { if (!_hasUnsavedChanges) setState(() => _hasUnsavedChanges = true); }
  late final title=TextEditingController(text:widget.row?['title'] as String? ?? '');
  late final category=TextEditingController(text:widget.row?['category'] as String? ?? '');
  late final body=TextEditingController(text:widget.row?['body'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late final tags=TextEditingController(text:widget.row?['tags'] as String? ?? '');
  late final sources=TextEditingController(text:widget.row?['sources'] as String? ?? '');
  late final intention=TextEditingController(text:widget.row?['intention'] as String? ?? '');
  late final materials=TextEditingController(text:widget.row?['materials'] as String? ?? '');
  late final method=TextEditingController(text:widget.row?['method'] as String? ?? '');
  late final tradition=TextEditingController(text:widget.row?['tradition'] as String? ?? '');
  late final safety=TextEditingController(text:widget.row?['safety'] as String? ?? '');
  late final quantity=TextEditingController(text:widget.row?['quantity'] as String? ?? '');
  late final storageLocation=TextEditingController(text:widget.row?['storage_location'] as String? ?? '');
  late final reorderNote=TextEditingController(text:widget.row?['reorder_note'] as String? ?? '');
  late bool reorderNeeded=(widget.row?['reorder_needed'] as int? ?? 0)==1;
  late final related=TextEditingController(text:widget.row?['related'] as String? ?? '');
  late final botanicalName=TextEditingController(text:widget.row?['botanical_name'] as String? ?? '');
  late final habitat=TextEditingController(text:widget.row?['habitat'] as String? ?? '');
  late final partsUsed=TextEditingController(text:widget.row?['parts_used'] as String? ?? '');
  late final properties=TextEditingController(text:widget.row?['properties'] as String? ?? '');
  late final season=TextEditingController(text:widget.row?['season'] as String? ?? '');
  late final traditionalUses=TextEditingController(text:widget.row?['traditional_uses'] as String? ?? '');
  late final pairings=TextEditingController(text:widget.row?['pairings'] as String? ?? '');
  late final care=TextEditingController(text:widget.row?['care'] as String? ?? '');
  late final charging=TextEditingController(text:widget.row?['charging'] as String? ?? '');
  late final wearing=TextEditingController(text:widget.row?['wearing'] as String? ?? '');

  final ImagePicker imagePicker=ImagePicker();
  List<String> photoPaths=[];
  late final Set<String> originalPhotoPaths;
  final Set<String> newlyCreatedPhotoPaths={};
  bool saved=false;
  bool saving=false;
  List<int> linkedIds=[];
  bool linksLoaded=false;
  List<int> selectedSourceIds=[];
  late Future<void> sourcesLoadFuture;
  late String inventory=widget.row?['inventory'] as String? ?? 'Unbekannt';
  late String status=widget.row?['status'] as String? ?? 'Gesammelt';
  late final book=TextEditingController(text:widget.row?['book'] as String? ?? '');
  late final page=TextEditingController(text:widget.row?['page'] as String? ?? '');
  late String kind=widget.row?['kind'] as String? ?? widget.initialKind ?? 'Wissen';
  late bool favorite=(widget.row?['favorite'] as int? ?? 0)==1;
  late bool transferred=(widget.row?['transferred'] as int? ??0)==1;
  @override void initState(){super.initState();_loadLinkedEntries();_loadPhotos();originalPhotoPaths=Set<String>.from(photoPaths);sourcesLoadFuture=_loadLinkedSources();}
  Future<void> _loadLinkedSources()async{
    final id=widget.row?['id'] as int?;
    if(id==null)return;
    final rows=await SourceRepository.instance.sourcesForTarget('entry',id);
    if(mounted)setState(()=>selectedSourceIds=rows.map((r)=>r['id'] as int).toList());
  }
  Future<void> _chooseSources()async{
    final rows=await SourceRepository.instance.sources();
    if(!mounted)return;
    final selected=Set<int>.from(selectedSourceIds);
    final result=await showDialog<List<int>>(context:context,builder:(dialogContext){
      var query='';
      return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(
        title:Text(tr('assign_sources')),
        content:SizedBox(width:420,height:460,child:Column(children:[
          TextField(decoration:InputDecoration(prefixIcon:Icon(Icons.search),hintText:tr('search_sources')),onChanged:(v)=>setDialogState(()=>query=v.toLowerCase())),
          const SizedBox(height:8),
          Expanded(child:ListView(children:rows.where((r)=>query.isEmpty||['title','author','tradition','source_type'].any((k)=>((r[k] as String?)??'').toLowerCase().contains(query))).map((r){
            final id=r['id'] as int;
            return CheckboxListTile(value:selected.contains(id),title:Text(r['title'] as String),subtitle:Text([r['source_type'],r['author'],r['tradition']].where((v)=>v!=null&&v.toString().isNotEmpty).join(' · ')),onChanged:(v)=>setDialogState(()=>v==true?selected.add(id):selected.remove(id)));
          }).toList()))
        ])),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text(tr('cancel'))),FilledButton(onPressed:()=>Navigator.pop(dialogContext,selected.toList()),child:Text('Übernehmen (${selected.length})'))]
      ));
    });
    if(result!=null&&mounted){setState(()=>selectedSourceIds=result);_markDirty();}
  }
  void _loadPhotos(){final raw=widget.row?['photos'] as String?;if(raw==null||raw.isEmpty)return;try{final decoded=jsonDecode(raw);if(decoded is List)photoPaths=decoded.whereType<String>().toList();}catch(_){photoPaths=[];}}
  Future<void> _addPhotos() async {
    final copied=<String>[];
    try {
      final selected=await imagePicker.pickMultiImage(imageQuality:88,maxWidth:2200);
      if(selected.isEmpty)return;
      final root=await getApplicationDocumentsDirectory();
      final folder=Directory(p.join(root.path,'plant_photos'));
      if(!await folder.exists())await folder.create(recursive:true);
      for(var i=0;i<selected.length;i++){
        final ext=p.extension(selected[i].path).isEmpty?'.jpg':p.extension(selected[i].path);
        final target=p.join(folder.path,'photo_'+DateTime.now().microsecondsSinceEpoch.toString()+'_'+i.toString()+ext);
        final copiedPath=(await File(selected[i].path).copy(target)).path;
        copied.add(copiedPath);
        newlyCreatedPhotoPaths.add(copiedPath);
      }
      if(!mounted){
        for(final path in copied){try{final file=File(path);if(await file.exists())await file.delete();}catch(_){}}
        return;
      }
      setState(()=>photoPaths.addAll(copied));_markDirty();
    } catch(e) {
      if(mounted){
        if(copied.isNotEmpty){
          setState(()=>photoPaths.addAll(copied.where((path)=>!photoPaths.contains(path))));
          _markDirty();
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Bilder konnten nicht vollständig hinzugefügt werden: '+e.toString())));
      }
    }
  }
  Future<void> _removePhoto(String path) async {if(mounted){setState(()=>photoPaths.remove(path));_markDirty();}}
  Widget _photoSection()=>section('Bilder & Beobachtungen','Eigene Fotos dauerhaft im lokalen Archiv speichern',Icons.photo_library_outlined,[
    if(photoPaths.isNotEmpty)Wrap(spacing:9,runSpacing:9,children:photoPaths.map((path)=>Stack(children:[
      ClipRRect(borderRadius:BorderRadius.circular(12),child:Image.file(File(path),width:104,height:104,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(width:104,height:104,color:C.panel,child:Icon(Icons.broken_image,color:C.muted)))),
      Positioned(right:2,top:2,child:InkWell(onTap:()=>_removePhoto(path),child:Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:Colors.black87,shape:BoxShape.circle),child:const Icon(Icons.close,color:Colors.white,size:15))))
    ])).toList()),
    OutlinedButton.icon(onPressed:_addPhotos,icon:const Icon(Icons.add_photo_alternate_outlined),label:Text(photoPaths.isEmpty?'Fotos hinzufügen':'Weitere Fotos hinzufügen')),
    Text(photoPaths.length.toString()+' Foto(s) gespeichert',style:TextStyle(color:C.blue,fontSize:11)),
  ]);
  Future<void> _loadLinkedEntries() async {
    final id=widget.row?['id'] as int?;
    if(id==null){linksLoaded=true;return;}
    final rows=await EntryRepository.instance.linksFor(id);
    if(mounted)setState(()=>linkedIds=rows.map((e)=>e['id'] as int).toList());
    linksLoaded=true;
  }
  @override void dispose(){
    for(final c in [title,category,body,notes,tags,sources,intention,materials,method,tradition,safety,quantity,storageLocation,related,botanicalName,habitat,partsUsed,properties,season,traditionalUses,pairings,care,charging,wearing,book,page]){c.dispose();}
    if(!saved){for(final path in newlyCreatedPhotoPaths){try{final file=File(path);if(file.existsSync())file.deleteSync();}catch(_){}}}
    super.dispose();
  }
  String _categoryLabel(String group,String key){
    final g=group.toLowerCase();
    final plant=g.contains('pflanzen')||g.contains('kräuter')||g.contains('gewürze')||g.contains('blüten')||g.contains('wurzeln')||g.contains('rinden')||g.contains('harze')||g.contains('moose')||g.contains('pilze')||g.contains('bäume');
    final stone=g.contains('stein')||g.contains('kristall')||g.contains('mineral');
    final candle=g.contains('kerzen')||g.contains('wachs');
    final animal=g.contains('insekten')||g.contains('spinnen')||g.contains('spinnweben')||g.contains('federn')||g.contains('knochen')||g.contains('fell')||g.contains('krallen')||g.contains('schuppen');
    final bodyMaterial=g.contains('körper')||g.contains('blut')||g.contains('speichel')||g.contains('urin')||g.contains('haare')||g.contains('nägel');
    final water=g.contains('wasser');
    final oil=g.contains('öle');
    final salt=g.contains('salze');
    final incense=g.contains('räucher');
    final jar=g.contains('spelljars');
    if(key=='name'){
      if(plant)return 'Pflanzenname / Gewürz / verwendete Sorte';
      if(stone)return 'Stein-, Kristall- oder Mineralname';
      if(candle)return 'Kerzenart / Wachsart / Farbton';
      if(animal)return 'Tierart / Fundstück / genaue Bezeichnung';
      if(bodyMaterial)return 'Art der Substanz / genaue Bezeichnung';
      if(water)return 'Wasserart / traditionelle Bezeichnung';
      if(oil)return 'Öltyp / Trägeröl';
      if(salt)return 'Salzart / Mineral- oder Kräuterbestandteil';
      if(incense)return 'Räucherstoff / Harz / Pflanzenart';
      if(jar)return 'Name / Art des Zauberglases';
      return 'Bezeichnung / genauer Typ';
    }
    if(key=='origin'){
      if(plant)return 'Herkunft / Lebensraum / Anbauort';
      if(stone)return 'Fundort / geologische Herkunft';
      if(animal)return 'Fundort / Fundumstände';
      if(bodyMaterial)return 'Persönlicher Bezug / Herkunft (privat)';
      if(water)return 'Herkunft / Sammelort / Sammelzeit';
      if(g.contains('friedhof')||g.contains('erde'))return 'Herkunft / Fundort';
      return 'Herkunft / Vorkommen / Fundort';
    }
    if(key=='parts'){
      if(plant)return 'Verwendeter Pflanzenteil / Bestandteile';
      if(stone)return 'Zusammensetzung / Mineralbestandteile';
      if(candle)return 'Wachs, Docht und weitere Bestandteile';
      if(bodyMaterial)return 'Material / persönliche Zuordnung / Bestandteile';
      if(jar)return 'Glas, Inhalt und einzelne Bestandteile';
      if(oil||salt||incense)return 'Zutaten / Bestandteile / Mischungsverhältnis';
      if(water)return 'Wasserbasis / Zusätze';
      return 'Bestandteile / Material / Beschaffenheit';
    }
    if(key=='properties'){
      if(plant)return 'Aussehen, Duft, Aroma und überlieferte Zuordnungen';
      if(stone)return 'Farbe, Struktur und überlieferte Zuordnungen';
      if(candle)return 'Farbe, Symbolik und traditionelle Zuordnungen';
      if(animal)return 'Merkmale, Symbolik und überlieferte Zuordnungen';
      if(bodyMaterial)return 'Magische Bedeutung, Symbolik und überlieferte Zuordnungen';
      if(water)return 'Art, Eigenschaften und symbolische Bedeutung';
      if(oil||salt||incense)return 'Duft, Beschaffenheit, Zweck und traditionelle Zuordnungen';
      if(jar)return 'Symbolik, Zweck und Bedeutung der Bestandteile';
      return 'Merkmale / Eigenschaften / überlieferte Zuordnungen';
    }
    if(key=='season'){
      if(plant)return 'Saison / Ernte- und Sammelzeit';
      if(stone||animal)return 'Fundbedingungen / besondere Zeitpunkte';
      if(candle)return 'Traditionelle Anlässe / passende Themen';
      if(water)return 'Sammelzeit / Mondphase / Wetterereignis';
      return 'Jahreszeit / Zeitpunkt / besondere Anlässe';
    }
    if(key=='materials'){
      if(plant)return 'Kombinationen / zugeordnete Pflanzen und Elemente';
      if(stone)return 'Kombinationen / zugeordnete Elemente';
      if(candle)return 'Kombinationen mit anderen Farben / Materialien';
      if(jar)return 'Zutatenliste mit Mengen und Bedeutung';
      if(oil)return 'Ölzutaten, Trägeröl und Mengenverhältnisse';
      if(salt)return 'Salze, Kräuter und Mischungsverhältnisse';
      if(incense)return 'Harze, Kräuter, Hölzer und Mischungsverhältnisse';
      if(water)return 'Wasser, Zusätze und Mengen';
      if(bodyMaterial)return 'Verbundene Materialien / symbolische Zuordnungen';
      return 'Zutaten / Bestandteile / Kombinationen / Mengen';
    }
    if(key=='method'){
      if(plant)return 'Sammeln / Trocknen / Aufbewahren / Verwendung';
      if(stone)return 'Verwendung / Pflege / Reinigung / Aufbewahrung';
      if(candle)return 'Herstellung / Vorbereitung / Einsatz / Verwendung';
      if(jar)return 'Herstellung / Befüllen / Verschließen / Aktivierung (Schichtaufbau optional)';
      if(oil)return 'Herstellung / Ansatz / Ziehzeit / Filtern / Aufbewahrung';
      if(salt)return 'Herstellung / Mischen / Trocknen / Aufbewahrung';
      if(incense)return 'Herstellung / Trocknung / Mischung / Anwendung';
      if(water)return 'Sammlung / Herstellung / Zeitpunkt / Aufbewahrung';
      if(animal)return 'Fund sichern / Aufbewahrung / symbolische Verwendung';
      if(bodyMaterial)return 'Überlieferte Verwendung / persönliche Zuordnung';
      return 'Verwendung / Zubereitung / Anwendung / Aufbewahrung';
    }
    return '';
  }
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(
    padding:const EdgeInsets.only(top:12),
    child:TextField(
      controller:c,minLines:lines,maxLines:lines==1?2:lines,
      onChanged:(_){
        if(identical(c,title))setState((){});
        _markDirty();
      },
      decoration:InputDecoration(labelText:label),
    ),
  );
  List<Map<String,String>> _materialIdeas(){
    final name=title.text.trim().toLowerCase();
    final group=category.text.trim().toLowerCase();
    List<Map<String,String>> ideas(List<List<String>> rows)=>rows.map((r)=>{
      'title':r[0],'purpose':r[1],'materials':r[2],'steps':r[3],'safety':r[4],
    }).toList();
    // Hazardous or uncertain materials are handled before broad category matches.
    if((name.contains('gift')||name.contains('pestizid')||name.contains('insektizid'))&&
       (name.contains('insekt')||group.contains('insekten')||group.contains('spinnen'))){
      return ideas([
        ['Fund-Dokumentation ohne Berührung','Herkunft und Fundumstände festhalten, ohne den möglicherweise kontaminierten Körper zu bearbeiten.','Kamera aus sicherem Abstand, Notiz, verschließbarer Abstand zum Fundbereich.','Nicht anfassen, nicht umfüllen und nicht in ein Bastelglas geben. Fundort, Datum und vermutete Ursache notieren. Bei möglicher Giftbelastung lokale Hinweise zur sicheren Entsorgung einholen.','Durch Gift oder Pestizide getötete Insekten können Rückstände tragen. Nicht sammeln, trocknen, pressen, aufbewahren oder für Schmuck und Rituale verwenden. Kinder und Haustiere fernhalten.'],
        ['Grimoire-Eintrag als Illustration','Ein ästhetischer Eintrag über das Tier, ohne den belasteten Fund zu verwenden.','Eigene Zeichnung oder Foto aus sicherer Quelle, Papier, Stifte.','Tier anhand einer verlässlichen Quelle recherchieren. Eine Illustration anfertigen und Fundumstände sowie Unsicherheiten dokumentieren.','Keine Probe des möglicherweise vergifteten Tieres verwenden. Artbestimmung nicht allein aus einer unscharfen Abbildung ableiten.'],
      ]);
    }
    if(name.contains('nagel')||name.contains('nägel')||group.contains('nägel')||group.contains('metallfund')){
      return ideas([
        ['Versiegelter Fund-Schaukasten','Ein historisches oder ungewöhnliches Metallfundstück dokumentieren und ausstellen.','Schattenbox mit Abstandshalter, säurefreies Etikett, Foto des Fundorts.','Fundstück nicht unnötig reinigen. Herkunft, Datum und Zustand notieren. Nur wenn sicher handhabbar, in einer geschlossenen Vitrine befestigen.','Rostige Nägel und sogenannte Sargnägel sind scharf und können verunreinigt sein. Nicht mit bloßen Händen anfassen, nicht für Schmuck, Körperkontakt oder offene Spelljars verwenden. Bei unklarer Herkunft lieber nur fotografisch dokumentieren.'],
        ['Symbolische Eisen-Wissenskarte','Historische, regionale und persönliche Bedeutungen von Eisen getrennt erfassen.','Karteikarte, Stift, Quellenverzeichnis, Foto oder Zeichnung.','Bezeichnung und Fundkontext notieren. Historische Belege recherchieren und persönliche Symbolik separat markieren.','Nicht behaupten, dass ein Fundstück Schutz oder Wirkung garantiert. Das Original muss nicht angefasst werden.'],
        ['Eisen-Symbol als Papieramulett','Ein sicheres, dekoratives Symbol für Standhaftigkeit oder Abgrenzung gestalten.','Karton, Bleistift, antikgoldene Stifte, Band.','Nagelform zeichnen oder prägen, eine persönliche Bedeutung festlegen und auf der Rückseite dokumentieren.','Nur die Zeichnung verwenden, keinen rostigen oder scharfkantigen Originalnagel in ein tragbares Amulett einarbeiten.'],
      ]);
    }
    if(name.contains('glasscherb')||name.contains('glassplit')||name.contains('bruchglas')||group.contains('glasscherb')){
      return ideas([
        ['Glasscherben-Fundkarte','Ein Fundstück visuell dokumentieren, ohne es zu berühren oder zu bearbeiten.','Kamera, Maßstab neben dem Fund (nicht direkt daran), Notizkarte.','Aus sicherem Abstand fotografieren. Fundort und sichtbare Farbe/Form notieren. Wenn nötig, fachgerechte Beseitigung veranlassen.','Scherben niemals mit bloßen Händen sammeln, schneiden, schleifen oder in ein Spelljar füllen. Verletzungsgefahr; unbekanntes Glas kann zusätzlich belastet sein.'],
        ['Meer- oder Glasfund als Illustration','Die Farben und Formen des Fundes als märchenhafte Zeichnung ins Grimoire übertragen.','Papier, Aquarell- oder Buntstifte, Foto als Vorlage.','Kontur und Farbe vom Foto übertragen. Fundort, Datum und mögliche Herkunft ergänzen.','Nur die Zeichnung nutzen. Keine echten scharfen Scherben als Bastelmaterial verwenden.'],
        ['Sicheres Mosaik mit Bastelglas','Ein Mosaik im Stil des Fundes gestalten, aber mit dafür hergestelltem Bastelmaterial.','Abgerundete Mosaiksteine oder Glasnuggets aus dem Bastelhandel, geeigneter Untergrund, Bastelkleber.','Farbmuster planen. Vorgefertigte glatte Mosaiksteine nach Herstellerangabe aufkleben und vollständig aushärten lassen.','Keine Fund-Scherben verwenden und Glas nicht selbst brechen oder schleifen. Schutz- und Herstellerhinweise des Bastelmaterials beachten.'],
      ]);
    }
    if(name.contains('muschel')||name.contains('schnecke')||group.contains('tierische naturfunde')){
      return ideas([
        ['Muschel-Anhänger oder Kette','Ein persönliches Erinnerungsstück an Meer, Reise oder Fundort.','Leere, saubere und intakte Muschel, passende Schmuckfassung, Kette.','Muschel auf Risse und Kanten prüfen. Eine passende Fassung ohne Bohren wählen und sicher befestigen.','Nicht an lebenden Tieren sammeln. Keine geschützten Arten oder besetzten Schalen verwenden.'],
        ['Meer-Spelljar','Ein symbolisches Erinnerungsgefäß für Ruhe, Wandel oder Verbundenheit mit dem Meer.','Trockenes Glas, kleine leere Muschel, blaues Papier, Etikett.','Persönliche Intention notieren, Papier und Muschel in das Glas legen, verschließen und beschriften.','Nur trockenes, sauberes Material nutzen. Symbolik ist persönlich und keine nachgewiesene Wirkung.'],
        ['Muschel-Windspiel','Dekoration, die Luftbewegung hörbar macht und an die Küste erinnert.','Leere Muscheln mit vorhandenen Öffnungen, Schnur, Treibholz.','Muscheln nach Größe sortieren und mit Schnüren an einem Holzstück befestigen. Aufhängung prüfen.','Kanten und Bruchstellen prüfen; außerhalb der Reichweite kleiner Kinder aufhängen.'],
        ['Küsten-Erinnerungsrahmen','Ein Naturfund-Archiv mit Fundort, Datum und persönlicher Erinnerung.','Schattenbox, säurefreies Papier, Etikett, Muschel.','Muschel trocken arrangieren, Fundort und Datum ergänzen und in einem tiefen Rahmen befestigen.','Nur legal gesammelte, leere Schalen verwenden.'],
      ]);
    }
    if(group.contains('insekten')||group.contains('spinnen')||name.contains('insekt')||name.contains('spinne')||name.contains('käfer')||name.contains('schmetterling')){
      return ideas([
        ['Natürlich gefundener Insekten-Schaukasten','Ein bereits natürlich verendetes, unbeschädigtes Fundtier als Naturkundestück dokumentieren.','Geschlossene Schau- oder Präparatebox, Etikett, Lupe.','Nur ein eindeutig natürlich verendetes, trockenes und unverdächtiges Fundtier berücksichtigen. Herkunft und Datum dokumentieren. Bei Unsicherheit nur fotografieren.','Keine lebenden Tiere töten oder aus Nestern entnehmen. Unbekannte, parasitierte, feuchte oder möglicherweise chemisch belastete Tiere nicht berühren oder aufbewahren. Schutzstatus prüfen.'],
        ['Insekten-Wissenskarte','Merkmale, Lebensraum und ökologische Rolle festhalten.','Karteikarte, Lupe, eigene Zeichnung oder Foto.','Körpermerkmale und Fundort notieren. Artbestimmung mit seriöser Bestimmungshilfe prüfen und Unsicherheit kennzeichnen.','Keine Art allein anhand einer Farbe bestimmen. Fundtiere nicht unnötig bewegen.'],
        ['Flügel- und Musterstudie als Zeichnung','Die faszinierenden Formen und Muster für ein Grimoire-Motiv nutzen.','Papier, Zeichenstifte, Foto oder wissenschaftliche Abbildung.','Flügel- oder Körpermuster abzeichnen und wissenschaftlichen Namen sowie Fundkontext ergänzen.','Die Illustration ist die sichere Alternative, wenn Herkunft, Schutzstatus oder Belastung unklar sind.'],
      ]);
    }
    if(group.contains('federn')||group.contains('knochen')||group.contains('fell')||group.contains('krallen')||group.contains('schuppen')||name.contains('feder')||name.contains('knochen')){
      return ideas([
        ['Naturfund-Schaukasten','Ein rechtlich zulässiges Fundstück dokumentieren und präsentieren.','Schattenbox, säurefreies Papier, Etikett, Fundortnotiz.','Herkunft und rechtliche Zulässigkeit zuerst klären. Nur saubere, sichere Fundstücke verwenden und beschriften.','Viele Federn und Tierkörperteile unterliegen Schutzregeln. Bei unbekannter Art oder Herkunft nicht aufbewahren oder bearbeiten. Hygiene beachten.'],
        ['Grimoire-Fundkarte','Herkunft, Merkmale und kulturelle Bedeutungen illustriert festhalten.','Karteikarte, Stift, Lupe, Foto oder Skizze.','Fundstück zeichnen oder fotografieren. Fundort, Datum und sichere Merkmale notieren. Überlieferungen separat kennzeichnen.','Symbolik ersetzt keine Artbestimmung oder Prüfung des Schutzstatus.'],
      ]);
    }
    if(group.contains('stein')||group.contains('mineral')||group.contains('kristall')||name.contains('stein')||name.contains('kristall')||name.contains('amethyst')||name.contains('quarz')||name.contains('turmalin')){
      return ideas([
        ['Mineral-Amulett','Ein tragbares Erinnerungsstück und persönlicher Bedeutungsanker.','Glatter, sicher bestimmter Stein, Drahtfassung oder Beutel, Kette oder Band.','Stein auf Risse und scharfe Kanten prüfen. Ohne Schleifen in eine passende Fassung setzen.','Mineral unbekannter Zusammensetzung nicht schleifen, erhitzen, befeuchten oder als Elixier verwenden.'],
        ['Kristall-Wissenskarte','Fund, Eigenschaften und überlieferte Symbolik übersichtlich festhalten.','Karteikarte, Foto, Lupe, Stift.','Farbe, Glanz, Struktur und Fundort notieren. Bestimmung mit verlässlicher Quelle abgleichen. Symbolik separat kennzeichnen.','Optische Merkmale reichen nicht immer zur Bestimmung. Keine Heilwirkung als medizinische Tatsache darstellen.'],
        ['Mineral-Schattenbox','Eine kleine Sammlung geordnet und beschriftet ausstellen.','Schattenbox, Halter, Etiketten, säurefreies Papier.','Steine nach Fundort, Farbe oder Mineralgruppe ordnen und mit Namen sowie Herkunft versehen.','Staubige oder faserige Mineralien nicht offen präsentieren; bei Verdacht auf Asbestminerale nicht berühren und fachkundig klären lassen.'],
      ]);
    }
    if(group.contains('holz')||group.contains('rinde')||group.contains('zweig')||name.contains('holz')||name.contains('rinde')||name.contains('treibholz')||name.contains('zapfen')){
      return ideas([
        ['Wald-Wissenskarte','Holzart, Fundort, Maserung und traditionelle Bedeutungen dokumentieren.','Holzstück oder Foto, Lupe, Karteikarte, Stift.','Nur bereits abgefallenes und erlaubtes Material wählen. Maserung, Geruch ohne direktes Einatmen, Fundort und Datum notieren.','Kein lebendes Holz oder Rinde beschädigen. Unbekanntes, schimmelndes oder chemisch behandeltes Holz nicht in Innenräumen nutzen.'],
        ['Treibholz-Dekoration','Ein natürliches Fundstück als kleines Küsten- oder Waldobjekt gestalten.','Trockenes, sauberes Treibholz, stabile Schnur, Aufhängung.','Holz auf Stabilität und Schädlingsbefall prüfen. Nur trocken und sauber als Deko arrangieren.','Kein Holz mit Ölfilm, Chemikalien, Schimmel oder unbekannter Verunreinigung verwenden.'],
        ['Jahreskreis-Holzanhänger','Ein dekorativer Anhänger mit einer selbst gewählten saisonalen Bedeutung.','Kleine glatte Holzscheibe aus legaler Quelle, Stifte, Band.','Symbol und Datum auf eine fertige Holzscheibe zeichnen und beschriften.','Nicht selbst mit ungeeigneten Werkzeugen sägen oder bohren; Staub vermeiden.'],
      ]);
    }
    if(group.contains('glas')||group.contains('gefäß')||group.contains('flasche')||name.contains('glas')||name.contains('flasche')){
      return ideas([
        ['Grimoire-Spelljar','Ein persönliches Symbolgefäß für eine selbst gewählte Intention.','Sauberes, trockenes Glas mit Deckel, Papier, Etikett und sicheres trockenes Füllmaterial.','Intention aufschreiben, trockene Bestandteile dekorativ einlegen, verschließen und Datum notieren.','Keine unbekannten, giftigen, scharfkantigen oder feuchten Stoffe einschließen. Nicht für Lebensmittel verwenden, wenn Bastelmaterial enthalten ist.'],
        ['Mini-Apothekerglas','Ein beschriftetes Sammlungsgefäß für klar bestimmtes, ungefährliches Trockenmaterial.','Glas mit Deckel, Etikett, Stift.','Glas reinigen und vollständig trocknen. Material eindeutig beschriften und Inhalt sowie Datum notieren.','Keine Giftstoffe, Pestizide, unbekannten Pulver oder gefährlichen Fundstücke einfüllen.'],
      ]);
    }
    if(group.contains('nagel')||group.contains('metall')||group.contains('draht')||group.contains('eisen')||name.contains('metall')||name.contains('eisen')){
      return ideas([
        ['Metallfund-Dokumentation','Form, Altershinweise und Fundkontext sicher archivieren.','Foto, Karteikarte, Maßstab, Fundortnotiz.','Fundstück fotografieren, ohne es unnötig zu bewegen. Materialzustand und Fundumstände notieren.','Scharfe, rostige oder unbekannt beschichtete Metalle nicht mit bloßen Händen bearbeiten. Nicht für Körperkontakt oder offene Gefäße nutzen.'],
        ['Eisen-Symbolkarte','Eine persönliche Symbolik mit einem gezeichneten Metallmotiv ausdrücken.','Karton, Stifte, antikgoldene Farbe.','Motiv zeichnen und persönliche Bedeutung sowie recherchierte Überlieferung getrennt notieren.','Nur eine Zeichnung verwenden, kein scharfes oder korrodiertes Originalstück.'],
      ]);
    }
    if(group.contains('pflanzen')||group.contains('kräuter')||group.contains('blüten')||group.contains('wurzeln')||group.contains('gewürze')||group.contains('pilze')||group.contains('moose')||group.contains('harze')||name.contains('lavendel')||name.contains('rose')||name.contains('kraut')||name.contains('blüte')){
      return ideas([
        ['Botanisches Spelljar','Ein persönliches Symbolglas für eine selbst gewählte Intention.','Trockenes Glas, vollständig getrocknetes und sicher bestimmtes Pflanzenmaterial, Papieretikett.','Intention notieren. Nur vollständig trockenes Material einfüllen. Glas verschließen und Inhalt sowie Datum beschriften.','Keine unbekannten Pflanzen, Pilze oder giftigen Pflanzenteile verwenden. Nicht zum Verzehr oder zur Behandlung. Feuchtigkeit und Schimmel vermeiden.'],
        ['Pflanzen-Lesezeichen','Pflanzenmaterial bewahren und botanische Beobachtungen im Grimoire markieren.','Karton, gepresste vollständig trockene Pflanzenteile, säurefreier Kleber.','Pflanzenteile pressen und vollständig trocknen. Auf Karton arrangieren, beschriften und schützen.','Nur sicher bestimmte, erlaubte und ungiftige Pflanzen verwenden.'],
        ['Botanische Jahreszeiten-Tafel','Sammelzeit, Blüte, Fundort und persönliche Zuordnung illustriert archivieren.','Papier, eigene Fotos oder Zeichnungen, Stifte, Quellenangaben.','Pflanze sicher bestimmen. Blattform, Blüte, Saison und Lebensraum dokumentieren. Überlieferte Bedeutungen und Fakten trennen.','Keine geschützten Pflanzen sammeln. Unbekannte Pflanzen nicht berühren, probieren oder für Anwendungen verwenden.'],
        ['Duft- und Materialkarte','Duft, Haptik und Aufbewahrung eines Materials dokumentieren, ohne eine medizinische Wirkung zu behaupten.','Karteikarte, verschließbare Probe nur bei sicherem Material, Etikett.','Material beschreiben, Herkunft und Datum notieren und trocken lagern.','Ätherische Öle und konzentrierte Stoffe nicht eigenständig herstellen oder einnehmen. Allergien und Reizungen beachten.'],
      ]);
    }
    if(group.contains('kerzen')||group.contains('wachs')||name.contains('wachs')||name.contains('kerze')){
      return ideas([
        ['Symbolkerze dekorieren','Eine Kerze mit persönlichem Symbol und Anlass gestalten.','Fertige Kerze, geeignete Kerzenstifte oder Dekor nur nach Herstellerfreigabe.','Kerze im unangezündeten Zustand dekorieren und vollständig trocknen lassen.','Dekor darf nicht in die Flamme oder den Brennbereich geraten. Kerze nie unbeaufsichtigt brennen lassen.'],
        ['Wachs-Siegelanhänger','Ein dekoratives Siegel für Briefe und Grimoire-Seiten gestalten.','Siegelwachs, Stempel, hitzebeständige Unterlage.','Wachs nach Herstelleranleitung schmelzen und Siegel prägen.','Verbrennungs- und Brandgefahr. Nur mit geeigneter Unterlage und Aufsicht arbeiten.'],
      ]);
    }
    if(group.contains('salz')||group.contains('erde')||group.contains('sand')||group.contains('ton')||name.contains('salz')||name.contains('erde')||name.contains('sand')||name.contains('ton')){
      return ideas([
        ['Elemente-Sammelkarte','Farbe, Struktur, Herkunft und persönliche Zuordnung eines Erdmaterials dokumentieren.','Karteikarte, Foto, Stift, Herkunftsnotiz.','Material fotografieren und Eigenschaften beschreiben. Herkunft, Datum und mögliche Belastungen notieren.','Unbekannte Erde, Staub oder Sand nicht einatmen, probieren oder offen in Innenräumen verwenden.'],
        ['Versiegelte Farbstudie','Eine dekorative Farbprobe als Teil einer Naturmaterial-Sammlung gestalten.','Papier, sichere Bastelfarbe oder gekaufte Pigmente, Pinsel.','Farbton mit geeigneter Bastelfarbe nachbilden und die natürliche Vorlage fotografisch dokumentieren.','Unbekannte Erden, Salze oder Pulver nicht vermahlen oder als Pigment verwenden.'],
      ]);
    }
    return ideas([
      ['Material-Wissenskarte','Eigenschaften, Herkunft, Verwendung und persönliche Symbolik festhalten.','Karteikarte, Stift, Foto oder Skizze.','Material fotografieren. Herkunft, Beschaffenheit und sichere Handhabung notieren. Praktische Nutzung und symbolische Bedeutung getrennt dokumentieren.','Material erst nach sicherer Bestimmung bearbeiten oder anwenden.'],
      ['Persönliches Symbolglas','Ein dekoratives Glas als Erinnerung an eine selbst gewählte Absicht.','Trockenes Glas, kleines Stück des Materials, Etikett.','Persönliche Intention notieren. Nur trockenes, sauberes und sicheres Material einlegen. Glas beschriften und verschließen.','Keine unbekannten, giftigen, feuchten, scharfkantigen oder verderblichen Stoffe einschließen.'],
      ['Grimoire-Materialtafel','Eine illustrierte Übersicht über Aussehen, Herkunft und Bedeutung erstellen.','Papier, Stifte, Foto, Quellen- und Fundnotizen.','Material zeichnen oder fotografieren. Namen, Herkunft, Eigenschaften und belegte Traditionen eintragen.','Unbekannte Materialien nicht anfassen oder bearbeiten.'],
    ]);
  }
  Future<void> _turnIdeaIntoProject(Map<String,String> idea)async{
    final row=<String,Object?>{
      'title':idea['title']??'Materialprojekt',
      'description':idea['purpose']??'',
      'category':'Naturmaterialien',
      'materials':idea['materials']??'',
      'tools':'',
      'steps':idea['steps']??'',
      'duration':'',
      'difficulty':'Einfach',
      'safety':idea['safety']??'',
      'variants':'',
      'notes':'Aus Materialeintrag „${title.text.trim()}“ übernommen.',
      'status':'Idee',
    };
    final saved=await showModalBottomSheet<bool>(context:context,isScrollControlled:true,backgroundColor:C.panel,
      shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(22))),
      builder:(_)=>DiyProjectEditor(row:row));
    if(saved==true&&mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('DIY-Idee in deiner Werkstatt gespeichert.')));
  }
  Widget _materialOverview()=>Container(
    margin:const EdgeInsets.only(bottom:14),
    padding:const EdgeInsets.all(16),
    decoration:BoxDecoration(
      gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.cardStart,C.cardEnd]),
      borderRadius:BorderRadius.circular(18),
      border:Border.all(color:C.gold.withValues(alpha:.72)),
      boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.10),blurRadius:15)],
    ),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Icon(Icons.auto_awesome_mosaic,color:C.paleGold,size:24),
        const SizedBox(width:9),
        Expanded(child:Text('MATERIAL-LEHRTAFEL',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18))),
        Icon(Icons.zoom_in,color:C.gold,size:20),
      ]),
      const SizedBox(height:8),
      Text(title.text.trim().isEmpty?'Dein Material':title.text.trim(),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:29,height:1.08,shadows:C.headingGlow)),
      if(category.text.trim().isNotEmpty)Padding(padding:const EdgeInsets.only(top:4),child:Text(category.text.trim(),style:TextStyle(color:C.blue,fontSize:12))),
      const SizedBox(height:12),
      GestureDetector(
        onTap:()=>showDialog<void>(context:context,barrierColor:Colors.black.withValues(alpha:.94),
          builder:(dialogContext)=>Dialog(
            backgroundColor:const Color(0xFF17191D),
            insetPadding:const EdgeInsets.all(12),
            child:SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[
              Padding(padding:const EdgeInsets.fromLTRB(16,14,8,6),child:Row(children:[
                Expanded(child:Text(title.text.trim().isEmpty?'Dein Material':title.text.trim(),
                  style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:22,fontStyle:FontStyle.italic))),
                IconButton(onPressed:()=>Navigator.pop(dialogContext),icon:Icon(Icons.close,color:C.paleGold)),
              ])),
              Flexible(child:InteractiveViewer(minScale:1,maxScale:4,child:AspectRatio(
                aspectRatio:3/4,child:CustomPaint(painter:_BotanicalPlatePainter(
                  title:title.text.trim(),category:category.text.trim()),child:const SizedBox.expand())))),
              const Padding(padding:EdgeInsets.all(12),child:Text('Zum Vergrößern auseinanderziehen',
                style:TextStyle(color:Color(0xFF9AABC0),fontSize:12))),
            ])),
          )),
        child:ClipRRect(borderRadius:BorderRadius.circular(12),child:SizedBox(
          width:double.infinity,height:270,
          child:CustomPaint(painter:_BotanicalPlatePainter(
            title:title.text.trim(),category:category.text.trim()),
            child:const SizedBox.expand()),
        )),
      ),
      const SizedBox(height:7),
      Text('SCHEMATISCHE GRUPPEN-LEHRTAFEL',style:TextStyle(
        color:C.gold,fontSize:9,letterSpacing:1.2,fontWeight:FontWeight.w700)),
      Text('Diese Darstellung ordnet das Material seiner Gruppe zu. Eine sichere Art- oder Fundbestimmung ist damit nicht möglich.',
        style:TextStyle(color:C.blue,fontSize:10,height:1.35)),
      const Divider(height:22),
      _materialInfoRow('ZWECK & VERWENDUNG',traditionalUses.text.isNotEmpty?traditionalUses.text:intention.text,'Traditionelle oder praktische Nutzung hier dokumentieren; keine Heilwirkung unterstellen.'),
      _materialInfoRow('MERKMALE & EIGENSCHAFTEN',properties.text,'Aussehen, Beschaffenheit, Duft oder mineralogische Merkmale.'),
      _materialInfoRow('KOMBINATIONEN & VERTRÄGLICHKEIT',pairings.text.isNotEmpty?pairings.text:materials.text,'Geeignete Kombinationen, mögliche Konflikte und getrennte Aufbewahrung dokumentieren.'),
      _materialInfoRow('REINIGUNG & PFLEGE',care.text,'Materialgerecht reinigen und lagern; empfindliche Oberflächen beachten.'),
      _materialInfoRow('SYMBOLISCHES ENTLADEN & AUFLADEN',charging.text,'Nur wenn es zur Materialtradition passt; nicht wissenschaftlich belegt.'),
      _materialInfoRow('TRAGEN & ANWENDEN',wearing.text,'Geeignete und sichere Verwendung dokumentieren.'),
      _materialInfoRow('VERKNÜPFTE MATERIALIEN',related.text,'Andere Einträge, die mit diesem Material zusammenhängen.'),
      if(safety.text.trim().isNotEmpty)_materialInfoRow('SICHERHEIT',safety.text,''),
      Text('Hinweis: Symbolische Bedeutungen und Aufladepraktiken sind traditionsabhängig und nicht wissenschaftlich nachgewiesen. Materialpflege und Sicherheitsangaben werden davon getrennt.',style:TextStyle(color:C.blue,fontSize:10,height:1.35)),
    ]),
  );

  Widget _materialInfoRow(String label,String value,String emptyHint)=>Padding(
    padding:const EdgeInsets.only(bottom:10),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label,style:TextStyle(color:C.gold,fontSize:10,letterSpacing:1,fontWeight:FontWeight.w700)),
      const SizedBox(height:3),
      Text(value.trim().isEmpty?emptyHint:value.trim(),style:TextStyle(color:value.trim().isEmpty?C.muted:C.cream,fontSize:12,height:1.4)),
    ]),
  );

  Widget section(String title,String subtitle,IconData icon,List<Widget> children,{bool expanded=false})=>Container(
    margin:const EdgeInsets.only(bottom:13),
    decoration:BoxDecoration(
      borderRadius:BorderRadius.circular(18),
      gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[C.cardStart,C.cardEnd]),
      border:Border.all(color:C.gold.withValues(alpha:.62),width:.9),
      boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.24),blurRadius:10,offset:const Offset(0,3))]),
    child:ClipRRect(
      borderRadius:BorderRadius.circular(17),
      child:Stack(children:[
        Positioned(right:-12,top:-17,child:Icon(Icons.auto_awesome,color:C.gold.withValues(alpha:.10),size:94)),
        Theme(data:Theme.of(context).copyWith(dividerColor:Colors.transparent),
          child:ExpansionTile(
            initiallyExpanded:expanded,
            tilePadding:const EdgeInsets.fromLTRB(15,8,14,8),
            childrenPadding:const EdgeInsets.fromLTRB(16,0,16,17),
            leading:Container(
              width:43,height:43,
              decoration:BoxDecoration(
                shape:BoxShape.circle,
                gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.navy,C.cardDeep]),
                border:Border.all(color:C.gold.withValues(alpha:.68)),
                boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.10),blurRadius:8)]),
              child:Icon(icon,color:C.paleGold,size:21),
            ),
            title:Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),
            subtitle:Padding(padding:const EdgeInsets.only(top:3),child:Text(subtitle,style:TextStyle(color:C.blue,fontSize:11,height:1.25))),
            iconColor:C.gold,collapsedIconColor:C.gold,
            children:children,
          )),
      ]),
    ),
  );
  @override Widget build(BuildContext context)=>UnsavedChangesGuard(hasUnsavedChanges:_hasUnsavedChanges&&!_skipUnsavedGuard,child:Scaffold(
    appBar:AppBar(title:Text(widget.row==null?tr('new_entry'):tr('edit_entry'))),
    body:ListView(padding:EdgeInsets.fromLTRB(15,14,15,28),children:[
      if(kind=='Material'&&MaterialProfiles.entries[title.text.trim()]!=null)
        BotanicalTeachingPlate(title:title.text.trim(),profile:MaterialProfiles.entries[title.text.trim()]!,imagePaths:photoPaths),
      if(kind=='Material'&&MaterialProfiles.entries[title.text.trim()]==null)_materialOverview(),
      Container(padding:EdgeInsets.all(16),margin:const EdgeInsets.only(bottom:15),
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
          gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
          border:Border.all(color:C.gold.withValues(alpha:.7))),
        child:Row(children:[
          Icon(Icons.menu_book,color:C.paleGold,size:30),SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(tr('entry_grimoire'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),
            Text(tr('entry_intro'),
              style:TextStyle(color:C.blue,fontSize:12)),
          ])),
        ])),
      if(kind=='Material')
        Container(
          margin:const EdgeInsets.only(bottom:14),
          padding:const EdgeInsets.fromLTRB(16,14,16,14),
          decoration:BoxDecoration(
            borderRadius:BorderRadius.circular(18),
            gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
              colors:[C.gradientStart,C.cardDeep]),
            border:Border.all(color:C.gold.withValues(alpha:.75)),
            boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.10),blurRadius:18,spreadRadius:1)],
          ),
          child:Row(children:[
            Container(width:54,height:54,
              decoration:BoxDecoration(color:C.gold.withValues(alpha:.12),shape:BoxShape.circle,
                border:Border.all(color:C.gold.withValues(alpha:.55))),
              child:Icon(Icons.spa_outlined,color:C.paleGold,size:29)),
            const SizedBox(width:13),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('MATERIAL IM GRIMOIRE',style:TextStyle(color:C.blue,fontSize:10,letterSpacing:1.5,fontWeight:FontWeight.w600)),
              const SizedBox(height:3),
              Text(title.text.trim().isEmpty?'Neues Material':title.text.trim(),
                maxLines:2,overflow:TextOverflow.ellipsis,
                style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,
                  shadows:C.headingGlow,fontSize:25,fontWeight:FontWeight.w600)),
              if(category.text.trim().isNotEmpty)Text(category.text.trim(),
                maxLines:2,overflow:TextOverflow.ellipsis,
                style:TextStyle(color:C.cream,fontSize:11)),
            ])),
          ]),
        ),

      section('Grunddaten','Was möchtest du archivieren?',Icons.auto_awesome,[
        DropdownButtonFormField<String>(initialValue:kind,decoration:InputDecoration(labelText:tr('entry_type')),
          items:kinds.map((k)=>DropdownMenuItem(value:k,child:Text(k))).toList(),onChanged:(v){setState(()=>kind=v??kind);_markDirty();}),
        field(title,'Titel *'),
        if(kind=='Material') ...[
          DropdownButtonFormField<String>(isExpanded:true,initialValue:materialGroups.contains(category.text)?category.text:null,
            decoration:InputDecoration(labelText:tr('material_group')),
            selectedItemBuilder:(context)=>materialGroups.map((v)=>Align(alignment:Alignment.centerLeft,child:Text(v,maxLines:1,overflow:TextOverflow.ellipsis))).toList(),
            items:materialGroups.map((v)=>DropdownMenuItem(value:v,child:Text(v,maxLines:1,overflow:TextOverflow.ellipsis))).toList(),
            onChanged:(v){setState(()=>category.text=v??category.text);_markDirty();}),
          field(category,'Eigene Kategorie / genauer Typ'),
        ] else field(category,'Kategorie / Unterkategorie'),
        field(intention,kind=='Material'?'Wofür ist es gedacht? / Zweck und Verwendung':'Absicht / Thema'),
        if(kind=='Material') ...[
          field(botanicalName,_categoryLabel(category.text,'name')),
          field(habitat,_categoryLabel(category.text,'origin')),
          field(partsUsed,_categoryLabel(category.text,'parts')),
          field(properties,_categoryLabel(category.text,'properties'),lines:3),
          field(season,_categoryLabel(category.text,'season')),
        ],
      ],expanded:true),
      if(kind=='Material')
        section('Was kannst du damit machen?','DIY, Rituale und kreative Verwendungen passend zu diesem Material',Icons.auto_awesome,[
          Text('Die Vorschläge sind Ideen zur Gestaltung und persönlichen Symbolik. Überlieferte Bedeutungen können je nach Region und Tradition variieren.',style:TextStyle(color:C.blue,fontSize:12,height:1.4)),
          const SizedBox(height:8),
          ..._materialIdeas().map((idea)=>Container(
            margin:const EdgeInsets.only(bottom:9),
            padding:const EdgeInsets.all(12),
            decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(13),
              border:Border.all(color:C.gold.withValues(alpha:.35))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(idea['title']??'',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18)),
              const SizedBox(height:4),
              Text(idea['purpose']??'',style:TextStyle(color:C.cream,fontSize:12,height:1.35)),
              const SizedBox(height:6),
              Text('Materialien: ${idea['materials']}',style:TextStyle(color:C.blue,fontSize:11,height:1.3)),
              const SizedBox(height:7),
              ExpansionTile(
                tilePadding:EdgeInsets.zero,
                childrenPadding:EdgeInsets.only(bottom:8),
                title:Text('Anleitung & Sicherheit',style:TextStyle(color:C.paleGold,fontSize:12)),
                children:[
                  Align(alignment:Alignment.centerLeft,child:Text('So geht’s: ${idea['steps']}',style:TextStyle(color:C.cream,fontSize:11,height:1.4))),
                  const SizedBox(height:6),
                  Align(alignment:Alignment.centerLeft,child:Text('Achtung: ${idea['safety']}',style:TextStyle(color:C.blue,fontSize:11,height:1.4))),
                ],
              ),
              SizedBox(width:double.infinity,child:OutlinedButton.icon(
                onPressed:()=>_turnIdeaIntoProject(idea),
                icon:const Icon(Icons.add_task),
                label:const Text('Als DIY-Projekt übernehmen'),
              )),
            ]),
          )),
        ]),
      if(kind=='Material')_photoSection(),
      if(widget.row!=null)
        section('Quellen & Überlieferungen','Belege und Fundstellen, die zu diesem Eintrag gehören',Icons.library_books,[
          FutureBuilder<List<Map<String,Object?>>>(future:SourceRepository.instance.sourcesForTarget('entry',widget.row!['id'] as int),builder:(context,snapshot){
            final linked=snapshot.data??[];
            if(linked.isEmpty)return Text(tr('no_sources_assigned'),style:TextStyle(color:C.blue,fontSize:12));
            return Column(children:linked.map((source)=>ListTile(
              contentPadding:EdgeInsets.zero,
              leading:Icon(Icons.menu_book,color:C.paleGold),
              title:Text(source['title'] as String,style:TextStyle(color:C.paleGold)),
              subtitle:Text([source['source_type'],source['author'],source['year'],source['locator']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · '),maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),
              trailing:Icon(Icons.open_in_new,color:C.muted,size:17),
              onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>SourceEditorPage(row:source)));if(mounted)setState((){});},
            )).toList());
          }),
          OutlinedButton.icon(onPressed:_chooseSources,icon:const Icon(Icons.add_link),label:Text('Quellen zuordnen (${selectedSourceIds.length})'))
        ]),
      if(widget.row!=null)
        section('Intelligente Wissensanreicherung','Sieben spezialisierte Rechercheprofile finden Quellen und speichern belegte Aussagen direkt am Eintrag.',Icons.auto_awesome,[
          Text('Die Recherche unterscheidet wissenschaftliche Fakten, historische Belege und traditionelle Überlieferungen. Jeder Fund bleibt zunächst ungeprüft.',style:TextStyle(color:C.blue,fontSize:12,height:1.4)),
          const SizedBox(height:8),
          SizedBox(width:double.infinity,child:FilledButton.tonalIcon(
            onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>KnowledgeEnrichmentPage(
              entryId:widget.row!['id'] as int,
              entryTitle:title.text.trim(),
              category:category.text.trim(),
            ))).then((_){if(mounted)setState((){});}),
            icon:const Icon(Icons.travel_explore),
            label:const Text('Wissen recherchieren & Quellen verknüpfen'),
          )),
        ]),
      if(kind=='Material')
        section('Verwendung & Mischungen','Der praktische Teil: wofür du es nutzen kannst und was dazu passt',Icons.spa_outlined,[
          field(traditionalUses,'Wofür kann ich es verwenden? Praktisch, dekorativ, kulinarisch, zum Räuchern oder symbolisch …',lines:5),
          field(pairings,_categoryLabel(category.text,'materials')+' · Was passt zusammen? Was sollte nicht gemischt werden?',lines:5),
        ]),
      if(kind=='Material')
        section('Pflege, Reinigung & Anwendung','Materialgerechte Hinweise statt pauschaler Regeln',Icons.auto_awesome,[ 
          field(care,'Wie reinigen, pflegen und aufbewahren?',lines:4),
          field(charging,'Aufladen / Entladen: Welche traditionellen Methoden sind geeignet – und welche schaden dem Material?',lines:4),
          field(wearing,'Tragen, Körperkontakt und Anwendung: Was ist geeignet, was muss ich beachten?',lines:4),
          field(safety,'Sicherheit: Giftigkeit, Rauch, Hautkontakt, Haustiere, Kinder und rechtliche Hinweise',lines:4),
        ]),
      section('Wissen & Überlieferung','Bedeutung, Herkunft und praktische Anwendung',Icons.local_florist,[
        field(body,'Magische Bedeutung / Symbolik / wofür es steht',lines:5),
        field(materials,_categoryLabel(category.text,'materials'),lines:4),
        field(method,_categoryLabel(category.text,'method'),lines:5),
        field(tradition,'Überlieferungen / Brauchtum / Traditionen / Herkunft',lines:4),
        if(kind!='Material')field(safety,'Umgang / Hygiene / Aufbewahrung / Haltbarkeit / rechtliche Hinweise (falls relevant)',lines:3),
      ]),
      if(kind=='Material'&&widget.row!=null)
        section('Verbrauchshistorie','Dokumentiere, wann und wie viel du verwendest',Icons.history,[
          OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>MaterialUsagePage(entryId:widget.row!['id'] as int,title:title.text))),icon:const Icon(Icons.history),label:Text(tr('usage_history_action'))),
        ]),
      section('Mein Bestand','Was ist vorhanden und wo liegt es?',Icons.inventory_2_outlined,[
        field(quantity,'Vorhandene Menge (z. B. 2 Gläser, ca. 50 g, 3 Stück)'),
        field(storageLocation,'Aufbewahrungsort'),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(tr('restock_action')),subtitle:Text(tr('restock_help')),value:reorderNeeded,onChanged:(v){setState(()=>reorderNeeded=v);_markDirty();}),
        if(reorderNeeded)field(reorderNote,'Was und wie viel soll nachgefüllt werden?'),
        DropdownButtonFormField<String>(initialValue:inventory,decoration:InputDecoration(labelText:tr('material_stock')),
          items:inventoryStates.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
          onChanged:(v){setState(()=>inventory=v??inventory);_markDirty();}),
        DropdownButtonFormField<String>(initialValue:status,decoration:InputDecoration(labelText:tr('edit_status')),
          items:entryStatuses.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
          onChanged:(v){setState(()=>status=v??status);_markDirty();}),
      ]),
      if(kind=='Material'&&widget.row!=null)
        section('In welchen Rezepten kommt es vor?','Verknüpfte Rezepte aus deiner Rezeptverwaltung',Icons.menu_book,[
          FutureBuilder<List<Map<String,Object?>>>(future:EntryRepository.instance.recipesUsingEntry(widget.row!['id'] as int),builder:(context,snapshot){
            if(snapshot.connectionState==ConnectionState.waiting)return const LinearProgressIndicator();
            final recipes=snapshot.data??[];
            if(recipes.isEmpty)return Text('Dieser Eintrag ist noch keiner Rezeptur zugeordnet.',style:TextStyle(color:C.blue,fontSize:12));
            return Column(children:recipes.map((recipe)=>ListTile(
              contentPadding:EdgeInsets.zero,
              leading:Icon(Icons.auto_awesome,color:C.paleGold),
              title:Text(recipe['title'] as String,style:TextStyle(color:C.paleGold)),
              subtitle:Text('${recipe['recipe_type']} · ${(recipe['purpose'] as String? ?? '').trim()}',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),
              trailing:Icon(Icons.edit_outlined,color:C.muted,size:18),
              onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeEditorPage(row:recipe)));if(mounted)setState((){});},
            )).toList());
          })
        ]),
      section('Wissensnetz','Verbinde diesen Eintrag mit anderen Archiv-Einträgen',Icons.hub,[
        FutureBuilder<List<Map<String,Object?>>>(
          future: EntryRepository.instance.all(),
          builder:(context,snapshot){
            if(!snapshot.hasData)return const LinearProgressIndicator();
            final candidates=snapshot.data!.where((e)=>e['id']!=widget.row?['id']).toList();
            return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              OutlinedButton.icon(
                onPressed:()async{
                  final chosen=await showDialog<List<int>>(context:context,builder:(ctx){
                    final temp=Set<int>.from(linkedIds);
                    return StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
                      backgroundColor:C.panel,
                      title:Text(tr('connect_entries'),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic)),
                      content:SizedBox(width:double.maxFinite,height:360,child:candidates.isEmpty
                        ?Center(child:Text(tr('create_more_entries')))
                        :ListView(children:candidates.map((e){
                          final id=e['id'] as int;
                          return CheckboxListTile(
                            value:temp.contains(id),activeColor:C.gold,
                            title:Text(e['title'] as String,style:TextStyle(color:C.cream)),
                            subtitle:Text('${e['kind']} · ${e['category']??''}',style:TextStyle(color:C.blue,fontSize:11)),
                            onChanged:(v)=>setDialog(()=>v==true?temp.add(id):temp.remove(id)));
                        }).toList())),
                      actions:[
                        TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(tr('cancel'))),
                        FilledButton(onPressed:()=>Navigator.pop(ctx,temp.toList()),child:const Text('Übernehmen'))
                      ]));
                  });
                  if(chosen!=null){setState(()=>linkedIds=chosen);_markDirty();}
                },
                icon:const Icon(Icons.add_link),label:Text('Verknüpfungen auswählen (${linkedIds.length})')),
              if(linkedIds.isNotEmpty)Wrap(spacing:6,runSpacing:4,children:linkedIds.map((id){
                final match=candidates.where((e)=>e['id']==id).toList();
                if(match.isEmpty)return const SizedBox.shrink();
                return Chip(label:Text(match.first['title'] as String),
                  onDeleted:(){setState(()=>linkedIds.remove(id));_markDirty();});
              }).toList()),
              if(linkedIds.isEmpty)Padding(padding:EdgeInsets.only(top:8),child:Text(tr('no_links'),style:TextStyle(color:C.blue,fontSize:12)))
            ]);
          }),
      ]),
      section('Persönliche Notizen','Quellen und dein eigenes Wissen',Icons.auto_stories,[
        field(related,'Weitere Verweise / Stichwörter'),
        field(notes,'Eigene Notizen / persönliche Bedeutung',lines:4),
        field(tags,'Tags (mit Komma trennen)'),
        field(sources,'Quellen / Links',lines:3),
      ]),
      section('Dein physisches Grimoire','Markiere, was du bereits übertragen hast',Icons.bookmark_added_outlined,[
        SwitchListTile(title:Text(tr('favorite')),value:favorite,onChanged:(v){setState(()=>favorite=v);_markDirty();}),
        SwitchListTile(title:Text(tr('transfer_grimoire')),value:transferred,onChanged:(v){setState(()=>transferred=v);_markDirty();}),
        if(transferred)...[field(book,'Welches Buch?'),field(page,'Seite')],
      ]),
      const SizedBox(height:4),
      FilledButton.icon(onPressed:saving?null:_save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:Text(saving?'Wird gespeichert ...':tr('save_entry'))),
    ])));
  Future<void> _save()async{
    if(saving)return;
    if(title.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel eingeben.')));return;}
    setState(()=>saving=true);
    try{
      if(widget.row!=null&&!linksLoaded)await _loadLinkedEntries();
      await sourcesLoadFuture;
      if(!mounted)return;
      await EntryRepository.instance.saveEntryWithLinks({'title':title.text.trim(),'kind':kind,'category':category.text,'body':body.text,'notes':notes.text,'tags':tags.text,'sources':sources.text,'intention':intention.text,'materials':materials.text,'method':method.text,'tradition':tradition.text,'safety':safety.text,'quantity':quantity.text,'storage_location':storageLocation.text,'reorder_needed':reorderNeeded?1:0,'reorder_note':reorderNote.text,'related':related.text,'botanical_name':botanicalName.text,'habitat':habitat.text,'parts_used':partsUsed.text,'properties':properties.text,'season':season.text,'traditional_uses':traditionalUses.text,'pairings':pairings.text,'care':care.text,'charging':charging.text,'wearing':wearing.text,'photos':jsonEncode(photoPaths),'inventory':inventory,'status':transferred?'Ins Grimoire übertragen':status,'favorite':favorite?1:0,'transferred':transferred?1:0,'book':book.text,'page':page.text},id:widget.row?['id'] as int?,linkedEntryIds:linkedIds,sourceIds:selectedSourceIds);
      saved=true;
      _hasUnsavedChanges=false;
      await PhotoRepository.instance.deleteUnusedPhotos(jsonEncode(removedPhotoPaths({...originalPhotoPaths,...newlyCreatedPhotoPaths},photoPaths)));
      if(mounted){setState(()=>_skipUnsavedGuard=true);WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted)Navigator.pop(context);});}
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Eintrag konnte nicht vollständig gespeichert werden: $e')));
    }finally{
      if(mounted)setState(()=>saving=false);
    }
  }
}
