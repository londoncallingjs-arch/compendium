import 'package:flutter/foundation.dart';

final ValueNotifier<String> compendiumLanguage = ValueNotifier<String>('de');

String tr(String key) {
  final english = compendiumLanguage.value == 'en';
  const de = <String,String>{
    'nav_start':'Start','nav_collection':'Sammlung','nav_import':'Import','nav_journal':'Journal','nav_more':'Mehr',
    'home_title':'Mein Grimoire','home_search':'Suche in deinem Grimoire ...','search_archive':'Archiv durchsuchen','home_archive':'DEIN PERSÖNLICHES ARCHIV',
    'tile_rituals':'Ritual-\nbibliothek','tile_materials':'Material-\nlexikon','tile_recipes':'Rezept-\nverwaltung','tile_workshop':'Werkstatt &\nDIY-Projekte',
    'tile_map':'Wissens-\nlandkarte','tile_journal':'Magisches\nJournal','tile_sources':'Quellen- &\nÜberlieferungsarchiv','tile_research':'Online-\nRecherche',
    'tile_diary':'Sammel- & Beobachtungstagebuch','tile_stock':'Vorratsübersicht','tile_replenish':'Nachfüllliste','tile_collection':'Meine Sammlung','tile_new_entry':'Neuer Eintrag',
    'home_footer':'✦  Bewahre Wissen. Entdecke Zusammenhänge.  ✦','settings_title':'Einstellungen','appearance_title':'Erscheinungsbild',
    'appearance_subtitle':'Wähle die Atmosphäre deines Grimoire','language_label':'App-Sprache','language_german':'Deutsch','language_english':'English'
  };
  const en = <String,String>{
    'nav_start':'Home','nav_collection':'Collection','nav_import':'Import','nav_journal':'Journal','nav_more':'More',
    'home_title':'My Grimoire','home_search':'Search your grimoire ...','search_archive':'Search archive','home_archive':'YOUR PERSONAL ARCHIVE',
    'tile_rituals':'Ritual\nlibrary','tile_materials':'Material\nlexicon','tile_recipes':'Recipe\ncollection','tile_workshop':'Workshop &\nDIY projects',
    'tile_map':'Knowledge\nmap','tile_journal':'Magical\njournal','tile_sources':'Sources &\ntraditions archive','tile_research':'Online\nresearch',
    'tile_diary':'Collection & observation diary','tile_stock':'Stock overview','tile_replenish':'Restock list','tile_collection':'My collection','tile_new_entry':'New entry',
    'home_footer':'✦  Preserve knowledge. Discover connections.  ✦','settings_title':'Settings','appearance_title':'Appearance',
    'appearance_subtitle':'Choose the atmosphere of your grimoire','language_label':'App language','language_german':'German','language_english':'English'
  };
  return (english ? en : de)[key] ?? key;
}
