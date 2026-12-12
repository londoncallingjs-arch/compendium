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
  Widget _navIcon(IconData icon,bool selected)=>Container(width:38,height:34,alignment:Alignment.center,decoration:BoxDecoration(borderRadius:BorderRadius.circular(11),border:Border.all(color:C.gold.withValues(alpha:selected ? .95 : .42),width:selected?1.2:.7),gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),boxShadow:selected?[BoxShadow(color:C.gold.withValues(alpha:.14),blurRadius:7)]:const []),child:Icon(icon,color:selected?C.paleGold:C.blue,size:20));

  @override Widget build(BuildContext context)=>ValueListenableBuilder<bool>(
    valueListenable:compendiumDarkMode,
    builder:(context,isDark,_)=>Scaffold(
      body:SafeArea(child:IndexedStack(index:tab,children:[
        const HomePage(),const CollectionPage(),const CollectionPage(initialFavoritesOnly:true),const JournalPage(),const SettingsPage()])),
      bottomNavigationBar:Container(
        decoration:BoxDecoration(
          gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
            colors:isDark
              ? const [Color(0xFF101A2B),Color(0xFF05080F)]
              : const [Color(0xFF5B402B),Color(0xFF21170F)]),
          border:Border(
            top:BorderSide(color:C.gold,width:1.4),
            bottom:BorderSide(color:C.gold.withValues(alpha:.65),width:1)),
          boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.18),blurRadius:12)],
        ),
        child:SafeArea(top:false,child:Padding(
          padding:const EdgeInsets.fromLTRB(5,7,5,5),
          child:Row(children:[
            _destination(0,Icons.home_rounded,'Start'),
            _destination(1,Icons.search_rounded,'Suche'),
            _destination(2,Icons.favorite_rounded,'Favoriten'),
            _destination(3,Icons.edit_note_rounded,'Journal'),
            _destination(4,Icons.settings_rounded,'Einstellungen'),
          ]),
        )),
      ),
    ),
  );

  Widget _destination(int index,IconData icon,String label){
    final selected=tab==index;
    return Expanded(child:InkWell(
      borderRadius:BorderRadius.circular(12),
      onTap:()=>setState(()=>tab=index),
      child:Padding(
        padding:const EdgeInsets.symmetric(vertical:3,horizontal:1),
        child:Column(mainAxisSize:MainAxisSize.min,children:[
          AnimatedContainer(duration:const Duration(milliseconds:180),
            padding:const EdgeInsets.symmetric(horizontal:13,vertical:5),
            decoration:BoxDecoration(
              borderRadius:BorderRadius.circular(12),
              color:selected?C.gold.withValues(alpha:.16):Colors.transparent,
              border:Border.all(color:C.gold.withValues(alpha:selected?.95:.25),width:selected?1.1:.6),
              boxShadow:selected?[BoxShadow(color:C.gold.withValues(alpha:.2),blurRadius:8)]:const []),
            child:Icon(icon,color:selected?C.paleGold:C.gold,size:25)),
          const SizedBox(height:3),
          Text(label,maxLines:1,overflow:TextOverflow.ellipsis,
            style:TextStyle(color:C.cream,fontFamily:C.headingFont,fontSize:11,
              fontWeight:selected?FontWeight.w700:FontWeight.w500)),
        ]),
      ),
    ));
  }
}
