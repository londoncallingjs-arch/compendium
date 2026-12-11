part of '../main.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage> {
  final search=TextEditingController();
  @override void dispose(){search.dispose();super.dispose();}
  void openSearch(){
    Navigator.push(context,MaterialPageRoute(
      builder:(_)=>CollectionPage(initialQuery:search.text.trim())));
  }
  @override Widget build(BuildContext context)=>ListView(
    padding:EdgeInsets.fromLTRB(15,14,15,24),
    children:[
      Container(
        height:245,
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),
          boxShadow:[BoxShadow(color:C.gold.withValues(alpha:.08),blurRadius:22)]),
        clipBehavior:Clip.antiAlias,
        child:CustomPaint(painter:NightGardenPainter(),child:Padding(
          padding:EdgeInsets.fromLTRB(16,16,16,15),
          child:Column(children:[
            Text('☾  ✦  ☽',style:TextStyle(color:C.paleGold,fontSize:18,letterSpacing:6)),
            Spacer(),
            Text(tr('home_title'),textAlign:TextAlign.center,
              style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,
                fontSize:34)),
            SizedBox(height:5),
            Text('ARCANA · NATURA · FOLKLORE',
              style:TextStyle(color:C.cream,fontSize:10,letterSpacing:2.1)),
            const Spacer(),
            TextField(
              controller:search,textInputAction:TextInputAction.search,
              onSubmitted:(_)=>openSearch(),
              decoration:InputDecoration(
                filled:true,fillColor:C.panel.withValues(alpha:.94),
                hintText:tr('home_search'),
                prefixIcon:const Icon(Icons.search),
                suffixIcon:IconButton(tooltip:tr('search_archive'),onPressed:openSearch,
                  icon:const Icon(Icons.tune)))),
          ]),
        )),
      ),
      SizedBox(height:16),
      MoonPhaseCard(),
      SizedBox(height:20),
      Row(children:[
        Expanded(child:Text(tr('home_archive'),
          style:TextStyle(color:C.paleGold,fontSize:12,letterSpacing:1.7,fontWeight:FontWeight.w600))),
        Text('✧  ☾  ✧',style:TextStyle(color:C.gold.withValues(alpha:.9),fontSize:17)),
      ]),
      const SizedBox(height:12),
      GridView.count(
        crossAxisCount:3,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
        crossAxisSpacing:10,mainAxisSpacing:12,childAspectRatio:.83,
        children:[
          GrimoireTile(title:tr('tile_rituals'),icon:Icons.auto_awesome,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'Ritual')))),
          GrimoireTile(title:tr('tile_materials'),icon:Icons.eco,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const MaterialLexiconPage()))),
          GrimoireTile(title:tr('tile_recipes'),icon:Icons.receipt_long,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const RecipePage()))),
          GrimoireTile(title:tr('tile_workshop'),icon:Icons.handyman,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'DIY / Projekt')))),
          GrimoireTile(title:compendiumLanguage.value=='en'?'Knowledge':'Wissen',icon:Icons.menu_book,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'Wissen')))),
          GrimoireTile(title:tr('tile_map'),icon:Icons.hub,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const KnowledgeMapPage()))),
          GrimoireTile(title:tr('tile_journal'),icon:Icons.edit_note,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const JournalPage()))),
          GrimoireTile(title:tr('tile_sources'),icon:Icons.library_books,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SourceArchivePage()))),
          GrimoireTile(title:'Sammlungen',icon:Icons.collections_bookmark_outlined,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionManagementPage()))),
          GrimoireTile(title:'Video-Rezepte',icon:Icons.video_library_outlined,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const MediaRecipePage()))),
          GrimoireTile(title:'Bibliothek & Recherche',icon:Icons.local_library_outlined,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const LibraryPage()))),
          GrimoireTile(title:'Feste & Jahreskreis',icon:Icons.wb_twilight,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const FestivalPage()))),
          GrimoireTile(title:tr('tile_research'),icon:Icons.travel_explore,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const OnlineResearchPage()))),
        ],
      ),
      const SizedBox(height:14),
      Row(children:[
        Expanded(child:OutlinedButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ObservationDiaryPage())),
          icon:const Icon(Icons.nature_people_outlined,size:17),label:Text(tr('tile_diary')))),
      ]),
      const SizedBox(height:10),
      Row(children:[
        Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const StockOverviewPage())),icon:const Icon(Icons.inventory_2_outlined,size:17),label:Text(tr('tile_stock')))),
        const SizedBox(width:9),
        Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ReplenishmentPage())),icon:const Icon(Icons.shopping_basket_outlined,size:17),label:Text(tr('tile_replenish')))),
      ]),
      const SizedBox(height:17),
      const OrnamentalDivider(),
      const SizedBox(height:15),
      Row(children:[
        Expanded(child:OutlinedButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage())),
          icon:const Icon(Icons.collections_bookmark_outlined,size:17),label:Text(tr('tile_collection')))),
        const SizedBox(width:10),
        Expanded(child:FilledButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage())),
          icon:Icon(Icons.add,size:18),label:Text(tr('tile_new_entry')))),
      ]),
      SizedBox(height:13),
      Center(child:Text(tr('home_footer'),
        textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:10,letterSpacing:.5))),
    ],
  );
}
