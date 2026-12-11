part of '../main.dart';

class Shell extends StatefulWidget { const Shell({super.key}); @override State<Shell> createState()=>_ShellState(); }
class _ShellState extends State<Shell> {
  int tab=0;
  @override Widget build(BuildContext context)=>Scaffold(
    body:SafeArea(child:IndexedStack(index:tab,children:[
      HomePage(),const CollectionPage(),const ImportPage(),const JournalPage(),const SettingsPage()])),
    bottomNavigationBar:NavigationBar(
      height:72,selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),
      backgroundColor:C.navy,indicatorColor:C.gold.withValues(alpha:.17),
      destinations:const[
        NavigationDestination(icon:Icon(Icons.nightlight_round),label:tr('nav_start')),
        NavigationDestination(icon:Icon(Icons.menu_book),label:tr('nav_collection')),
        NavigationDestination(icon:Icon(Icons.download),label:tr('nav_import')),
        NavigationDestination(icon:Icon(Icons.edit_note),label:tr('nav_journal')),
        NavigationDestination(icon:Icon(Icons.settings),label:tr('nav_more'))]));
}
