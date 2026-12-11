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
    'appearance_subtitle':'Wähle die Atmosphäre deines Grimoire','language_label':'App-Sprache','language_german':'Deutsch','language_english':'English',
    'dark_mode':'Dunkler Grimoire-Modus','light_mode':'Heller Pergament-Modus','dark_palette':'Schwarz · Mitternachtsblau · Antikgold','light_palette':'Warmes Pergament · Creme · sanftes Gold','appearance_help':'Beide Darstellungen behalten denselben Aufbau. Die Überschriften verwenden eine märchenhafte Schreibschrift; längere Texte bleiben gut lesbar.',
    'storage_title':'Speicherung','storage_subtitle':'Deine Daten bleiben auf diesem Gerät','local_storage':'Lokale Speicherung','offline_private':'Offline nutzbar · Keine Anmeldung · Keine Cloud-Synchronisierung',
    'backup_title':'Datensicherung','backup_subtitle':'Bewahre dein Archiv sicher auf','backup_explain':'Exportiere Einträge, Verknüpfungen, Rezepte, Beobachtungen und angehängte Fotos als JSON-Datei. Du kannst das Archiv auf diesem oder einem anderen Gerät wiederherstellen. Einträge werden anhand ihrer Inhalte zusammengeführt; Verknüpfungen werden auf die lokalen IDs übertragen.','backup_export':'Backup erstellen und teilen','backup_restore':'Backup wiederherstellen',
    'research_title':'Recherche','research_subtitle':'Quellen und Bedeutungen','research_explain':'Online-Recherche mit Suchergebnissen in der App, integrierter Leseseite und Übernahme von Fundstücken ins Quellenarchiv.','about_line':'✦  ARCANA · NATURA · FOLKLORE  ✦'
  };
  const en = <String,String>{
    'nav_start':'Home','nav_collection':'Collection','nav_import':'Import','nav_journal':'Journal','nav_more':'More',
    'home_title':'My Grimoire','home_search':'Search your grimoire ...','search_archive':'Search archive','home_archive':'YOUR PERSONAL ARCHIVE',
    'tile_rituals':'Ritual\nlibrary','tile_materials':'Material\nlexicon','tile_recipes':'Recipe\ncollection','tile_workshop':'Workshop &\nDIY projects',
    'tile_map':'Knowledge\nmap','tile_journal':'Magical\njournal','tile_sources':'Sources &\ntraditions archive','tile_research':'Online\nresearch',
    'tile_diary':'Collection & observation diary','tile_stock':'Stock overview','tile_replenish':'Restock list','tile_collection':'My collection','tile_new_entry':'New entry',
    'home_footer':'✦  Preserve knowledge. Discover connections.  ✦','settings_title':'Settings','appearance_title':'Appearance',
    'appearance_subtitle':'Choose the atmosphere of your grimoire','language_label':'App language','language_german':'German','language_english':'English',
    'dark_mode':'Dark grimoire mode','light_mode':'Light parchment mode','dark_palette':'Black · Midnight blue · Antique gold','light_palette':'Warm parchment · Cream · soft gold','appearance_help':'Both themes keep the same layout. Headings use a fairytale-inspired script; longer texts remain easy to read.',
    'storage_title':'Storage','storage_subtitle':'Your data stays on this device','local_storage':'Local storage','offline_private':'Works offline · No sign-in · No cloud sync',
    'backup_title':'Backup','backup_subtitle':'Keep your archive safe','backup_explain':'Export entries, links, recipes, observations and attached photos as a JSON file. You can restore the archive on this or another device. Entries are merged by their content; links are mapped to local IDs.','backup_export':'Create and share backup','backup_restore':'Restore backup',
    'research_title':'Research','research_subtitle':'Sources and meanings','research_explain':'Online research with in-app search results, an integrated reader and the option to save findings in your source archive.','about_line':'✦  ARCANA · NATURA · FOLKLORE  ✦'
  };
  return (english ? en : de)[key] ?? key;
}
