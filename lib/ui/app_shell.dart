part of '../main.dart';

class Shell extends StatefulWidget { const Shell({super.key}); @override State<Shell> createState()=>_ShellState(); }
class _ShellState extends State<Shell> {
  int tab=0;
  StreamSubscription<Uri?>? _widgetClicks;
  @override void initState(){
    super.initState();
    final pending=compendiumPendingWidgetRoute.value;
    if(pending!=null&&pending.toLowerCase().contains('journal'))tab=3;
    _widgetClicks=HomeWidget.widgetClicked.listen((uri){
      if(uri!=null&&(uri.host=='journal'||uri.path.toLowerCase().contains('journal'))&&mounted)setState(()=>tab=3);
    });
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
