import 'package:sqflite/sqflite.dart';

/// Owns the SQLite schema, version migrations and performance indexes.
class ArchiveSchema {
  static Future<void> create(DatabaseExecutor db) async {
      await db.execute('''CREATE TABLE entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL,
        kind TEXT NOT NULL, category TEXT, body TEXT, notes TEXT, tags TEXT,
        sources TEXT, favorite INTEGER DEFAULT 0, transferred INTEGER DEFAULT 0,
        book TEXT, page TEXT, intention TEXT, materials TEXT, method TEXT,
        tradition TEXT, safety TEXT, inventory TEXT DEFAULT 'Unbekannt',
        status TEXT DEFAULT 'Gesammelt', quantity TEXT, storage_location TEXT, reorder_needed INTEGER DEFAULT 0, reorder_note TEXT, related TEXT, botanical_name TEXT, habitat TEXT, parts_used TEXT, properties TEXT, season TEXT, traditional_uses TEXT, pairings TEXT, care TEXT, charging TEXT, wearing TEXT, photos TEXT, created TEXT, updated TEXT)''');
      await db.execute('CREATE TABLE app_settings (setting_key TEXT PRIMARY KEY, setting_value TEXT NOT NULL)');
      await db.execute('''CREATE TABLE observations(id INTEGER PRIMARY KEY AUTOINCREMENT, observed_at TEXT NOT NULL, place TEXT, weather TEXT, condition TEXT, notes TEXT, plant_entry_id INTEGER, photos TEXT)''');
      await db.execute('''CREATE TABLE entry_links (id INTEGER PRIMARY KEY AUTOINCREMENT, source_id INTEGER NOT NULL, target_id INTEGER NOT NULL, UNIQUE(source_id,target_id), FOREIGN KEY(source_id) REFERENCES entries(id) ON DELETE CASCADE, FOREIGN KEY(target_id) REFERENCES entries(id) ON DELETE CASCADE)''');
      await db.execute('''CREATE TABLE recipes(id INTEGER PRIMARY KEY AUTOINCREMENT,title TEXT NOT NULL,recipe_type TEXT NOT NULL,purpose TEXT,ingredients TEXT,method TEXT,preparation_time TEXT,steeping_time TEXT,shelf_life TEXT,storage TEXT,notes TEXT,sources TEXT,ingredient_entry_ids TEXT,created TEXT,updated TEXT)''');
      await db.execute('''CREATE TABLE sources(id INTEGER PRIMARY KEY AUTOINCREMENT,title TEXT NOT NULL,source_type TEXT,author TEXT,year TEXT,url TEXT,tradition TEXT,locator TEXT,notes TEXT,original_text TEXT,created TEXT,updated TEXT)''');
      await db.execute('''CREATE TABLE source_links(id INTEGER PRIMARY KEY AUTOINCREMENT,source_id INTEGER NOT NULL,target_type TEXT NOT NULL,target_id INTEGER NOT NULL,UNIQUE(source_id,target_type,target_id),FOREIGN KEY(source_id) REFERENCES sources(id) ON DELETE CASCADE)''');
      await db.execute('''CREATE TABLE material_usage(id INTEGER PRIMARY KEY AUTOINCREMENT,entry_id INTEGER NOT NULL,used_at TEXT NOT NULL,amount TEXT,note TEXT,created TEXT)''');
      await db.insert('app_settings', {'setting_key':'dark_mode','setting_value':'true'});
      await createKnowledgeTables(db);
      await createFestivalTables(db);
      await seedFestivalTraditions(db);
      await createCollectionTables(db);
      await seedCollectionCategories(db);
      await createMediaLibraryTables(db);
      await createPhysicalGrimoireColumns(db);
      await createRecipeIllustrationColumn(db);
      await createDiyProjectTables(db);
      await createPerformanceIndexes(db);
  }

  static Future<void> upgrade(Database db, int oldVersion, int newVersion) async {
      if (oldVersion < 2) {
        for (final column in ['intention TEXT','materials TEXT','method TEXT',
          'tradition TEXT','safety TEXT',"inventory TEXT DEFAULT 'Unbekannt'",
          "status TEXT DEFAULT 'Gesammelt'"]) {
          await db.execute('ALTER TABLE entries ADD COLUMN $column');
        }
      }
      if (oldVersion < 3) {
        for (final column in ['quantity TEXT','storage_location TEXT','related TEXT']) {
          await db.execute('ALTER TABLE entries ADD COLUMN $column');
        }
      }
      if (oldVersion < 4) {
        await db.execute('CREATE TABLE app_settings (setting_key TEXT PRIMARY KEY, setting_value TEXT NOT NULL)');
        await db.insert('app_settings', {'setting_key':'dark_mode','setting_value':'true'});
      }
      if (oldVersion < 5) {
        await db.execute('''CREATE TABLE entry_links (id INTEGER PRIMARY KEY AUTOINCREMENT, source_id INTEGER NOT NULL, target_id INTEGER NOT NULL, UNIQUE(source_id,target_id), FOREIGN KEY(source_id) REFERENCES entries(id) ON DELETE CASCADE, FOREIGN KEY(target_id) REFERENCES entries(id) ON DELETE CASCADE)''');
      }
      if (oldVersion < 6) {
        for(final column in ['botanical_name TEXT','habitat TEXT','parts_used TEXT','properties TEXT','season TEXT']) {
          await db.execute('ALTER TABLE entries ADD COLUMN $column');
        }
      }
      if (oldVersion < 7) {
        await db.execute('ALTER TABLE entries ADD COLUMN photos TEXT');
      }
      if (oldVersion < 8) {
        await db.execute('''CREATE TABLE observations(id INTEGER PRIMARY KEY AUTOINCREMENT, observed_at TEXT NOT NULL, place TEXT, weather TEXT, condition TEXT, notes TEXT, plant_entry_id INTEGER, photos TEXT)''');
      }
      if (oldVersion < 9) {
        await db.execute('''CREATE TABLE recipes(id INTEGER PRIMARY KEY AUTOINCREMENT,title TEXT NOT NULL,recipe_type TEXT NOT NULL,purpose TEXT,ingredients TEXT,method TEXT,preparation_time TEXT,steeping_time TEXT,shelf_life TEXT,storage TEXT,notes TEXT,sources TEXT,created TEXT,updated TEXT)''');
      }
      if (oldVersion < 10) {
        await db.execute('ALTER TABLE recipes ADD COLUMN ingredient_entry_ids TEXT');
      }
      if (oldVersion < 11) {
      await db.execute('''CREATE TABLE sources(id INTEGER PRIMARY KEY AUTOINCREMENT,title TEXT NOT NULL,source_type TEXT,author TEXT,year TEXT,url TEXT,tradition TEXT,locator TEXT,notes TEXT,original_text TEXT,created TEXT,updated TEXT)''');
      await db.execute('''CREATE TABLE source_links(id INTEGER PRIMARY KEY AUTOINCREMENT,source_id INTEGER NOT NULL,target_type TEXT NOT NULL,target_id INTEGER NOT NULL,UNIQUE(source_id,target_type,target_id),FOREIGN KEY(source_id) REFERENCES sources(id) ON DELETE CASCADE)''');
      }
      if (oldVersion < 12) {
        await db.execute('ALTER TABLE entries ADD COLUMN reorder_needed INTEGER DEFAULT 0');
        await db.execute('ALTER TABLE entries ADD COLUMN reorder_note TEXT');
      }
      if (oldVersion < 13) {
        await db.execute('''CREATE TABLE material_usage(id INTEGER PRIMARY KEY AUTOINCREMENT,entry_id INTEGER NOT NULL,used_at TEXT NOT NULL,amount TEXT,note TEXT,created TEXT)''');
      }
      if (oldVersion < 15) {
        await createKnowledgeTables(db);
      }
      if (oldVersion < 16) {
        await createFestivalTables(db);
        await seedFestivalTraditions(db);
      }
      if (oldVersion < 17) {
        await createCollectionTables(db);
        await seedCollectionCategories(db);
        await db.execute("UPDATE entries SET inventory='Vorhanden' WHERE inventory='Besitze ich'");
        await db.execute("UPDATE entries SET inventory='Wunschliste' WHERE inventory='Möchte ich haben'");
      }
      if (oldVersion < 18) {
        await createMediaLibraryTables(db);
      }
      if (oldVersion < 19) {
        await createPhysicalGrimoireColumns(db);
      }
      if (oldVersion < 20) {
        await createRecipeIllustrationColumn(db);
      }
      if (oldVersion < 21) {
        await createDiyProjectTables(db);
      }
      if (oldVersion < 22) {
        for(final column in ['traditional_uses TEXT','pairings TEXT','care TEXT','charging TEXT','wearing TEXT']) {
          await db.execute('ALTER TABLE entries ADD COLUMN $column');
        }
      }
      if (oldVersion < 23) {
        for (final column in ['physical_book TEXT', 'physical_page TEXT']) {
          try { await db.execute('ALTER TABLE recipes ADD COLUMN $column'); } catch (_) {}
        }
      }
      // Re-apply indexes on every upgrade; IF NOT EXISTS keeps this safe.
      await createPerformanceIndexes(db);
  }

  static Future<void> createKnowledgeTables(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS knowledge_claims(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      entry_id INTEGER NOT NULL,
      claim_type TEXT NOT NULL,
      claim_text TEXT NOT NULL,
      evidence_type TEXT NOT NULL DEFAULT 'unclassified',
      confidence TEXT NOT NULL DEFAULT 'unassessed',
      review_status TEXT NOT NULL DEFAULT 'needs_review',
      language TEXT NOT NULL DEFAULT 'de',
      context_note TEXT,
      created TEXT NOT NULL,
      updated TEXT NOT NULL,
      FOREIGN KEY(entry_id) REFERENCES entries(id) ON DELETE CASCADE,
      CHECK(claim_type IN ('botany','traditional_use','symbolism','safety','history','other')),
      CHECK(evidence_type IN ('scientific','historical','ethnographic','traditional','community','unclassified')),
      CHECK(confidence IN ('high','moderate','limited','unassessed')),
      CHECK(review_status IN ('needs_review','reviewed','rejected'))
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS knowledge_claim_sources(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      claim_id INTEGER NOT NULL,
      source_id INTEGER NOT NULL,
      locator TEXT,
      supporting_note TEXT,
      created TEXT NOT NULL,
      UNIQUE(claim_id,source_id,locator),
      FOREIGN KEY(claim_id) REFERENCES knowledge_claims(id) ON DELETE CASCADE,
      FOREIGN KEY(source_id) REFERENCES sources(id) ON DELETE CASCADE
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS research_runs(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      entry_id INTEGER NOT NULL,
      query TEXT NOT NULL,
      research_profile TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'pending',
      started TEXT NOT NULL,
      completed TEXT,
      result_summary TEXT,
      error_message TEXT,
      FOREIGN KEY(entry_id) REFERENCES entries(id) ON DELETE CASCADE,
      CHECK(status IN ('pending','running','completed','failed','cancelled'))
    )''');
  }

  static Future<void> createFestivalTables(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS festival_traditions(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      region TEXT NOT NULL DEFAULT '',
      description TEXT NOT NULL DEFAULT '',
      is_custom INTEGER NOT NULL DEFAULT 0,
      created TEXT NOT NULL,
      updated TEXT NOT NULL
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS festivals(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      tradition_id INTEGER NOT NULL,
      region TEXT NOT NULL DEFAULT '',
      date_type TEXT NOT NULL DEFAULT 'seasonal',
      date_value TEXT NOT NULL DEFAULT '',
      date_rule TEXT NOT NULL DEFAULT '',
      customs TEXT NOT NULL DEFAULT '',
      seasonal_background TEXT NOT NULL DEFAULT '',
      historical_context TEXT NOT NULL DEFAULT '',
      source_notes TEXT NOT NULL DEFAULT '',
      is_custom INTEGER NOT NULL DEFAULT 0,
      created TEXT NOT NULL,
      updated TEXT NOT NULL,
      FOREIGN KEY(tradition_id) REFERENCES festival_traditions(id) ON DELETE RESTRICT,
      CHECK(date_type IN ('fixed','lunar','solar','seasonal','variable'))
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS festival_material_links(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      festival_id INTEGER NOT NULL,
      entry_id INTEGER NOT NULL,
      UNIQUE(festival_id,entry_id),
      FOREIGN KEY(festival_id) REFERENCES festivals(id) ON DELETE CASCADE,
      FOREIGN KEY(entry_id) REFERENCES entries(id) ON DELETE CASCADE
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS festival_source_links(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      festival_id INTEGER NOT NULL,
      source_id INTEGER NOT NULL,
      UNIQUE(festival_id,source_id),
      FOREIGN KEY(festival_id) REFERENCES festivals(id) ON DELETE CASCADE,
      FOREIGN KEY(source_id) REFERENCES sources(id) ON DELETE CASCADE
    )''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_festivals_tradition ON festivals(tradition_id,name)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_festival_material_entry ON festival_material_links(entry_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_festival_sources_source ON festival_source_links(source_id)');
  }

  static Future<void> seedFestivalTraditions(DatabaseExecutor db) async {
    final now=DateTime.now().toIso8601String();
    const traditions=<Map<String,String>>[
      {'name':'Keltisch-wiccanischer Jahreskreis','region':'Moderne neopagane Praxis / Europa und Nordamerika','description':'Acht saisonale Feste, wie sie in modernen Wicca- und neopaganen Jahreskreis-Konzepten verbreitet sind.'},
      {'name':'Nordisch / germanisch','region':'Nord- und Mitteleuropa','description':'Historische und moderne Rekonstruktionen nordischer und germanischer Festbräuche; Quellenlage und regionale Unterschiede beachten.'},
      {'name':'Slawische Traditionen','region':'Mittel-, Ost- und Südosteuropa','description':'Vielfältige regionale Bräuche mit vorchristlichen, christlichen und modernen Einflüssen.'},
      {'name':'Mediterrane Traditionen','region':'Mittelmeerraum','description':'Regionale antike, volkstümliche und moderne Bräuche; keine einheitliche Tradition.'},
      {'name':'Mitteleuropäische Volksbräuche','region':'Deutschland, Österreich, Schweiz und Nachbarregionen','description':'Saisonale und regionale Volksbräuche, deren Deutungen sich historisch verändert haben.'},
      {'name':'Mexikanische Traditionen','region':'Mexiko','description':'Regionale und familiäre Traditionen mit indigenen und katholischen Einflüssen; lebendige Kultur und respektvoller Kontext sind zentral.'},
      {'name':'Andere / persönliche Praxis','region':'Individuell','description':'Eigene, lokale oder traditionsübergreifende Festtage und persönliche Kategorien.'},
    ];
    for(final item in traditions){
      await db.insert('festival_traditions',{
        ...item,'is_custom':0,'created':now,'updated':now,
      },conflictAlgorithm:ConflictAlgorithm.ignore);
    }
    final count=Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM festivals'))??0;
    if(count>0)return;
    final traditionRows=await db.query('festival_traditions',columns:['id','name']);
    final ids={for(final row in traditionRows) row['name'] as String:row['id'] as int};
    const seeds=<Map<String,String>>[
      {'name':'Samhain','tradition':'Keltisch-wiccanischer Jahreskreis','date_type':'fixed','date_value':'31. Oktober','date_rule':'Fester Kalendertag; in moderner Jahreskreis-Praxis meist am 31. Oktober begangen.','customs':'Ahnen erinnern, Ernteabschluss, Kerzen und gemeinsames Gedenken; heutige Formen unterscheiden sich.','season':'Übergang in die dunkle Jahreszeit; Ende der Ernteperiode in vielen modernen Deutungen.','history':'Der Name und heutige Festtag verbinden unterschiedliche historische und moderne Deutungen; die Gleichsetzung mit einem einheitlichen antiken Fest ist umstritten.'},
      {'name':'Yule / Jul','tradition':'Keltisch-wiccanischer Jahreskreis','date_type':'solar','date_value':'Wintersonnenwende, meist 20.–22. Dezember','date_rule':'Astronomischer Zeitpunkt der Wintersonnenwende auf der Nordhalbkugel.','customs':'Licht, immergrüne Zweige, gemeinsames Essen und Rückkehr des Lichts; regionale Bräuche variieren.','season':'Kürzester Tag und längste Nacht des Jahres auf der Nordhalbkugel.','history':'Yule/Jól ist historisch nordisch belegt; moderne Wicca-Deutungen verbinden es mit dem Jahreskreis.'},
      {'name':'Imbolc','tradition':'Keltisch-wiccanischer Jahreskreis','date_type':'fixed','date_value':'1.–2. Februar','date_rule':'Fester saisonaler Termin im modernen Jahreskreis.','customs':'Licht, Reinigung, erste Frühlingszeichen und Brigid-Bezüge in modernen Praktiken.','season':'Übergang vom Winter zum Vorfrühling; regional oft noch winterliche Bedingungen.','history':'Mit Brigid und irischen Traditionen verbunden; heutige neopagane Formen sind nicht identisch mit allen historischen Bräuchen.'},
      {'name':'Ostara','tradition':'Keltisch-wiccanischer Jahreskreis','date_type':'solar','date_value':'Frühlings-Tagundnachtgleiche, meist 19.–21. März','date_rule':'Astronomischer Zeitpunkt der Frühlings-Tagundnachtgleiche auf der Nordhalbkugel.','customs':'Frühlingsdekoration, Saat, Eier- und Fruchtbarkeitssymbole in modernen neopaganen Praktiken.','season':'Tag und Nacht sind annähernd gleich lang; Beginn des astronomischen Frühlings.','history':'Der Name Ostara wird in moderner Praxis verwendet; historische Belege für ein entsprechendes germanisches Fest sind begrenzt und umstritten.'},
      {'name':'Beltane','tradition':'Keltisch-wiccanischer Jahreskreis','date_type':'fixed','date_value':'30. April–1. Mai','date_rule':'Fester saisonaler Termin; regional unterschiedliche Kalenderpraxis.','customs':'Maibaum, Feuer und Frühlingsfeste; Bräuche unterscheiden sich regional und historisch.','season':'Beginn des Sommerhalbjahres in modernen Jahreskreis-Deutungen.','history':'Beltaine ist in mittelalterlichen irischen Quellen belegt; moderne Wicca-Formen greifen Motive neu auf.'},
      {'name':'Litha','tradition':'Keltisch-wiccanischer Jahreskreis','date_type':'solar','date_value':'Sommersonnenwende, meist 20.–22. Juni','date_rule':'Astronomischer Zeitpunkt der Sommersonnenwende auf der Nordhalbkugel.','customs':'Sonnenfeuer, Kräutersammeln und Feiern im Freien; regional unterschiedliche Volksbräuche.','season':'Längster Tag und kürzeste Nacht auf der Nordhalbkugel.','history':'Mittsommerbräuche sind in vielen Regionen belegt; Litha als Name im Jahreskreis ist vor allem modern-neopagan geprägt.'},
      {'name':'Lammas / Lughnasadh','tradition':'Keltisch-wiccanischer Jahreskreis','date_type':'fixed','date_value':'1. August','date_rule':'Fester Kalendertag im modernen Jahreskreis.','customs':'Brot, Getreide, Erntegaben und Dank für die erste Ernte.','season':'Beginn der Getreideernte in vielen gemäßigten Regionen.','history':'Lughnasadh ist in irischen Quellen als saisonales Fest belegt; Lammas ist ein späterer christlich-englischer Erntetermin.'},
      {'name':'Mabon','tradition':'Keltisch-wiccanischer Jahreskreis','date_type':'solar','date_value':'Herbst-Tagundnachtgleiche, meist 21.–24. September','date_rule':'Astronomischer Zeitpunkt der Herbst-Tagundnachtgleiche auf der Nordhalbkugel.','customs':'Erntedank, Vorräte, Teilen und Rückblick in modernen neopaganen Praktiken.','season':'Beginn des astronomischen Herbstes; Tag und Nacht annähernd gleich lang.','history':'Mabon als Festname ist eine moderne neopagane Benennung; historische Kontinuität eines gleichnamigen alten Festes ist nicht belegt.'},
      {'name':'Julfest / Jól','tradition':'Nordisch / germanisch','date_type':'seasonal','date_value':'Winterzeit; historisch variabler Zeitraum','date_rule':'Historische Quellen nennen unterschiedliche Zeitbezüge; moderne Feiern liegen oft um die Wintersonnenwende.','customs':'Gemeinschaftliches Mahl, Trinken und Gaben; heutige Rekonstruktionen unterscheiden sich deutlich.','season':'Winterliche Festzeit in nordischen Gesellschaften.','history':'Jól ist in altnordischen Quellen belegt; Zeitpunkt und konkrete Bräuche änderten sich regional und über die Zeit.'},
      {'name':'Walpurgisnacht / Hexennacht','tradition':'Mitteleuropäische Volksbräuche','date_type':'fixed','date_value':'30. April','date_rule':'Nacht zum 1. Mai; regionaler Brauchkalender.','customs':'Maifeuer, Tanz, Lärmbräuche und Frühlingsbegrüßung; Hexenbilder gehören zu späteren Volksvorstellungen.','season':'Übergang in den Mai und Beginn der wärmeren Jahreszeit.','history':'Vermischung von Heiligenkalender, regionalen Frühlingsbräuchen und späteren Hexenvorstellungen; kein einheitliches vorchristliches Hexenfest.'},
      {'name':'Rauhnächte','tradition':'Mitteleuropäische Volksbräuche','date_type':'variable','date_value':'Häufig 24./25. Dezember bis 5./6. Januar','date_rule':'Regional variierende Zählung; teils zwölf Nächte, teils andere Zeiträume.','customs':'Räuchern, Orakelbräuche, Haussegen und Erzählungen; regional stark verschieden.','season':'Zwischen den Jahren; Zeit außerhalb des gewöhnlichen Arbeits- und Festkalenders in manchen Überlieferungen.','history':'Vielfältige spätmittelalterliche und neuzeitliche Belege; Erklärungen als uraltes einheitliches Ritual sind nicht gesichert.'},
      {'name':'Sommersonnenwende / Mittsommer','tradition':'Nordisch / germanisch','date_type':'solar','date_value':'Um den 20.–22. Juni','date_rule':'Astronomische Sommersonnenwende; lokale Mittsommertermine können abweichen.','customs':'Sonnenwendfeuer, Kränze, Tanz und gemeinschaftliche Feste in verschiedenen europäischen Regionen.','season':'Höhepunkt des lichten Halbjahres auf der Nordhalbkugel.','history':'Mittsommerbräuche sind in verschiedenen europäischen Kulturen dokumentiert; nicht alle sind germanischen Ursprungs.'},
      {'name':'Frühlingsfeuer / Masleniza','tradition':'Slawische Traditionen','date_type':'variable','date_value':'Woche vor der orthodoxen Fastenzeit; beweglich','date_rule':'Termin hängt vom jeweiligen Kirchenkalender und regionalen Brauch ab.','customs':'Pfannkuchen, Schlittenfahrten, Spiele und symbolisches Verbrennen einer Winterfigur in manchen Regionen.','season':'Abschied vom Winter und Begrüßung des Frühlings.','history':'Osteuropäischer Volksbrauch mit christlichen Kalenderbezügen und regionalen Varianten; keine einheitliche slawische Urreligion.'},
      {'name':'Kupala-Nacht','tradition':'Slawische Traditionen','date_type':'variable','date_value':'Regional meist um Ende Juni / Anfang Juli','date_rule':'Termine variieren nach Region und julianischem oder gregorianischem Kalender.','customs':'Wasser- und Feuerbräuche, Kränze und gemeinschaftliche Feiern; heutige Formen sind regional verschieden.','season':'Sommerliche Sonnenwendezeit.','history':'Überlieferungen verbinden Volksbrauch, christliche Festtage und moderne Wiederbelebungen; Rekonstruktionen sind nicht einheitlich.'},
      {'name':'Befana','tradition':'Mediterrane Traditionen','date_type':'fixed','date_value':'5.–6. Januar','date_rule':'Vorabend und Festtag der Epiphanie.','customs':'Figur der Befana bringt in Italien Kindern Gaben oder Süßigkeiten; regionale Ausprägungen variieren.','season':'Abschluss der Weihnachtszeit in Teilen Italiens.','history':'Italienischer Volksbrauch mit christlichen und älteren volkstümlichen Deutungsschichten.'},
      {'name':'Sankt-Johannis-Feuer','tradition':'Mitteleuropäische Volksbräuche','date_type':'fixed','date_value':'23.–24. Juni','date_rule':'Regional meist um den Johannistag am 24. Juni.','customs':'Sonnenwendfeuer, gemeinschaftliches Beisammensein und regional überlieferte Schutz- oder Fruchtbarkeitsbräuche.','season':'Sommerliche Hochphase und Sonnenwendezeit.','history':'Christlicher Johannistag und ältere saisonale Feuerbräuche wurden regional miteinander verbunden.'},
      {'name':'Perchten- und Krampuszeit','tradition':'Mitteleuropäische Volksbräuche','date_type':'seasonal','date_value':'Advents- und Winterzeit, regional verschieden','date_rule':'Lokale Termine im Advent und um den Nikolaustag.','customs':'Maskenumzüge und Figurenbräuche; lokale Vereine und Regeln prägen heutige Formen.','season':'Dunkle Winterzeit und vorweihnachtlicher Brauchkalender.','history':'Alpenländische Figuren- und Umzugsbräuche mit komplexer, regionaler Entwicklung; pauschale vorchristliche Ursprünge sind nicht gesichert.'},
      {'name':'Día de Muertos','tradition':'Mexikanische Traditionen','date_type':'fixed','date_value':'1.–2. November','date_rule':'Mexikanischer Gedenkzeitraum zu Allerheiligen und Allerseelen.','customs':'Ofrendas, Blumen, Speisen und Erinnerung an Verstorbene; lokale und familiäre Formen sind zentral.','season':'Herbstlicher Gedenkzeitraum.','history':'Mexikanische Tradition mit indigenen und katholischen Einflüssen; respektvoller kultureller Kontext ist wichtig.'},
    ];
    for(final seed in seeds){
      final traditionId=ids[seed['tradition']]!;
      final exists=await db.query('festivals',columns:['id'],where:'name=? AND tradition_id=?',whereArgs:[seed['name'],traditionId],limit:1);
      if(exists.isNotEmpty)continue;
      await db.insert('festivals',{
        'name':seed['name'],'tradition_id':traditionId,'region':'',
        'date_type':seed['date_type'],'date_value':seed['date_value'],
        'date_rule':seed['date_rule'],'customs':seed['customs'],
        'seasonal_background':seed['season'],'historical_context':seed['history'],
        'source_notes':'Einführende redaktionelle Orientierung; historische Aussagen und regionale Varianten bitte anhand eigener Quellen ergänzen.',
        'is_custom':0,'created':now,'updated':now,
      });
    }
  }

  static Future<void> createCollectionTables(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS collection_lists(
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE,
      description TEXT NOT NULL DEFAULT '', color_key TEXT NOT NULL DEFAULT 'gold',
      created TEXT NOT NULL, updated TEXT NOT NULL
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS collection_list_entries(
      id INTEGER PRIMARY KEY AUTOINCREMENT, list_id INTEGER NOT NULL,
      entry_id INTEGER NOT NULL, added_at TEXT NOT NULL, UNIQUE(list_id,entry_id),
      FOREIGN KEY(list_id) REFERENCES collection_lists(id) ON DELETE CASCADE,
      FOREIGN KEY(entry_id) REFERENCES entries(id) ON DELETE CASCADE
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS custom_categories(
      id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL COLLATE NOCASE UNIQUE,
      description TEXT NOT NULL DEFAULT '', is_custom INTEGER NOT NULL DEFAULT 1,
      created TEXT NOT NULL, updated TEXT NOT NULL
    )''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_collection_list_entries_entry ON collection_list_entries(entry_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_collection_list_entries_list ON collection_list_entries(list_id,entry_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_custom_categories_name ON custom_categories(name)');
  }

  static Future<void> seedCollectionCategories(DatabaseExecutor db) async {
    final now=DateTime.now().toIso8601String();
    final rows=await db.rawQuery("SELECT DISTINCT TRIM(category) AS name FROM entries WHERE category IS NOT NULL AND TRIM(category)<>''");
    for(final row in rows){
      final name=row['name'] as String?;
      if(name==null||name.trim().isEmpty)continue;
      await db.insert('custom_categories',{'name':name.trim(),'description':'','is_custom':0,'created':now,'updated':now},conflictAlgorithm:ConflictAlgorithm.ignore);
    }
  }

  static Future<void> createMediaLibraryTables(DatabaseExecutor db) async {
    for(final column in [
      'best_time TEXT','moon_phase TEXT','weekday TEXT','festival TEXT',
      'platform TEXT','creator TEXT','original_url TEXT','added_at TEXT',
      'transcript TEXT','transferred_at TEXT','physical_note TEXT',
      'physical_book TEXT','physical_page TEXT'
    ]) {
      try { await db.execute('ALTER TABLE recipes ADD COLUMN $column'); } catch (_) {}
    }
    await db.execute('''CREATE TABLE IF NOT EXISTS library_books(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL, author TEXT NOT NULL DEFAULT '',
      file_path TEXT NOT NULL, file_type TEXT NOT NULL,
      file_size INTEGER NOT NULL DEFAULT 0, modified_at TEXT,
      indexed_at TEXT NOT NULL, created TEXT NOT NULL, updated TEXT NOT NULL,
      UNIQUE(file_path)
    )''');
    await db.execute('''CREATE TABLE IF NOT EXISTS library_book_chunks(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      book_id INTEGER NOT NULL, chapter TEXT NOT NULL DEFAULT '',
      page_number INTEGER, text_excerpt TEXT NOT NULL,
      full_text TEXT NOT NULL,
      FOREIGN KEY(book_id) REFERENCES library_books(id) ON DELETE CASCADE
    )''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_library_chunks_book ON library_book_chunks(book_id)');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_library_books_title ON library_books(title)');
  }

  static Future<void> createPhysicalGrimoireColumns(DatabaseExecutor db) async {
    for (final column in ['physical_book TEXT','physical_page TEXT']) {
      try { await db.execute('ALTER TABLE recipes ADD COLUMN $column'); } catch (_) {}
    }
  }

  static Future<void> createRecipeIllustrationColumn(DatabaseExecutor db) async {
    try { await db.execute('ALTER TABLE recipes ADD COLUMN image_asset TEXT'); } catch (_) {}
  }


  static Future<void> createDiyProjectTables(DatabaseExecutor db) async {
    await db.execute('''CREATE TABLE IF NOT EXISTS diy_projects(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      description TEXT NOT NULL DEFAULT '',
      category TEXT NOT NULL DEFAULT 'Sonstiges',
      materials TEXT NOT NULL DEFAULT '',
      tools TEXT NOT NULL DEFAULT '',
      steps TEXT NOT NULL DEFAULT '[]',
      duration TEXT NOT NULL DEFAULT '',
      difficulty TEXT NOT NULL DEFAULT 'Einfach',
      safety TEXT NOT NULL DEFAULT '',
      variants TEXT NOT NULL DEFAULT '',
      source_url TEXT NOT NULL DEFAULT '',
      photo_paths TEXT NOT NULL DEFAULT '[]',
      status TEXT NOT NULL DEFAULT 'Idee',
      notes TEXT NOT NULL DEFAULT '',
      created TEXT NOT NULL,
      updated TEXT NOT NULL
    )''');
    await db.execute('CREATE INDEX IF NOT EXISTS idx_diy_projects_updated ON diy_projects(updated DESC)');
  }

  static Future<void> createPerformanceIndexes(DatabaseExecutor executor) async {
    // These indexes accelerate the most common sort, filter and relationship lookups.
    for (final statement in [
      'CREATE INDEX IF NOT EXISTS idx_entries_kind_updated ON entries(kind, updated DESC)',
      'CREATE INDEX IF NOT EXISTS idx_entries_title ON entries(title)',
      'CREATE INDEX IF NOT EXISTS idx_observations_observed_at ON observations(observed_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_recipes_updated ON recipes(updated DESC)',
      'CREATE INDEX IF NOT EXISTS idx_sources_updated ON sources(updated DESC)',
      'CREATE INDEX IF NOT EXISTS idx_material_usage_entry_date ON material_usage(entry_id, used_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_source_links_target ON source_links(target_type, target_id)',
      'CREATE INDEX IF NOT EXISTS idx_knowledge_claims_entry ON knowledge_claims(entry_id, claim_type, updated DESC)',
      'CREATE INDEX IF NOT EXISTS idx_knowledge_claim_sources_claim ON knowledge_claim_sources(claim_id)',
      'CREATE INDEX IF NOT EXISTS idx_research_runs_entry ON research_runs(entry_id, started DESC)',
      'CREATE INDEX IF NOT EXISTS idx_entry_links_source ON entry_links(source_id, target_id)',
    ]) {
      await executor.execute(statement);
    }
  }
}
