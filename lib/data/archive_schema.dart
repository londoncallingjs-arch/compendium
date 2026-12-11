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
        status TEXT DEFAULT 'Gesammelt', quantity TEXT, storage_location TEXT, reorder_needed INTEGER DEFAULT 0, reorder_note TEXT, related TEXT, botanical_name TEXT, habitat TEXT, parts_used TEXT, properties TEXT, season TEXT, photos TEXT, created TEXT, updated TEXT)''');
      await db.execute('CREATE TABLE app_settings (setting_key TEXT PRIMARY KEY, setting_value TEXT NOT NULL)');
      await db.execute('''CREATE TABLE observations(id INTEGER PRIMARY KEY AUTOINCREMENT, observed_at TEXT NOT NULL, place TEXT, weather TEXT, condition TEXT, notes TEXT, plant_entry_id INTEGER, photos TEXT)''');
      await db.execute('''CREATE TABLE entry_links (id INTEGER PRIMARY KEY AUTOINCREMENT, source_id INTEGER NOT NULL, target_id INTEGER NOT NULL, UNIQUE(source_id,target_id), FOREIGN KEY(source_id) REFERENCES entries(id) ON DELETE CASCADE, FOREIGN KEY(target_id) REFERENCES entries(id) ON DELETE CASCADE)''');
      await db.execute('''CREATE TABLE recipes(id INTEGER PRIMARY KEY AUTOINCREMENT,title TEXT NOT NULL,recipe_type TEXT NOT NULL,purpose TEXT,ingredients TEXT,method TEXT,preparation_time TEXT,steeping_time TEXT,shelf_life TEXT,storage TEXT,notes TEXT,sources TEXT,ingredient_entry_ids TEXT,created TEXT,updated TEXT)''');
      await db.execute('''CREATE TABLE sources(id INTEGER PRIMARY KEY AUTOINCREMENT,title TEXT NOT NULL,source_type TEXT,author TEXT,year TEXT,url TEXT,tradition TEXT,locator TEXT,notes TEXT,original_text TEXT,created TEXT,updated TEXT)''');
      await db.execute('''CREATE TABLE source_links(id INTEGER PRIMARY KEY AUTOINCREMENT,source_id INTEGER NOT NULL,target_type TEXT NOT NULL,target_id INTEGER NOT NULL,UNIQUE(source_id,target_type,target_id),FOREIGN KEY(source_id) REFERENCES sources(id) ON DELETE CASCADE)''');
      await db.execute('''CREATE TABLE material_usage(id INTEGER PRIMARY KEY AUTOINCREMENT,entry_id INTEGER NOT NULL,used_at TEXT NOT NULL,amount TEXT,note TEXT,created TEXT)''');
      await db.insert('app_settings', {'setting_key':'dark_mode','setting_value':'true'});
      await createKnowledgeTables(db);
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
      FOREIGN KEY(source_id) REFERENCES sources(id) ON DELETE RESTRICT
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
