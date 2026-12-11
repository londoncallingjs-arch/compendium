import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../core/backup_validation.dart';
import '../core/search_query.dart';

class ArchiveDb {
  ArchiveDb._();
  static final instance = ArchiveDb._();
  Database? _db;
  Future<void> init() async {
    final path = p.join(await getDatabasesPath(), 'compendium.db');
    _db = await openDatabase(path, version: 14, onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    }, onCreate: (db, v) async {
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
      await _createPerformanceIndexes(db);
    }, onUpgrade: (db, oldVersion, newVersion) async {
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
      if (oldVersion < 14) {
        await _createPerformanceIndexes(db);
      }
    });
  }
  Future<void> _createPerformanceIndexes(DatabaseExecutor executor) async {
    // These indexes accelerate the most common sort, filter and relationship lookups.
    for (final statement in [
      'CREATE INDEX IF NOT EXISTS idx_entries_kind_updated ON entries(kind, updated DESC)',
      'CREATE INDEX IF NOT EXISTS idx_entries_title ON entries(title)',
      'CREATE INDEX IF NOT EXISTS idx_observations_observed_at ON observations(observed_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_recipes_updated ON recipes(updated DESC)',
      'CREATE INDEX IF NOT EXISTS idx_sources_updated ON sources(updated DESC)',
      'CREATE INDEX IF NOT EXISTS idx_material_usage_entry_date ON material_usage(entry_id, used_at DESC)',
      'CREATE INDEX IF NOT EXISTS idx_source_links_target ON source_links(target_type, target_id)',
      'CREATE INDEX IF NOT EXISTS idx_entry_links_source ON entry_links(source_id, target_id)',
    ]) {
      await executor.execute(statement);
    }
  }
  Database get db => _db!;
  Future<bool> loadDarkMode() async {
    final rows = await db.query('app_settings', where:'setting_key=?', whereArgs:['dark_mode'], limit:1);
    return rows.isEmpty ? true : rows.first['setting_value'] == 'true';
  }
  Future<void> saveDarkMode(bool value) async {
    await db.insert('app_settings', {'setting_key':'dark_mode','setting_value':value ? 'true' : 'false'}, conflictAlgorithm:ConflictAlgorithm.replace);
  }
  Future<String> getSetting(String key) async {
    final rows=await db.query('app_settings',where:'setting_key=?',whereArgs:[key],limit:1);
    return rows.isEmpty?'':rows.first['setting_value'] as String? ?? '';
  }
  Future<void> setSetting(String key,String value) async {
    await db.insert('app_settings',{'setting_key':key,'setting_value':value},conflictAlgorithm:ConflictAlgorithm.replace);
  }
  Future<List<Map<String,Object?>>> recipes({String? type,String query=''}) async {
    final clauses=<String>[]; final args=<Object?>[];
    if(type!=null){clauses.add('recipe_type=?');args.add(type);}
    final search=SearchQuery.contains(query,const ['title','purpose','ingredients','notes','sources']);
    if(search!=null){clauses.add(search.where);args.addAll(search.arguments);}
    return db.query('recipes',where:clauses.isEmpty?null:clauses.join(' AND '),whereArgs:args.isEmpty?null:args,orderBy:'updated DESC');
  }
  Future<int> saveRecipe(Map<String,Object?> values,{int? id,List<int>? sourceIds}) async {
    final rawIds=values['ingredient_entry_ids'];
    final decoded = rawIds is String ? jsonDecode(rawIds) : <int>[];
    if(decoded is! List||decoded.any((value)=>value is! int))throw const FormatException('Ungültige Rezept-Zutaten.');
    final ingredientIds=decoded.cast<int>().toSet();
    return db.transaction((txn)async{
      for(final entryId in ingredientIds){
        final found=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[entryId],limit:1);
        if(found.isEmpty)throw StateError('Eine verknüpfte Rezept-Zutat existiert nicht mehr.');
      }
      values['ingredient_entry_ids']=jsonEncode(ingredientIds.toList());
      values['updated']=DateTime.now().toIso8601String();
      final int savedId;
      if(id==null){values['created']=values['updated'];savedId=await txn.insert('recipes',values);}
      else{
        final changed=await txn.update('recipes',values,where:'id=?',whereArgs:[id]);
        if(changed==0)throw StateError('Das Rezept existiert nicht mehr.');
        savedId=id;
      }
      if(sourceIds!=null){
        final uniqueSources=sourceIds.toSet();
        for(final sourceId in uniqueSources){
          final source=await txn.query('sources',columns:['id'],where:'id=?',whereArgs:[sourceId],limit:1);
          if(source.isEmpty)throw StateError('Eine verknüpfte Quelle existiert nicht mehr.');
        }
        await txn.delete('source_links',where:"target_type='recipe' AND target_id=?",whereArgs:[savedId]);
        for(final sourceId in uniqueSources){
          await txn.insert('source_links',{'source_id':sourceId,'target_type':'recipe','target_id':savedId},conflictAlgorithm:ConflictAlgorithm.ignore);
        }
      }
      return savedId;
    });
  }
  Future<void> deleteRecipe(int id) async {
    await db.transaction((txn) async {
      await txn.delete('source_links',where:"target_type='recipe' AND target_id=?",whereArgs:[id]);
      await txn.delete('recipes',where:'id=?',whereArgs:[id]);
    });
  }
  Future<List<Map<String,Object?>>> sources({String query=''}) async {
    final search=SearchQuery.contains(query,const ['title','author','tradition','notes','original_text','url']);
    return db.query('sources',where:search?.where,whereArgs:search?.arguments,orderBy:'updated DESC');
  }
  Future<int> saveSource(Map<String,Object?> values,{int? id,List<Map<String,Object?>>? targets}) async {
    values['updated']=DateTime.now().toIso8601String();
    return db.transaction((txn)async{
      final int savedId;
      if(id==null){values['created']=values['updated'];savedId=await txn.insert('sources',values);}
      else{
        final changed=await txn.update('sources',values,where:'id=?',whereArgs:[id]);
        if(changed==0)throw StateError('Die Quelle existiert nicht mehr.');
        savedId=id;
      }
      if(targets!=null){
        final normalized=<String,int>{};
        for(final target in targets){
          final type=target['target_type'],targetId=target['target_id'];
          if((type!='entry'&&type!='recipe')||targetId is! int)throw const FormatException('Ungültige Quellen-Verknüpfung.');
          final table=type=='entry'?'entries':'recipes';
          final found=await txn.query(table,columns:['id'],where:'id=?',whereArgs:[targetId],limit:1);
          if(found.isEmpty)throw StateError('Ein verknüpfter Eintrag existiert nicht mehr.');
          normalized['$type:$targetId']=targetId;
        }
        await txn.delete('source_links',where:'source_id=?',whereArgs:[savedId]);
        for(final key in normalized.keys){
          final split=key.split(':');
          await txn.insert('source_links',{'source_id':savedId,'target_type':split[0],'target_id':normalized[key]},conflictAlgorithm:ConflictAlgorithm.ignore);
        }
      }
      return savedId;
    });
  }
  Future<void> deleteSource(int id) async {
    await db.transaction((txn) async {
      await txn.delete('source_links',where:'source_id=?',whereArgs:[id]);
      await txn.delete('sources',where:'id=?',whereArgs:[id]);
    });
  }
  Future<List<Map<String,Object?>>> sourceLinks(int id)=>db.query('source_links',where:'source_id=?',whereArgs:[id]);
  Future<void> setSourceLinks(int id,List<Map<String,Object?>> targets) async {
    await db.transaction((txn)async{
      final source=await txn.query('sources',columns:['id'],where:'id=?',whereArgs:[id],limit:1);
      if(source.isEmpty)throw StateError('Die Quelle existiert nicht mehr.');
      final normalized=<String,int>{};
      for(final target in targets){
        final type=target['target_type'],targetId=target['target_id'];
        if((type!='entry'&&type!='recipe')||targetId is! int){
          throw const FormatException('Ungültige Quellen-Verknüpfung.');
        }
        final table=type=='entry'?'entries':'recipes';
        final found=await txn.query(table,columns:['id'],where:'id=?',whereArgs:[targetId],limit:1);
        if(found.isEmpty)throw StateError('Ein verknüpfter Eintrag existiert nicht mehr.');
        normalized['$type:$targetId']=targetId;
      }
      await txn.delete('source_links',where:'source_id=?',whereArgs:[id]);
      for(final key in normalized.keys){
        final split=key.split(':');
        await txn.insert('source_links',{'source_id':id,'target_type':split[0],'target_id':normalized[key]},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
    });
  }
  Future<void> setSourcesForTarget(String targetType,int targetId,List<int> sourceIds)async{
    if(targetType!='entry'&&targetType!='recipe')throw const FormatException('Ungültiger Verknüpfungstyp.');
    await db.transaction((txn)async{
      final table=targetType=='entry'?'entries':'recipes';
      final target=await txn.query(table,columns:['id'],where:'id=?',whereArgs:[targetId],limit:1);
      if(target.isEmpty)throw StateError('Das Verknüpfungsziel existiert nicht mehr.');
      final uniqueIds=sourceIds.toSet();
      for(final sourceId in uniqueIds){
        final source=await txn.query('sources',columns:['id'],where:'id=?',whereArgs:[sourceId],limit:1);
        if(source.isEmpty)throw StateError('Eine verknüpfte Quelle existiert nicht mehr.');
      }
      await txn.delete('source_links',where:'target_type=? AND target_id=?',whereArgs:[targetType,targetId]);
      for(final sourceId in uniqueIds){
        await txn.insert('source_links',{'source_id':sourceId,'target_type':targetType,'target_id':targetId},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
    });
  }
  Future<List<Map<String,Object?>>> sourcesForTarget(String targetType,int targetId) async {
    final links=await db.query('source_links',where:'target_type=? AND target_id=?',whereArgs:[targetType,targetId]);
    final result=<Map<String,Object?>>[];
    for(final link in links){
      final rows=await db.query('sources',where:'id=?',whereArgs:[link['source_id']],limit:1);
      if(rows.isNotEmpty)result.add(rows.first);
    }
    result.sort((a,b)=>((b['updated'] as String?)??'').compareTo((a['updated'] as String?)??''));
    return result;
  }
  Future<List<Map<String,Object?>>> linkedItemsForSource(int id) async {
    final links=await sourceLinks(id);final result=<Map<String,Object?>>[];
    for(final link in links){
      final type=link['target_type'] as String,targetId=link['target_id'] as int;
      final rows=await db.query(type=='entry'?'entries':'recipes',where:'id=?',whereArgs:[targetId],limit:1);
      if(rows.isNotEmpty)result.add({'target_type':type,'target_id':targetId,'title':rows.first['title']??'','subtitle':type=='entry'?'Eintrag · ${rows.first['kind']??''}':'Rezept · ${rows.first['recipe_type']??''}'});
    }
    return result;
  }
  Future<List<Map<String,Object?>>> recipesUsingEntry(int entryId) async {
    final rows=await db.query('recipes',orderBy:'updated DESC');
    return rows.where((row){
      try{
        final ids=(jsonDecode(row['ingredient_entry_ids'] as String? ?? '[]') as List).whereType<int>();
        return ids.contains(entryId);
      }catch(_){return false;}
    }).toList();
  }
  Future<List<Map<String,Object?>>> observations({String query=''}) async {
    final search=SearchQuery.contains(query,const ['place','weather','condition','notes','observed_at']);
    return db.query('observations',where:search?.where,whereArgs:search?.arguments,orderBy:'observed_at DESC');
  }
  Future<int> saveObservation(Map<String,Object?> values,{int? id}) async {
    return db.transaction((txn)async{
      final plantId=values['plant_entry_id'];
      if(plantId!=null){
        if(plantId is! int)throw const FormatException('Ungültige Verknüpfung zum Materialeintrag.');
        final plant=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[plantId],limit:1);
        if(plant.isEmpty)throw StateError('Der verknüpfte Materialeintrag existiert nicht mehr.');
      }
      if(id==null)return txn.insert('observations',values);
      final changed=await txn.update('observations',values,where:'id=?',whereArgs:[id]);
      if(changed==0)throw StateError('Die Beobachtung existiert nicht mehr.');
      return id;
    });
  }
  Future<void> deleteObservation(int id) async {
    final rows=await db.query('observations',columns:['photos'],where:'id=?',whereArgs:[id],limit:1);
    await db.delete('observations',where:'id=?',whereArgs:[id]);
    if(rows.isNotEmpty)await _deletePhotoFiles(rows.first['photos'] as String?);
  }
  Future<List<Map<String,Object?>>> all({String? kind, String query = ''}) async {
    final clauses=<String>[]; final args=<Object?>[];
    if(kind!=null){clauses.add('kind=?');args.add(kind);}
    final search=SearchQuery.contains(query,const [
      'title','category','body','notes','tags','sources','intention','materials',
      'tradition','botanical_name','habitat','parts_used','properties','season',
    ]);
    if(search!=null){clauses.add(search.where);args.addAll(search.arguments);}
    return db.query('entries',where:clauses.isEmpty?null:clauses.join(' AND '),whereArgs:args.isEmpty?null:args,orderBy:'updated DESC');
  }
  Future<int> save(Map<String,Object?> m,{int? id}) async {
    m['updated']=DateTime.now().toIso8601String();
    if(id==null){m['created']=m['updated'];return await db.insert('entries',m);}
    await db.update('entries',m,where:'id=?',whereArgs:[id]);
    return id;
  }
  Future<int> saveEntryWithLinks(Map<String,Object?> values,{int? id,required List<int> linkedEntryIds,required List<int> sourceIds})async{
    values['updated']=DateTime.now().toIso8601String();
    return db.transaction((txn)async{
      final int savedId;
      if(id==null){
        values['created']=values['updated'];
        savedId=await txn.insert('entries',values);
      }else{
        final changed=await txn.update('entries',values,where:'id=?',whereArgs:[id]);
        if(changed==0)throw StateError('Der Archiveintrag existiert nicht mehr.');
        savedId=id;
      }
      final targets=linkedEntryIds.where((value)=>value!=savedId).toSet();
      for(final targetId in targets){
        final target=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[targetId],limit:1);
        if(target.isEmpty)throw StateError('Ein verknüpfter Archiveintrag existiert nicht mehr.');
      }
      final uniqueSources=sourceIds.toSet();
      for(final sourceId in uniqueSources){
        final source=await txn.query('sources',columns:['id'],where:'id=?',whereArgs:[sourceId],limit:1);
        if(source.isEmpty)throw StateError('Eine verknüpfte Quelle existiert nicht mehr.');
      }
      await txn.delete('entry_links',where:'source_id=? OR target_id=?',whereArgs:[savedId,savedId]);
      for(final targetId in targets){
        await txn.insert('entry_links',{'source_id':savedId,'target_id':targetId},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
      await txn.delete('source_links',where:"target_type='entry' AND target_id=?",whereArgs:[savedId]);
      for(final sourceId in uniqueSources){
        await txn.insert('source_links',{'source_id':sourceId,'target_type':'entry','target_id':savedId},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
      return savedId;
    });
  }
  Future<void> delete(int id) async {
    final rows=await db.query('entries',columns:['photos'],where:'id=?',whereArgs:[id],limit:1);
    await db.transaction((txn) async {
      await txn.delete('material_usage',where:'entry_id=?',whereArgs:[id]);
      await txn.delete('entry_links',where:'source_id=? OR target_id=?',whereArgs:[id,id]);
      await txn.delete('source_links',where:"target_type='entry' AND target_id=?",whereArgs:[id]);
      // Observations keep their notes and photos, but must not retain a dead entry ID.
      await txn.update('observations',{'plant_entry_id':null},where:'plant_entry_id=?',whereArgs:[id]);
      final recipes=await txn.query('recipes',columns:['id','ingredient_entry_ids']);
      for(final recipe in recipes){
        try{
          final ids=(jsonDecode(recipe['ingredient_entry_ids'] as String? ?? '[]') as List).whereType<int>().where((v)=>v!=id).toList();
          await txn.update('recipes',{'ingredient_entry_ids':jsonEncode(ids)},where:'id=?',whereArgs:[recipe['id']]);
        }catch(_){}
      }
      await txn.delete('entries',where:'id=?',whereArgs:[id]);
    });
    if(rows.isNotEmpty)await _deletePhotoFiles(rows.first['photos'] as String?);
  }
  Future<void> deletePhotoFiles(String? raw) => _deletePhotoFiles(raw);

  Future<void> _deletePhotoFiles(String? raw) async {
    if(raw==null||raw.isEmpty)return;
    try{
      final candidates=(jsonDecode(raw) as List).whereType<String>().toSet();
      final referenced=<String>{};
      for(final table in ['entries','observations']){
        final rows=await db.query(table,columns:['photos']);
        for(final row in rows){
          try{referenced.addAll((jsonDecode(row['photos'] as String? ?? '[]') as List).whereType<String>());}catch(_){}
        }
      }
      // Only delete files inside Compendium-managed photo folders. A corrupt
      // or manually edited database must never make cleanup delete arbitrary files.
      final documents=await getApplicationDocumentsDirectory();
      final managedRoots=['plant_photos','observation_photos','restored_photos']
        .map((name)=>p.normalize(p.absolute(p.join(documents.path,name)))).toList();
      for(final path in candidates.difference(referenced)){
        try{
          final normalized=p.normalize(p.absolute(path));
          if(!managedRoots.any((root)=>p.isWithin(root,normalized)))continue;
          final file=File(normalized);
          if(await file.exists())await file.delete();
        }catch(_){}
      }
    }catch(_){}
  }
  Future<List<Map<String,Object?>>> usageForEntry(int entryId)=>db.query('material_usage',where:'entry_id=?',whereArgs:[entryId],orderBy:'used_at DESC,id DESC');
  Future<int> addUsage(int entryId,{required String amount,required String note,required String usedAt})async{
    return db.transaction((txn)async{
      final entry=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[entryId],limit:1);
      if(entry.isEmpty)throw StateError('Der Materialeintrag existiert nicht mehr.');
      return txn.insert('material_usage',{'entry_id':entryId,'amount':amount,'note':note,'used_at':usedAt,'created':DateTime.now().toIso8601String()});
    });
  }
  Future<void> deleteUsage(int id)=>db.delete('material_usage',where:'id=?',whereArgs:[id]);
  Future<List<Map<String,Object?>>> linksFor(int id) async {
    return db.rawQuery('''SELECT e.* FROM entries e INNER JOIN entry_links l ON
      (l.source_id=? AND l.target_id=e.id) OR (l.target_id=? AND l.source_id=e.id)
      ORDER BY e.title COLLATE NOCASE''',[id,id]);
  }
  Future<void> setLinks(int id, List<int> targets) async {
    await db.transaction((txn) async {
      final source=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[id],limit:1);
      if(source.isEmpty)throw StateError('Der Archiveintrag existiert nicht mehr.');
      final uniqueTargets=targets.where((value)=>value!=id).toSet();
      for(final targetId in uniqueTargets){
        final target=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[targetId],limit:1);
        if(target.isEmpty)throw StateError('Ein verknüpfter Archiveintrag existiert nicht mehr.');
      }
      await txn.delete('entry_links',where:'source_id=? OR target_id=?',whereArgs:[id,id]);
      for(final target in uniqueTargets) {
        await txn.insert('entry_links',{'source_id':id,'target_id':target},
          conflictAlgorithm:ConflictAlgorithm.ignore);
      }
    });
  }
  Future<List<Map<String,Object?>>> allLinks() async {
    return db.rawQuery('''SELECT l.source_id,l.target_id,
      a.title AS source_title,b.title AS target_title,
      a.kind AS source_kind,b.kind AS target_kind
      FROM entry_links l JOIN entries a ON a.id=l.source_id
      JOIN entries b ON b.id=l.target_id ORDER BY a.title COLLATE NOCASE''');
  }
  Future<String> makeBackup() async {
    final rows=await db.query('entries',orderBy:'id ASC');
    final observationsRows=await db.query('observations',orderBy:'id ASC');
    final photoFiles=<String,String>{};
    for(final row in [...rows,...observationsRows]){
      final rawPhotos=row['photos'] as String?;
      if(rawPhotos==null||rawPhotos.isEmpty)continue;
      try{
        final paths=(jsonDecode(rawPhotos) as List).whereType<String>();
        for(final path in paths){
          if(photoFiles.containsKey(path))continue;
          final file=File(path);
          if(await file.exists())photoFiles[path]=base64Encode(await file.readAsBytes());
        }
      }catch(_){}
    }
    return const JsonEncoder.withIndent('  ').convert({
      'format':'COMPENDIUM_BACKUP','version':2,
      'created':DateTime.now().toIso8601String(),
      'entries':rows,'links':await db.query('entry_links'),
      'observations':observationsRows,'recipes':await db.query('recipes'),
      'sources':await db.query('sources'),'source_links':await db.query('source_links'),'material_usage':await db.query('material_usage'),
      'photo_files':photoFiles
    });
  }
  Future<int> restoreBackup(String raw) async {
    final decoded=jsonDecode(raw);
    if(!isValidCompendiumBackup(decoded)) {
      throw const FormatException('Das ist keine COMPENDIUM-Sicherungsdatei.');
    }
    final photoFiles=decoded['photo_files'] is Map
      ? Map<String,dynamic>.from(decoded['photo_files'] as Map) : <String,dynamic>{};
    // Decode every image before writing anything. A corrupt image must not
    // leave half of the backup's photos on disk.
    final referencedPhotoPaths=<String>{};
    for(final section in ['entries','observations']){
      final rows=decoded[section];
      if(rows is! List)continue;
      for(final row in rows){
        if(row is! Map||row['photos'] is! String)continue;
        final paths=jsonDecode(row['photos'] as String) as List;
        referencedPhotoPaths.addAll(paths.cast<String>());
      }
    }
    final decodedPhotoBytes=<String,List<int>>{};
    for(final item in photoFiles.entries){
      if(!referencedPhotoPaths.contains(item.key))continue;
      try{
        final bytes=base64Decode(item.value as String);
        if(bytes.isEmpty)throw const FormatException('Leere Bilddatei.');
        decodedPhotoBytes[item.key]=bytes;
      }on FormatException{
        throw FormatException('Ein Foto in der Sicherung ist beschädigt: ${item.key}');
      }
    }
    final restoredPaths=<String,String>{};
    final createdPhotoPaths=<String>[];
    try{
    if(decodedPhotoBytes.isNotEmpty){
      final root=await getApplicationDocumentsDirectory();
      final folder=Directory(p.join(root.path,'restored_photos'));
      await folder.create(recursive:true);
      for(final item in decodedPhotoBytes.entries){
        final oldName=p.basename(item.key);
        final safeName=oldName.isEmpty?'photo.jpg':oldName;
        final target=p.join(folder.path,DateTime.now().microsecondsSinceEpoch.toString()+'_'+restoredPaths.length.toString()+'_'+safeName);
        // Track the path before writing so even a partial write is cleaned up.
        createdPhotoPaths.add(target);
        await File(target).writeAsBytes(item.value,flush:true);
        restoredPaths[item.key]=target;
      }
    }
    List<Map<String,Object?>> prepareRows(dynamic source){
      if(source is! List)return <Map<String,Object?>>[];
      return source.whereType<Map>().map((item){
        final row=Map<String,Object?>.from(item);
        final rawPhotos=row['photos'];
        if(rawPhotos is String&&restoredPaths.isNotEmpty){
          try{
            final old=(jsonDecode(rawPhotos) as List).whereType<String>();
            row['photos']=jsonEncode(old.map((path)=>restoredPaths[path]).whereType<String>().toList());
          }catch(_){row['photos']='[]';}
        }else if(rawPhotos is String){row['photos']='[]';}
        return row;
      }).toList();
    }
    final entryRows=prepareRows(decoded['entries']);
    final observationRows=prepareRows(decoded['observations']);
    var count=0;
    await db.transaction((txn) async {
      final entryIds=<int,int>{}, recipeIds=<int,int>{}, sourceIds=<int,int>{};
      Future<int> merge(String table,Map<String,Object?> original,List<String> keys) async {
        final row=Map<String,Object?>.from(original);
        final oldId=row.remove('id');
        final clauses=<String>[],args=<Object?>[];
        for(final key in keys){clauses.add("COALESCE($key,'')=?");args.add(row[key]??'');}
        final existing=await txn.query(table,columns:['id'],where:clauses.join(' AND '),whereArgs:args,limit:1);
        final int id;
        if(existing.isNotEmpty){
          id=existing.first['id'] as int;
          await txn.update(table,row,where:'id=?',whereArgs:[id]);
        }else{
          id=await txn.insert(table,row);
        }
        if(oldId is int){
          if(table=='entries')entryIds[oldId]=id;
          if(table=='recipes')recipeIds[oldId]=id;
          if(table=='sources')sourceIds[oldId]=id;
        }
        return id;
      }
      for(final row in entryRows){
        if(row['title'] is! String||row['kind'] is! String)continue;
        await merge('entries',row,['title','kind','category','created']);
        count++;
      }
      if(decoded['recipes'] is List){
        for(final item in decoded['recipes']){
          if(item is! Map||item['title'] is! String||item['recipe_type'] is! String)continue;
          await merge('recipes',Map<String,Object?>.from(item),['title','recipe_type','created']);
        }
      }
      if(decoded['sources'] is List){
        for(final item in decoded['sources']){
          if(item is! Map||item['title'] is! String)continue;
          await merge('sources',Map<String,Object?>.from(item),['title','url','author','created']);
        }
      }
      for(final row in observationRows){
        if(row['observed_at'] is! String)continue;
        final copy=Map<String,Object?>.from(row)..remove('id');
        final oldPlantEntry=copy['plant_entry_id'];
        if(oldPlantEntry is int){
          // Never leave a restored observation pointing at an unrelated local ID.
          copy['plant_entry_id']=entryIds[oldPlantEntry];
        }else{
          copy['plant_entry_id']=null;
        }
        final where="COALESCE(observed_at,'')=? AND COALESCE(place,'')=? AND COALESCE(condition,'')=? AND COALESCE(notes,'')=?";
        final args=[row['observed_at']??'',row['place']??'',row['condition']??'',row['notes']??''];
        final existing=await txn.query('observations',columns:['id'],where:where,whereArgs:args,limit:1);
        if(existing.isEmpty){await txn.insert('observations',copy);}
        else{await txn.update('observations',copy,where:'id=?',whereArgs:[existing.first['id']]);}
      }
      for(final recipeId in recipeIds.values.toSet()){
        final rows=await txn.query('recipes',columns:['id','ingredient_entry_ids'],where:'id=?',whereArgs:[recipeId],limit:1);
        if(rows.isEmpty)continue;
        try{
          final old=(jsonDecode(rows.first['ingredient_entry_ids'] as String? ?? '[]') as List).whereType<int>();
          final mapped=old.map((id)=>entryIds[id]).whereType<int>().toSet().toList();
          await txn.update('recipes',{'ingredient_entry_ids':jsonEncode(mapped)},where:'id=?',whereArgs:[recipeId]);
        }catch(_){}
      }
      if(decoded['material_usage'] is List){
        for(final item in decoded['material_usage']){
          if(item is! Map)continue;
          final row=Map<String,Object?>.from(item), oldEntry=row['entry_id'];
          if(oldEntry is! int||!entryIds.containsKey(oldEntry)||row['used_at'] is! String)continue;
          final mappedEntry=entryIds[oldEntry]!;
          final duplicate=await txn.query('material_usage',columns:['id'],where:"entry_id=? AND used_at=? AND COALESCE(amount,'')=? AND COALESCE(note,'')=?",whereArgs:[mappedEntry,row['used_at'],row['amount']??'',row['note']??''],limit:1);
          if(duplicate.isEmpty){row.remove('id');row['entry_id']=mappedEntry;await txn.insert('material_usage',row);}
        }
      }
      if(decoded['links'] is List){
        for(final item in decoded['links']){
          if(item is! Map)continue;
          final oldA=item['source_id'],oldB=item['target_id'];
          if(oldA is! int||oldB is! int||!entryIds.containsKey(oldA)||!entryIds.containsKey(oldB))continue;
          final a=entryIds[oldA]!,b=entryIds[oldB]!;
          if(a!=b)await txn.insert('entry_links',{'source_id':a,'target_id':b},conflictAlgorithm:ConflictAlgorithm.ignore);
        }
      }
      if(decoded['source_links'] is List){
        for(final item in decoded['source_links']){
          if(item is! Map)continue;
          final oldSource=item['source_id'],oldTarget=item['target_id'],type=item['target_type'];
          if(oldSource is! int||oldTarget is! int||!sourceIds.containsKey(oldSource))continue;
          final target=type=='entry'?entryIds[oldTarget]:type=='recipe'?recipeIds[oldTarget]:null;
          if(target==null)continue;
          await txn.insert('source_links',{'source_id':sourceIds[oldSource]!, 'target_type':type, 'target_id':target},conflictAlgorithm:ConflictAlgorithm.ignore);
        }
      }
    });
    return count;
    } catch (_) {
      // If the database import or any file operation fails, remove only the
      // files created by this restore attempt and keep the original archive intact.
      for(final path in createdPhotoPaths){
        try{
          final file=File(path);
          if(await file.exists())await file.delete();
        }catch(_){}
      }
      rethrow;
    }
  }
}

