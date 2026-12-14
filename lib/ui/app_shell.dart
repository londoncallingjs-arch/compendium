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
    builder:(context,isDark,_)=>Scaffold(
      body:SafeArea(child:IndexedStack(index:tab,children:[
        const HomePage(),const CollectionPage(),const CollectionPage(initialFavoritesOnly:true),const JournalPage(),const SettingsPage()])),
      bottomNavigationBar:Container(
        decoration:BoxDecoration(
          gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
            colors:C.dark
              ? [C.gradientStart,C.gradientEnd]
              : const [Color(0xFF21170F),Color(0xFF090807)]),
          border:Border(
            top:BorderSide(color:C.gold,width:1.6),
            bottom:BorderSide(color:C.gold.withValues(alpha:.7),width:1.1),
          ),
          boxShadow:[
            BoxShadow(color:C.deepShadow.withValues(alpha:.65),blurRadius:14,offset:const Offset(0,-4)),
            BoxShadow(color:C.gold.withValues(alpha:.16),blurRadius:9),
          ],
        ),
        child:SafeArea(top:false,child:Padding(
          padding:const EdgeInsets.fromLTRB(9,5,9,5),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
            Row(children:[
              Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.48))),
              Padding(padding:const EdgeInsets.symmetric(horizontal:10),child:Text('✧  ☾  ✧',
                style:TextStyle(color:C.gold,fontSize:12,letterSpacing:2))),
              Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.48))),
            ]),
            const SizedBox(height:5),
            Row(children:[
              _destination(0,Icons.home_rounded,compendiumLanguage.value=='en'?'Home':'Start'),
              _destination(1,Icons.search_rounded,compendiumLanguage.value=='en'?'Search':'Suche'),
              _destination(2,Icons.favorite_rounded,compendiumLanguage.value=='en'?'Favorites':'Favoriten'),
              _destination(3,Icons.menu_book_rounded,'Journal'),
              _destination(4,Icons.settings_rounded,compendiumLanguage.value=='en'?'Settings':'Einstellungen'),
            ]),
          ]),
        )),
      ),
    ),
  );

  Widget _destination(int index,IconData icon,String label){
    final selected=tab==index;
    return Expanded(child:Padding(
      padding:const EdgeInsets.symmetric(horizontal:2),
      child:InkWell(
        borderRadius:BorderRadius.circular(15),
        onTap:()=>setState(()=>tab=index),
        child:AnimatedContainer(
          duration:const Duration(milliseconds:220),
          curve:Curves.easeOutCubic,
          padding:const EdgeInsets.symmetric(vertical:7,horizontal:2),
          decoration:BoxDecoration(
            gradient:selected?LinearGradient(
              begin:Alignment.topCenter,end:Alignment.bottomCenter,
              colors:[C.gold.withValues(alpha:C.dark ? .28 : .34),C.gold.withValues(alpha:C.dark ? .10 : .16)],
            ):null,
            borderRadius:BorderRadius.circular(14),
            border:Border.all(
              color:C.gold.withValues(alpha:selected ? .95 : .20),
              width:selected?1.15:.65,
            ),
            boxShadow:selected?[
              BoxShadow(color:C.gold.withValues(alpha:.22),blurRadius:9,spreadRadius:.2),
              BoxShadow(color:C.deepShadow.withValues(alpha:.22),blurRadius:3,offset:const Offset(0,2)),
            ]:const [],
          ),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
            Icon(icon,color:selected
              ? (C.dark?C.paleGold:const Color(0xFFE7C987))
              : (C.dark?C.blue:const Color(0xFFD8C5A5)),size:selected?25:23),
            const SizedBox(height:3),
            Text(label,maxLines:1,overflow:TextOverflow.ellipsis,
              style:TextStyle(
                color:selected
                  ? (C.dark?C.paleGold:const Color(0xFFE7C987))
                  : (C.dark?C.cream:const Color(0xFFF0E3CA)),
                fontFamily:C.headingFont,
                fontSize:10.5,
                fontWeight:selected?FontWeight.w700:FontWeight.w500,
                letterSpacing:selected?.15:0,
              )),
            const SizedBox(height:2),
            AnimatedContainer(
              duration:const Duration(milliseconds:180),
              width:selected?17:4,height:2,
              decoration:BoxDecoration(
                color:selected?C.gold:Colors.transparent,
                borderRadius:BorderRadius.circular(3),
                boxShadow:selected?[BoxShadow(color:C.gold.withValues(alpha:.65),blurRadius:4)]:const [],
              ),
            ),
          ]),
        ),
      ),
    ));
  }
}
