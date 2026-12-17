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
        color:C.dark?const Color(0xFF211813):const Color(0xFFFFF8EA),
        border:Border(top:BorderSide(color:C.gold,width:1.2)),
        boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.22),blurRadius:8,offset:const Offset(0,-2))],
      ),
      child:SafeArea(top:false,child:Padding(
        padding:const EdgeInsets.fromLTRB(8,7,8,5),
        child:Row(children:List.generate(5,(index){
          Row(children:List.generate(5,(index){
            final selected=tab==index;
            return Expanded(child:InkWell(
              borderRadius:BorderRadius.circular(12),
              onTap:()=>setState(()=>tab=index),
              child:AnimatedContainer(
                duration:const Duration(milliseconds:200),
                padding:const EdgeInsets.symmetric(vertical:5,horizontal:1),
                decoration:BoxDecoration(
                  gradient:selected?LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
                    colors:[C.cardStart,C.cardEnd]):null,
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
        ),
      )),
    );
  }
}
