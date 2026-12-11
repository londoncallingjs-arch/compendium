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
        Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'DIY / Projekt')));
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

  @override Widget build(BuildContext context)=>Scaffold(
    body:SafeArea(child:IndexedStack(index:tab,children:[
      HomePage(),const CollectionPage(),const ImportPage(),const JournalPage(),const SettingsPage()])),
    bottomNavigationBar:Container(
      decoration:BoxDecoration(
        color:C.navy,
        border:Border(top:BorderSide(color:C.gold.withValues(alpha:.82),width:1.2)),
        boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.08),blurRadius:12)],
      ),
      child:NavigationBar(
        height:72,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),
        backgroundColor:Colors.transparent,indicatorColor:C.gold.withValues(alpha:.16),
        destinations:[
          NavigationDestination(icon:_navIcon(Icons.nightlight_round,false),selectedIcon:_navIcon(Icons.nightlight_round,true),label:tr('nav_start')),
          NavigationDestination(icon:_navIcon(Icons.menu_book,false),selectedIcon:_navIcon(Icons.menu_book,true),label:tr('nav_collection')),
          NavigationDestination(icon:_navIcon(Icons.download,false),selectedIcon:_navIcon(Icons.download,true),label:tr('nav_import')),
          NavigationDestination(icon:_navIcon(Icons.edit_note,false),selectedIcon:_navIcon(Icons.edit_note,true),label:tr('nav_journal')),
          NavigationDestination(icon:_navIcon(Icons.settings,false),selectedIcon:_navIcon(Icons.settings,true),label:tr('nav_more'))])),
  );
}
