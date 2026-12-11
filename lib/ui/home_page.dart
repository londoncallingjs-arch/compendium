part of '../main.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState()=>_HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final search=TextEditingController();
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);CompendiumWidgetService.instance.refresh();}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);search.dispose();super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed)CompendiumWidgetService.instance.refresh();}

  void openSearch()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CollectionPage(initialQuery:search.text.trim())));
  void open(Widget page)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page));

  Widget _sectionTitle(String title)=>Padding(padding:const EdgeInsets.fromLTRB(2,18,2,10),child:Row(children:[
    Expanded(child:Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:22,shadows:C.headingGlow))),
    const Text('✦  ❧  ✦',style:TextStyle(color:C.gold,fontSize:14)),
  ]));

  Widget _chamber(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:const EdgeInsets.only(bottom:10),
    decoration:BoxDecoration(color:C.panel.withValues(alpha:.92),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.48))),
    child:Theme(data:Theme.of(context).copyWith(dividerColor:Colors.transparent),
      child:ExpansionTile(
        leading:Container(width:40,height:40,decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(12),border:Border.all(color:C.gold.withValues(alpha:.45))),child:Icon(icon,color:C.paleGold,size:21)),
        title:Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
        subtitle:Text(subtitle,style:TextStyle(color:C.blue,fontSize:10)),
        iconColor:C.gold,collapsedIconColor:C.gold,
        childrenPadding:const EdgeInsets.fromLTRB(12,0,12,10),
        children:children,
      ),
    ),
  );

  Widget _link(String title,IconData icon,VoidCallback onTap)=>ListTile(
    dense:true,contentPadding:const EdgeInsets.symmetric(horizontal:5),
    leading:Icon(icon,color:C.gold,size:19),
    title:Text(title,style:TextStyle(color:C.cream,fontSize:14)),
    trailing:Icon(Icons.chevron_right,color:C.blue,size:19),
    onTap:onTap,
  );

  @override Widget build(BuildContext context)=>ListView(
    padding:const EdgeInsets.fromLTRB(14,12,14,24),
    children:[
      Container(
        height:232,
        clipBehavior:Clip.antiAlias,
        decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(23),
          gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.nightTop,C.nightMiddle,C.nightBottom]),
          border:Border.all(color:C.gold.withValues(alpha:.82),width:1.35),
          boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.10),blurRadius:20)],
        ),
        child:Stack(children:[
          Positioned.fill(child:CustomPaint(painter:NightGardenPainter())),
          Positioned(top:9,left:0,right:0,child:Center(child:Text('☾  ✦  ☽',style:TextStyle(color:C.paleGold,fontSize:20,letterSpacing:7)))),
          Positioned(top:38,left:10,right:10,child:Center(child:Text(tr('home_title'),textAlign:TextAlign.center,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:35)))),
          Positioned(top:84,left:0,right:0,child:Center(child:Text('❧  BOTANICA · ARCANA · NATURA  ❧',style:TextStyle(color:C.cream,fontSize:9,letterSpacing:1.5)))),
          Positioned(left:13,right:13,bottom:13,child:TextField(
            controller:search,textInputAction:TextInputAction.search,onSubmitted:(_)=>openSearch(),
            decoration:InputDecoration(filled:true,fillColor:C.panel.withValues(alpha:.96),hintText:tr('home_search'),prefixIcon:const Icon(Icons.search),suffixIcon:IconButton(tooltip:tr('search_archive'),onPressed:openSearch,icon:const Icon(Icons.tune))),
          )),
          Positioned(left:13,bottom:65,child:Text('✧',style:TextStyle(color:C.gold.withValues(alpha:.8),fontSize:18))),
          Positioned(right:13,bottom:65,child:Text('❀',style:TextStyle(color:C.gold.withValues(alpha:.8),fontSize:18))),
        ]),
      ),
      const SizedBox(height:14),
      const MoonPhaseCard(),
      _sectionTitle('Deine neun Hauptkammern'),
      GridView.count(
        crossAxisCount:3,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
        crossAxisSpacing:9,mainAxisSpacing:10,childAspectRatio:.82,
        children:[
          GrimoireTile(title:tr('tile_rituals'),icon:Icons.auto_awesome,onTap:()=>open(const CollectionPage(filter:'Ritual'))),
          GrimoireTile(title:tr('tile_materials'),icon:Icons.eco,onTap:()=>open(const MaterialLexiconPage())),
          GrimoireTile(title:tr('tile_recipes'),icon:Icons.local_florist_outlined,onTap:()=>open(const RecipePage())),
          GrimoireTile(title:tr('tile_workshop'),icon:Icons.handyman,onTap:()=>open(const CollectionPage(filter:'DIY / Projekt'))),
          GrimoireTile(title:'Mein Inventar',icon:Icons.inventory_2_outlined,onTap:()=>open(const StockOverviewPage())),
          GrimoireTile(title:tr('tile_journal'),icon:Icons.edit_note,onTap:()=>open(const JournalPage())),
          GrimoireTile(title:'Mond & Kalender',icon:Icons.nightlight_round,onTap:()=>open(const FestivalPage())),
          GrimoireTile(title:'Meine Sammlung',icon:Icons.collections_bookmark_outlined,onTap:()=>open(const CollectionManagementPage())),
          GrimoireTile(title:'Zum physischen Grimoire',icon:Icons.menu_book,onTap:()=>open(const PhysicalGrimoirePage())),
        ],
      ),
      const SizedBox(height:8),
      const OrnamentalDivider(),
      _sectionTitle('Weitere Grimoire-Kammern'),
      _chamber('Wissen & Recherche','Quellen, Zusammenhänge und neue Erkenntnisse',Icons.auto_stories,[
        _link('Wissenslandkarte',Icons.hub,()=>open(const KnowledgeMapPage())),
        _link('Quellenarchiv',Icons.library_books,()=>open(const SourceArchivePage())),
        _link('Online-Recherche',Icons.travel_explore,()=>open(const OnlineResearchPage())),
        _link('Bibliothek & Recherche',Icons.local_library_outlined,()=>open(const LibraryPage())),
      ]),
      _chamber('Natur & Aufzeichnungen','Beobachtungen und persönliche Chronik',Icons.nature_outlined,[
        _link('Beobachtungstagebuch',Icons.nature_people_outlined,()=>open(const ObservationDiaryPage())),
        _link('Magisches Journal',Icons.edit_note,()=>open(const JournalPage())),
      ]),
      _chamber('Werkstatt & Sammlung','Importe und besondere Sammlungen',Icons.inventory_2_outlined,[
        _link('Video-Rezepte',Icons.video_library_outlined,()=>open(const MediaRecipePage())),
        _link('Neuen Eintrag anlegen',Icons.add_circle_outline,()=>open(const EntryPage())),
        _link('Import & Wiederherstellung',Icons.download,()=>open(const ImportPage())),
        _link('Nachfüllliste',Icons.shopping_basket_outlined,()=>open(const ReplenishmentPage())),
      ]),
      const SizedBox(height:12),
      Center(child:Text(tr('home_footer'),textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:10,letterSpacing:.5))),
    ],
  );
}
