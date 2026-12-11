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
      default:
        setState(()=>tab=0);
    }
  }

  @override void dispose(){_widgetClicks?.cancel();super.dispose();}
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
          NavigationDestination(icon:Icon(Icons.nightlight_round),label:tr('nav_start')),
          NavigationDestination(icon:Icon(Icons.menu_book),label:tr('nav_collection')),
          NavigationDestination(icon:Icon(Icons.download),label:tr('nav_import')),
          NavigationDestination(icon:Icon(Icons.edit_note),label:tr('nav_journal')),
          NavigationDestination(icon:Icon(Icons.settings),label:tr('nav_more'))])),
  );
}
