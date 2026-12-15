part of '../main.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState()=>_HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final search=TextEditingController();
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);search.dispose();super.dispose();}
  @override void didChangeAppLifecycleState(AppLifecycleState state){if(state==AppLifecycleState.resumed)CompendiumWidgetService.instance.refresh();}

  void openSearch()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LibraryPage(initialQuery:search.text.trim())));
  void open(Widget page)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page));

  Widget _sectionTitle(String title)=>Padding(
    padding:const EdgeInsets.fromLTRB(2,20,2,11),
    child:Row(children:[
      Expanded(child:Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23,shadows:C.headingGlow))),
      Text('✦  ❧  ✦',style:TextStyle(color:C.gold,fontSize:15)),
    ]),
  );

  Widget _chamber(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:const EdgeInsets.only(bottom:9),
    decoration:BoxDecoration(
      gradient:LinearGradient(begin:Alignment.centerLeft,end:Alignment.centerRight,
        colors:C.dark
          ? const [Color(0xFF101A2B),Color(0xFF07101D)]
          : const [Color(0xFFFFF0D5),Color(0xFFE9D2A9)]),
      borderRadius:BorderRadius.circular(13),
      border:Border.all(color:C.gold.withValues(alpha:.9),width:1.15),
      boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.22),blurRadius:7,offset:const Offset(0,2))],
    ),
    child:Theme(data:Theme.of(context).copyWith(
      dividerColor:Colors.transparent,
      splashColor:C.gold.withValues(alpha:.08),
      highlightColor:Colors.transparent),
      child:ExpansionTile(
        minTileHeight:70,
        leading:Container(width:42,height:42,decoration:BoxDecoration(
          gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
          borderRadius:BorderRadius.circular(9),
          border:Border.all(color:C.gold.withValues(alpha:.75))),
          child:Icon(icon,color:C.paleGold,size:22)),
        title:Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
        subtitle:Text(subtitle,style:TextStyle(color:C.cream,fontSize:11)),
        iconColor:C.gold,collapsedIconColor:C.gold,
        childrenPadding:const EdgeInsets.fromLTRB(13,0,13,9),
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

  String _tileAsset(String name)=>'assets/illustrations/home/tile_${name}_${C.dark?'dark':'light'}.jpg';

  @override Widget build(BuildContext context) {
    final headerAsset=C.dark?'assets/illustrations/header_dark.png':'assets/illustrations/header_light.png';
    final backgroundAsset=C.dark?'assets/illustrations/home/background_dark.jpg':'assets/illustrations/home/background_light.jpg';
    final footerAsset=C.dark?'assets/illustrations/home/footer_ornament_dark.jpg':'assets/illustrations/home/footer_ornament_light.jpg';
    return Stack(children:[
      Positioned.fill(child:Image.asset(backgroundAsset,fit:BoxFit.cover,repeat:ImageRepeat.repeat,
        opacity:AlwaysStoppedAnimation<double>(C.dark ? .16 : .22),
        errorBuilder:(context,error,stack)=>ColoredBox(color:C.black))),
      ListView(
        padding:const EdgeInsets.fromLTRB(12,8,12,112),
        children:[
          Container(
            margin:const EdgeInsets.only(bottom:3),
            padding:const EdgeInsets.all(2),
            decoration:BoxDecoration(
              borderRadius:BorderRadius.circular(19),
              gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
                colors:[C.paleGold,C.gold,C.blue.withValues(alpha:.62),C.gold]),
              boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.38),blurRadius:12,offset:const Offset(0,4))],
            ),
            child:ClipRRect(
              borderRadius:BorderRadius.circular(17),
              child:Column(mainAxisSize:MainAxisSize.min,children:[
                AspectRatio(
                  aspectRatio:4.7,
                  child:Image.asset(headerAsset,fit:BoxFit.cover,
                    errorBuilder:(context,error,stack)=>DecoratedBox(
                      decoration:BoxDecoration(gradient:LinearGradient(
                        begin:Alignment.topCenter,end:Alignment.bottomCenter,
                        colors:[C.nightTop,C.nightMiddle,C.nightBottom])),
                      child:Center(child:Text('Mein Grimoire',style:TextStyle(
                        color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:30))),
                    ),
                  ),
                ),
                Container(
                  height:136,width:double.infinity,
                  padding:const EdgeInsets.symmetric(horizontal:20,vertical:12),
                  decoration:BoxDecoration(
                    gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
                      colors:[C.nightTop,C.nightMiddle,C.nightBottom]),
                  ),
                  child:Row(children:[
                    const Icon(Icons.nightlight_round,color:Color(0xFFE7D09B),size:48),
                    const SizedBox(width:16),
                    Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,
                      crossAxisAlignment:CrossAxisAlignment.start,children:[
                        Text('Dein persönliches Wissensarchiv',
                          style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,
                            fontStyle:FontStyle.italic,fontSize:21,shadows:C.headingGlow)),
                        const SizedBox(height:4),
                        Text('Materialien · Überlieferungen · Bücher · eigene Notizen',
                          style:TextStyle(color:C.blue,fontSize:11)),
                      ])),
                    const Icon(Icons.auto_awesome,color:Color(0xFFD8B875),size:25),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height:12),
          const MoonPhaseCard(),
          const SizedBox(height:10),
          Container(
            decoration:BoxDecoration(
              color:C.dark?const Color(0xFF0C1726):const Color(0xFFFFF1D9),
              borderRadius:BorderRadius.circular(28),
              border:Border.all(color:C.gold,width:1.35),
              boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.12),blurRadius:9)],
            ),
            child:TextField(
              controller:search,textInputAction:TextInputAction.search,onSubmitted:(_)=>openSearch(),
              style:TextStyle(color:C.cream,fontFamily:'EB Garamond',fontSize:17),
              decoration:InputDecoration(
                filled:false,border:InputBorder.none,
                hintText:tr('home_search'),
                prefixIcon:Icon(Icons.search,color:C.paleGold,size:25),
                suffixIcon:IconButton(tooltip:tr('search_archive'),onPressed:openSearch,
                  icon:Icon(Icons.tune,color:C.paleGold,size:24)),
                contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:13),
              ),
            ),
          ),
          const SizedBox(height:10),
          SizedBox(width:double.infinity,child:OutlinedButton.icon(
            onPressed:()=>open(const LibraryPage()),
            icon:const Icon(Icons.menu_book),
            label:const Text('Meine eBooks öffnen'),
            style:OutlinedButton.styleFrom(
              foregroundColor:C.paleGold,
              side:BorderSide(color:C.gold.withValues(alpha:.8)),
              padding:const EdgeInsets.symmetric(vertical:13),
              backgroundColor:C.navy.withValues(alpha:.72),
              textStyle:const TextStyle(fontSize:15,fontWeight:FontWeight.w600),
            ),
          )),
          const SizedBox(height:14),
          GridView.count(
            crossAxisCount:3,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
            crossAxisSpacing:8,mainAxisSpacing:10,childAspectRatio:.88,
            children:[
              GrimoireTile(title:tr('tile_rituals'),imageAsset:_tileAsset('rituals'),fallbackImageAsset:'assets/illustrations/categories/rituals.png',icon:Icons.auto_awesome,onTap:()=>open(const CollectionPage(filter:'Ritual'))),
              GrimoireTile(title:tr('tile_materials'),imageAsset:_tileAsset('materials'),fallbackImageAsset:'assets/illustrations/categories/materials.png',icon:Icons.eco,onTap:()=>open(const MaterialLexiconPage())),
              GrimoireTile(title:'Rezepte & Öle',imageAsset:_tileAsset('recipes'),fallbackImageAsset:'assets/illustrations/categories/recipes.png',icon:Icons.local_florist,onTap:()=>open(const RecipePage())),
              GrimoireTile(title:'Werkstatt DIY & Projekte',imageAsset:_tileAsset('workshop'),fallbackImageAsset:'assets/illustrations/categories/workshop.png',icon:Icons.handyman,onTap:()=>open(const DiyWorkshopPage())),
              GrimoireTile(title:'Mein Inventar',imageAsset:_tileAsset('inventory'),fallbackImageAsset:'assets/illustrations/categories/inventory.png',icon:Icons.inventory_2,onTap:()=>open(const StockOverviewPage())),
              GrimoireTile(title:tr('tile_journal'),imageAsset:_tileAsset('journal'),fallbackImageAsset:'assets/illustrations/categories/journal.png',icon:Icons.edit_note,onTap:()=>open(const JournalPage())),
              GrimoireTile(title:'Mond & Kalender',imageAsset:_tileAsset('moon_calendar'),fallbackImageAsset:'assets/illustrations/categories/moon_calendar.png',icon:Icons.nightlight_round,onTap:()=>open(const FestivalPage())),
              GrimoireTile(title:'Meine Sammlung',imageAsset:_tileAsset('collection'),fallbackImageAsset:'assets/illustrations/categories/collection.png',icon:Icons.collections_bookmark,onTap:()=>open(const CollectionManagementPage())),
              GrimoireTile(title:'Zum physischen Grimoire',imageAsset:_tileAsset('physical_grimoire'),fallbackImageAsset:'assets/illustrations/categories/physical_grimoire.png',icon:Icons.menu_book,onTap:()=>open(const PhysicalGrimoirePage())),
            ],
          ),
          const SizedBox(height:14),
          _sectionTitle('Weitere Wissensräume'),
          _chamber('Wissen & Rituale','Wissenslandkarte, Quellenarchiv',Icons.auto_stories,[
            _link('Wissenslandkarte',Icons.hub,()=>open(const KnowledgeMapPage())),
            _link('Quellenarchiv',Icons.library_books,()=>open(const SourceArchivePage())),
          ]),
          _chamber('Natur & Beobachtungen','Beobachtungstagebuch, Bestand, Nachfüllliste',Icons.nature,[
            _link('Beobachtungstagebuch',Icons.nature_people,()=>open(const ObservationDiaryPage())),
            _link('Mein Inventar',Icons.inventory_2,()=>open(const StockOverviewPage())),
            _link('Nachfüllliste',Icons.shopping_basket,()=>open(const ReplenishmentPage())),
          ]),
          _chamber('Feste & Traditionen','Feste & Jahreskreis',Icons.nightlight_round,[
            _link('Mond & Kalender',Icons.dark_mode,()=>open(const FestivalPage())),
          ]),
          _chamber('Bibliothek & Recherche','eBooks, Quellen, Online-Recherche und Import',Icons.local_library,[
            _link('eBooks & Bibliothek öffnen',Icons.menu_book,()=>open(const LibraryPage())),
            _link('Online-Recherche',Icons.travel_explore,()=>open(const OnlineResearchPage())),
            _link('Video-Rezepte',Icons.video_library,()=>open(const MediaRecipePage())),
            _link('Import & Wiederherstellung',Icons.download,()=>open(const ImportPage())),
            _link('Einstellungen',Icons.settings,()=>open(const SettingsPage())),
          ]),
          const SizedBox(height:8),
          ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.asset(footerAsset,
            height:72,fit:BoxFit.cover,
            errorBuilder:(context,error,stack)=>const OrnamentalDivider())),
          const SizedBox(height:8),
          Center(child:Text(tr('home_footer'),textAlign:TextAlign.center,
            style:TextStyle(color:C.blue,fontSize:10,letterSpacing:.5))),
        ],
      ),
    ]);
  }
}
