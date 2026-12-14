part of '../main.dart';

class Shell extends StatefulWidget { const Shell({super.key}); @override State<Shell> createState()=>_ShellState(); }
class _ShellState extends State<Shell> {
  int tab=0;
  StreamSubscription<Uri?>? _widgetClicks;

  @override void initState(){
    super.initState();
    final pending=compendiumPendingWidgetRoute.value;
    if(pending!=null){
      WidgetsBinding.instance.addPostFrameCallback((_){
        final uri=Uri.tryParse(pending);
        if(uri!=null)_handleWidgetRoute(uri);
      });
    }
    _widgetClicks=HomeWidget.widgetClicked.listen((uri){
      if(uri!=null)_handleWidgetRoute(uri);
    });
  }

  void _handleWidgetRoute(Uri uri){
    if(!mounted)return;
    switch(uri.host.toLowerCase()){
      case 'journal':
        setState(()=>tab=3);
        break;
      case 'rituals':
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'Ritual')));
        break;
      case 'materials':
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const MaterialLexiconPage()));
        break;
      case 'recipes':
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const RecipePage()));
        break;
      case 'workshop':
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const DiyWorkshopPage()));
        break;
      case 'inventory':
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const StockOverviewPage()));
        break;
      case 'moon':
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const FestivalPage()));
        break;
      case 'collection':
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionManagementPage()));
        break;
      case 'physical':
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const PhysicalGrimoirePage()));
        break;
      default:
        setState(()=>tab=0);
    }
  }

  @override void dispose(){_widgetClicks?.cancel();super.dispose();}

  @override Widget build(BuildContext context)=>ValueListenableBuilder<bool>(
    valueListenable:compendiumDarkMode,
    builder:(context,_,__)=>Scaffold(
      body:SafeArea(child:IndexedStack(index:tab,children:[
        const HomePage(),const LibraryPage(),const CollectionPage(initialFavoritesOnly:true),const JournalPage(),const SettingsPage()])),
      bottomNavigationBar: _buildNavigationBar(),
    ),
  );

  Widget _buildNavigationBar(){
    final labels=compendiumLanguage.value=='en'
      ? ['Home','Search','Favorites','Journal','Settings']
      : ['Start','Suche','Favoriten','Journal','Einstellungen'];
    const icons=[Icons.home_rounded,Icons.search_rounded,Icons.favorite_rounded,Icons.menu_book_rounded,Icons.settings_rounded];
    return Container(
      decoration:BoxDecoration(
        gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
          colors:[Color(0xFF2A1D13),Color(0xFF100B08),Color(0xFF070605)]),
        border:Border(top:BorderSide(color:C.gold,width:1.5),bottom:BorderSide(color:C.gold.withValues(alpha:.72),width:1)),
        boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.55),blurRadius:15,offset:const Offset(0,-5))],
      ),
      child:SafeArea(top:false,child:Stack(children:[
        Positioned.fill(child:Image.asset('assets/illustrations/home/footer_ornament_dark.jpg',
          fit:BoxFit.cover,
          errorBuilder:(context,error,stack)=>const ColoredBox(color:Color(0xFF100B08)))),
        Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(
          gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
            colors:[Color(0xCC160F0A),Color(0x99100B08),Color(0xDD070605)])))),
        Padding(
        padding:const EdgeInsets.fromLTRB(8,4,8,4),
        child:Column(mainAxisSize:MainAxisSize.min,children:[
          Row(children:[
            Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.45))),
            Padding(padding:const EdgeInsets.symmetric(horizontal:9),child:Text('❧  ✦  ☾  ✦  ❧',
              style:TextStyle(color:C.paleGold,fontSize:12,letterSpacing:1.2))),
            Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.45))),
          ]),
          const SizedBox(height:3),
          Row(children:List.generate(5,(index){
            final selected=tab==index;
            return Expanded(child:InkWell(
              borderRadius:BorderRadius.circular(12),
              onTap:()=>setState(()=>tab=index),
              child:AnimatedContainer(
                duration:const Duration(milliseconds:200),
                padding:const EdgeInsets.symmetric(vertical:5,horizontal:1),
                decoration:BoxDecoration(
                  gradient:selected?const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
                    colors:[Color(0xFF594126),Color(0xFF24170E)]):null,
                  borderRadius:BorderRadius.circular(11),
                  border:Border.all(color:C.gold.withValues(alpha:selected ? .82 : .12),width:selected?1:.55),
                ),
                child:Column(mainAxisSize:MainAxisSize.min,children:[
                  Icon(icons[index],size:selected?24:22,color:selected?C.paleGold:const Color(0xFFD8C29B)),
                  const SizedBox(height:2),
                  Text(labels[index],maxLines:1,overflow:TextOverflow.ellipsis,
                    style:TextStyle(color:selected?C.paleGold:const Color(0xFFE7D8BC),
                      fontFamily:C.headingFont,fontStyle:FontStyle.italic,
                      fontSize:10.5,fontWeight:selected?FontWeight.w700:FontWeight.w500)),
                  const SizedBox(height:2),
                  Container(width:selected?19:5,height:2,decoration:BoxDecoration(
                    color:selected?C.gold:Colors.transparent,borderRadius:BorderRadius.circular(4))),
                ]),
              ),
            ));
          })),
        ]),
        ),
      ])),
    );
  }
}
