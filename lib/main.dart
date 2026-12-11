import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ArchiveDb.instance.init();
  compendiumDarkMode.value = await ArchiveDb.instance.loadDarkMode();
  runApp(const CompendiumApp());
}

class ArchiveDb {
  ArchiveDb._();
  static final instance = ArchiveDb._();
  Database? _db;
  Future<void> init() async {
    final path = p.join(await getDatabasesPath(), 'compendium.db');
    _db = await openDatabase(path, version: 13, onConfigure: (db) async {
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
    });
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
  Future<List<Map<String,Object?>>> recipes({String? type,String query=''}) async {final clauses=<String>[];final args=<Object>[];if(type!=null){clauses.add('recipe_type=?');args.add(type);}if(query.trim().isNotEmpty){clauses.add('(title LIKE ? OR purpose LIKE ? OR ingredients LIKE ? OR notes LIKE ? OR sources LIKE ?)');final q='%${query.trim()}%';args.addAll(List.filled(5,q));}return db.query('recipes',where:clauses.isEmpty?null:clauses.join(' AND '),whereArgs:args.isEmpty?null:args,orderBy:'updated DESC');}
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
    final q=query.trim();
    return db.query('sources',where:q.isEmpty?null:'(title LIKE ? OR author LIKE ? OR tradition LIKE ? OR notes LIKE ? OR original_text LIKE ? OR url LIKE ?)',whereArgs:q.isEmpty?null:List.filled(6,'%$q%'),orderBy:'updated DESC');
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
  Future<List<Map<String,Object?>>> observations() => db.query('observations',orderBy:'observed_at DESC');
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
    final clauses=<String>[]; final args=<Object>[];
    if(kind!=null){clauses.add('kind=?');args.add(kind);}
    if(query.trim().isNotEmpty){clauses.add('(title LIKE ? OR category LIKE ? OR body LIKE ? OR notes LIKE ? OR tags LIKE ? OR sources LIKE ? OR intention LIKE ? OR materials LIKE ? OR tradition LIKE ? OR botanical_name LIKE ? OR habitat LIKE ? OR parts_used LIKE ? OR properties LIKE ? OR season LIKE ?)');final q='%${query.trim()}%';args.addAll(List.filled(14,q));}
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

bool isValidCompendiumBackup(dynamic decoded) {
  if(decoded is! Map || decoded['format']!='COMPENDIUM_BACKUP' || decoded['entries'] is! List)return false;
  if(decoded['version']!=null && decoded['version'] is! int)return false;
  bool validRows(String key,List<String> requiredStrings,{List<String> requiredInts=const []}) {
    final value=decoded[key];
    if(value==null)return true; // Older backup versions may omit later sections.
    if(value is! List)return false;
    for(final item in value){
      if(item is! Map)return false;
      for(final field in requiredStrings){
        if(item[field] is! String || (field=='title' && (item[field] as String).trim().isEmpty))return false;
      }
      for(final field in requiredInts){
        if(item[field] is! int)return false;
      }
    }
    return true;
  }
  if(!validRows('entries',['title','kind']))return false;
  if(!validRows('observations',['observed_at']))return false;
  bool validPhotoLists(String key){
    final rows=decoded[key];
    if(rows==null)return true;
    if(rows is! List)return false;
    for(final row in rows){
      if(row is! Map||row['photos']==null)continue;
      if(row['photos'] is! String)return false;
      try{
        final paths=jsonDecode(row['photos'] as String);
        if(paths is! List||paths.any((path)=>path is! String||path.isEmpty))return false;
      }catch(_){return false;}
    }
    return true;
  }
  if(!validPhotoLists('entries')||!validPhotoLists('observations'))return false;
  if(!validRows('recipes',['title','recipe_type']))return false;
  if(!validRows('sources',['title']))return false;
  if(!validRows('links',[],requiredInts:['source_id','target_id']))return false;
  if(!validRows('source_links',['target_type'],requiredInts:['source_id','target_id']))return false;
  if(!validRows('material_usage',['used_at'],requiredInts:['entry_id']))return false;
  final photos=decoded['photo_files'];
  if(photos!=null){
    if(photos is! Map)return false;
    for(final item in photos.entries){
      if(item.key is! String || (item.key as String).isEmpty || item.value is! String)return false;
    }
  }
  return true;
}

List<String> removedPhotoPaths(Iterable<String> before,Iterable<String> after) =>
    before.toSet().difference(after.toSet()).toList();

final ValueNotifier<bool> compendiumDarkMode = ValueNotifier<bool>(true);

class C {
  static bool get dark => compendiumDarkMode.value;
  static Color get black => dark ? const Color(0xFF07090F) : const Color(0xFFF2E8D5);
  static Color get navy => dark ? const Color(0xFF101A2B) : const Color(0xFFE8D9BE);
  static Color get panel => dark ? const Color(0xFF121E31) : const Color(0xFFF8EFDF);
  static Color get blue => dark ? const Color(0xFF8C9EB5) : const Color(0xFF8B765B);
  static Color get gold => dark ? const Color(0xFFC9A86A) : const Color(0xFFA77B3E);
  static Color get paleGold => dark ? const Color(0xFFE2C88D) : const Color(0xFF795629);
  static Color get cream => dark ? const Color(0xFFF0E6D2) : const Color(0xFF3D3025);
  static Color get muted => dark ? const Color(0xFFB8AD9B) : const Color(0xFF786A58);
  static Color get gradientStart => dark ? const Color(0xFF1A2941) : const Color(0xFFF3E6CC);
  static Color get gradientEnd => dark ? const Color(0xFF080F1B) : const Color(0xFFE7D7B8);
  static Color get deepShadow => dark ? const Color(0xFF050A12) : const Color(0xFFD8C5A3);
  static Color get tileStart => dark ? const Color(0xFF1B2940) : const Color(0xFFF7EBD4);
  static Color get tileEnd => dark ? const Color(0xFF080F1D) : const Color(0xFFE9D9B9);
  static Color get nightTop => dark ? const Color(0xFF172943) : const Color(0xFFEADBBF);
  static Color get nightMiddle => dark ? const Color(0xFF080E19) : const Color(0xFFF5EAD6);
  static Color get nightBottom => dark ? const Color(0xFF05080F) : const Color(0xFFE4D1AE);
  static Color get moon => dark ? const Color(0xFFE7D5A5) : const Color(0xFFB78D4D);
  static Color get tree => dark ? const Color(0xFF07111B) : const Color(0xFF6D624B);
  static Color get house => dark ? const Color(0xFF101A27) : const Color(0xFF8D7656);
  static Color get warmGlow => dark ? const Color(0xFFE0A85B) : const Color(0xFFB67B37);
  static Color get cardStart => dark ? const Color(0xFF17243A) : const Color(0xFFF6EBD5);
  static Color get cardEnd => dark ? const Color(0xFF0B111D) : const Color(0xFFE9D9BD);
  static Color get cardDeep => dark ? const Color(0xFF090F1B) : const Color(0xFFF0E3CA);
  static Color get pageTop => dark ? const Color(0xFF0D1727) : const Color(0xFFF7EEDC);
  static String get headingFont => GoogleFonts.cormorantGaramond(fontStyle:FontStyle.italic).fontFamily ?? 'Cormorant Garamond';
  static List<Shadow> get headingGlow => [Shadow(color:gold.withValues(alpha:.62),blurRadius:7,offset:Offset.zero)];
}
const kinds=['Ritual','Material','Öl / Flüssigkeit','DIY / Projekt','Wissen','Import','Journal'];
const inventoryStates=['Unbekannt','Besitze ich','Teilweise vorhanden','Aufgebraucht','Möchte ich haben'];
const entryStatuses=['Gesammelt','Zu prüfen','Ausgearbeitet','Ins Grimoire übertragen','Durchgeführt','Geplant','In Arbeit','Abgeschlossen'];
const materialGroups=['Pflanzen & Kräuter','Gewürze & Samen','Blüten, Wurzeln & Rinden','Harze, Moose & Pilze','Bäume, Hölzer & Rinden','Kerzen, Wachs & Dochte','Kerzenfarben','Steine & Mineralien','Heilsteine & Kristalle','Metalle & Fundstücke','Erde, Sand & Ton','Friedhofserde & besondere Erden','Wasserarten & Ritualwasser','Asche, Kohle & Rauch','Öle & Ölmischungen','Salze & Salzmischungen','Räucherwerk & Räuchermischungen','Spelljars & Zaubergläser','Spinnen & Spinnennetze','Spinnweben & Spinnennetze','Insekten & Häutungen','Tote Insekten & Spinnen','Federn, Eier & Nester','Knochen, Zähne & Geweih','Fell, Haare & Häute','Krallen, Schuppen & Panzer','Körperflüssigkeiten','Blut & Menstruationsblut','Speichel, Tränen & Schweiß','Urin & weitere Ausscheidungen','Haare, Nägel & persönliche Rückstände','Stoffe, Fäden & Papier','Persönliche Gegenstände','Wetter & Naturphänomene','Sonstiges'];

class CompendiumApp extends StatelessWidget {
  const CompendiumApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: compendiumDarkMode,
    builder: (context, isDark, _) => MaterialApp(
      title:'COMPENDIUM',
      debugShowCheckedModeBanner:false,
      theme: _buildTheme(isDark),
      home: const Shell(),
    ),
  );

  ThemeData _buildTheme(bool isDark) {
    final brightness = isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: C.gold, onPrimary: isDark ? C.black : Colors.white,
      secondary: C.blue, onSecondary: C.black,
      error: isDark ? Color(0xFFFF8A80) : const Color(0xFF9B2C20),
      onError: Colors.white,
      surface: C.panel, onSurface: C.cream,
    );
    return ThemeData(
      brightness: brightness,
      useMaterial3:true,
      colorScheme:scheme,
      scaffoldBackgroundColor:C.black,
      appBarTheme:AppBarTheme(
        backgroundColor:C.black,foregroundColor:C.cream,
        centerTitle:false,elevation:0,
        titleTextStyle:TextStyle(color:C.paleGold,fontSize:21,
          fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontWeight:FontWeight.w500,letterSpacing:1.1)),
      cardTheme:CardThemeData(
        color:C.panel,elevation:0,
        shape:RoundedRectangleBorder(
          borderRadius:BorderRadius.circular(15),
          side:BorderSide(color:C.gold.withValues(alpha:.48),width:.8))),
      dividerTheme:DividerThemeData(color:C.gold.withValues(alpha:.25)),
      textTheme:GoogleFonts.ebGaramondTextTheme(TextTheme(
        headlineMedium:TextStyle(color:C.paleGold,fontSize:28,
          fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontWeight:FontWeight.w400,letterSpacing:1.2),
        titleLarge:TextStyle(color:C.paleGold,fontSize:20,
          fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontWeight:FontWeight.w500),
        titleMedium:TextStyle(color:C.cream,fontSize:16),
        bodyLarge:TextStyle(color:C.cream,fontSize:15),
        bodyMedium:TextStyle(color:C.muted,fontSize:13))),
      inputDecorationTheme:InputDecorationTheme(
        filled:true,fillColor:C.navy,
        labelStyle:TextStyle(color:C.paleGold),
        hintStyle:TextStyle(color:C.blue.withValues(alpha:.8)),
        prefixIconColor:C.gold,
        contentPadding:EdgeInsets.symmetric(horizontal:15,vertical:14),
        enabledBorder:OutlineInputBorder(
          borderRadius:BorderRadius.circular(13),
          borderSide:BorderSide(color:C.gold.withValues(alpha:.35))),
        focusedBorder:OutlineInputBorder(
          borderRadius:BorderRadius.circular(13),
          borderSide:BorderSide(color:C.gold,width:1.2)),
        border:OutlineInputBorder(borderRadius:BorderRadius.circular(13))),
      navigationBarTheme:NavigationBarThemeData(
        backgroundColor:C.navy,
        indicatorColor:C.gold.withValues(alpha:.16),
        labelTextStyle:WidgetStatePropertyAll(
          TextStyle(color:C.cream,fontSize:11,fontWeight:FontWeight.w500)),
        iconTheme:WidgetStateProperty.resolveWith((states)=>
          IconThemeData(color:states.contains(WidgetState.selected)?C.paleGold:C.blue,size:22))),
      chipTheme:ChipThemeData(
        backgroundColor:C.navy,selectedColor:C.gold.withValues(alpha:.2),
        side:BorderSide(color:C.gold.withValues(alpha:.4)),
        labelStyle:TextStyle(color:C.cream)),
      snackBarTheme:SnackBarThemeData(
        backgroundColor:C.panel,contentTextStyle:TextStyle(color:C.cream)),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(
        backgroundColor:C.gold,foregroundColor:isDark?C.black:Colors.white,
        textStyle:GoogleFonts.montserrat(fontWeight:FontWeight.w600),
        padding:EdgeInsets.symmetric(horizontal:20,vertical:14),
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24)))),
      outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(
        foregroundColor:C.paleGold,textStyle:GoogleFonts.montserrat(fontWeight:FontWeight.w500),side:BorderSide(color:C.gold),
        shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(22)))),
    );
  }
}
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
        NavigationDestination(icon:Icon(Icons.nightlight_round),label:'Start'),
        NavigationDestination(icon:Icon(Icons.menu_book),label:'Sammlung'),
        NavigationDestination(icon:Icon(Icons.download),label:'Import'),
        NavigationDestination(icon:Icon(Icons.edit_note),label:'Journal'),
        NavigationDestination(icon:Icon(Icons.settings),label:'Mehr')]));
}

class OrnamentalDivider extends StatelessWidget {
  OrnamentalDivider({super.key});
  @override Widget build(BuildContext context)=>Row(children:[
    Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.45))),
    Padding(padding:EdgeInsets.symmetric(horizontal:10),
      child:Text('✦  ☾  ✦',style:TextStyle(color:C.gold,fontSize:13,letterSpacing:2))),
    Expanded(child:Container(height:1,color:C.gold.withValues(alpha:.45))),
  ]);
}

class LunarPhaseData {
  final double elongation,illumination,ageDays; final bool waxing; final String name;
  const LunarPhaseData(this.elongation,this.illumination,this.ageDays,this.waxing,this.name);
  factory LunarPhaseData.now()=>LunarPhaseData.calculate(DateTime.now().toUtc());
  factory LunarPhaseData.calculate(DateTime date) {
    final jd=date.millisecondsSinceEpoch/86400000.0+2440587.5,d=jd-2451545.0;
    double rad(double v)=>v*math.pi/180;
    double norm(double v)=>((v%360)+360)%360;
    final D=norm(297.8501921+12.190749117*d),M=norm(357.5291092+0.98560028*d),mp=norm(134.9633964+13.06499295*d);
    final c=6.289*math.sin(rad(mp))-2.100*math.sin(rad(M))+1.274*math.sin(rad(2*D-mp))+0.658*math.sin(rad(2*D))+0.214*math.sin(rad(2*mp))+0.110*math.sin(rad(D));
    final e=norm(D+c),illumination=((1-math.cos(rad(e)))/2).clamp(0.0,1.0).toDouble(),age=e/360*29.530588853;
    const names=['Neumond','Zunehmende Sichel','Erstes Viertel','Zunehmender Mond','Vollmond','Abnehmender Mond','Letztes Viertel','Abnehmende Sichel'];
    return LunarPhaseData(e,illumination,age,e<180,names[(e/45).round()%8]);
  }
}
class MoonPhaseCard extends StatefulWidget {
  const MoonPhaseCard({super.key});
  @override State<MoonPhaseCard> createState()=>_MoonPhaseCardState();
}
class _MoonPhaseCardState extends State<MoonPhaseCard> {
  late LunarPhaseData phase=LunarPhaseData.now(); Timer? timer;
  @override void initState(){super.initState();timer=Timer.periodic(Duration(minutes:15),(_){if(mounted)setState(()=>phase=LunarPhaseData.now());});}
  @override void dispose(){timer?.cancel();super.dispose();}
  @override Widget build(BuildContext context){
    final percent=(phase.illumination*100).round();
    return Container(margin:EdgeInsets.only(bottom:19),padding:const EdgeInsets.fromLTRB(16,14,16,14),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(19),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.gradientStart,C.gradientEnd]),border:Border.all(color:C.gold.withValues(alpha:.68),width:1.1)),
      child:Row(children:[
        SizedBox(width:76,height:76,child:CustomPaint(painter:MoonDiskPainter(elongation:phase.elongation))),
        SizedBox(width:15),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('DER MOND HEUTE',style:TextStyle(color:C.blue,fontSize:10,letterSpacing:1.8,fontWeight:FontWeight.w600)),
          SizedBox(height:3),
          Text(phase.name,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),
          SizedBox(height:2),
          Text('$percent % beleuchtet · ${phase.waxing?'zunehmend':'abnehmend'}',style:TextStyle(color:C.cream,fontSize:12)),
          SizedBox(height:7),
          ClipRRect(borderRadius:BorderRadius.circular(5),child:LinearProgressIndicator(value:phase.illumination,minHeight:5,backgroundColor:C.blue.withValues(alpha:.22),valueColor:AlwaysStoppedAnimation<Color>(C.paleGold))),
          SizedBox(height:4),
          Text('Mondalter: ${phase.ageDays.toStringAsFixed(1)} Tage',style:TextStyle(color:C.blue,fontSize:10)),
        ])),SizedBox(width:4),Text('✧',style:TextStyle(color:C.gold,fontSize:18)),
      ]));
  }
}
class MoonDiskPainter extends CustomPainter {
  final double elongation; MoonDiskPainter({required this.elongation});
  @override void paint(Canvas canvas,Size size){
    final r=math.min(size.width,size.height)/2-3,center=Offset(size.width/2,size.height/2);
    canvas.drawCircle(center,r,Paint()..color=C.deepShadow);
    final e=elongation*math.pi/180,tx=center.dx+r*(elongation<=180?math.cos(e):-math.cos(e));
    final lit=Path()..moveTo(center.dx,center.dy-r)..cubicTo(tx,center.dy-r*.55,tx,center.dy+r*.55,center.dx,center.dy+r);
    if(elongation<=180){lit.cubicTo(center.dx+r,center.dy+r*.72,center.dx+r,center.dy-r*.72,center.dx,center.dy-r);}
    else{lit.cubicTo(center.dx-r,center.dy+r*.72,center.dx-r,center.dy-r*.72,center.dx,center.dy-r);}
    canvas.save();canvas.clipPath(Path()..addOval(Rect.fromCircle(center:center,radius:r)));
    canvas.drawPath(lit,Paint()..color=C.moon);canvas.restore();
    canvas.drawCircle(center,r,Paint()..color=C.gold.withValues(alpha:.8)..style=PaintingStyle.stroke..strokeWidth=1.1);
  }
  @override bool shouldRepaint(covariant MoonDiskPainter old)=>old.elongation!=elongation;
}

class GrimoireTile extends StatelessWidget {
  final String title; final IconData icon; final VoidCallback onTap;
  const GrimoireTile({super.key,required this.title,required this.icon,required this.onTap});
  @override Widget build(BuildContext context)=>Material(
    color:Colors.transparent,
    child:InkWell(
      borderRadius:BorderRadius.circular(17),onTap:onTap,
      child:Container(
        decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(17),
          gradient:LinearGradient(
            begin:Alignment.topLeft,end:Alignment.bottomRight,
            colors:[C.tileStart,C.tileEnd]),
          border:Border.all(color:C.gold.withValues(alpha:.8),width:1.15),
          boxShadow:[BoxShadow(color:Colors.black.withValues(alpha:.35),blurRadius:12,offset:Offset(0,5))]),
        child:Stack(children:[
          Positioned.fill(child:CustomPaint(painter:TileFiligreePainter())),
          Positioned(top:7,left:0,right:0,child:Center(
            child:Text('✧  ❧  ✧',style:TextStyle(color:C.gold.withValues(alpha:.72),fontSize:11)))),
          Center(child:Padding(
            padding:EdgeInsets.symmetric(horizontal:6,vertical:18),
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              Icon(icon,color:C.paleGold,size:32),
              SizedBox(height:12),
              Text(title,textAlign:TextAlign.center,
                style:TextStyle(color:C.cream,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:14,
                  height:1.18,fontWeight:FontWeight.w500)),
            ]))),
          Positioned(bottom:5,left:0,right:0,child:Center(
            child:Text('✦',style:TextStyle(color:C.gold.withValues(alpha:.8),fontSize:10)))),
        ]),
      ),
    ),
  );
}

class TileFiligreePainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size) {
    final p=Paint()..color=C.gold.withValues(alpha:.62)..style=PaintingStyle.stroke..strokeWidth=1;
    final path=Path()
      ..moveTo(8,28)..cubicTo(8,10,20,8,28,8)
      ..moveTo(size.width-8,28)..cubicTo(size.width-8,10,size.width-20,8,size.width-28,8)
      ..moveTo(8,size.height-28)..cubicTo(8,size.height-10,20,size.height-8,28,size.height-8)
      ..moveTo(size.width-8,size.height-28)..cubicTo(size.width-8,size.height-10,size.width-20,size.height-8,size.width-28,size.height-8);
    canvas.drawPath(path,p);
    final dot=Paint()..color=C.gold.withValues(alpha:.8);
    canvas.drawCircle(Offset(10,10),1.6,dot);
    canvas.drawCircle(Offset(size.width-10,10),1.6,dot);
    canvas.drawCircle(Offset(10,size.height-10),1.6,dot);
    canvas.drawCircle(Offset(size.width-10,size.height-10),1.6,dot);
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

class NightGardenPainter extends CustomPainter {
  @override void paint(Canvas canvas,Size size) {
    final rect=Offset.zero&size;
    canvas.drawRect(rect,Paint()..shader=LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[C.nightTop,C.nightMiddle,C.nightBottom]).createShader(rect));
    final moon=Paint()..color=C.moon.withValues(alpha:.9);
    canvas.drawCircle(Offset(size.width*.78,size.height*.23),27,moon);
    canvas.drawCircle(Offset(size.width*.80,size.height*.20),25,Paint()..color=C.cardStart);
    final stars=Paint()..color=C.paleGold.withValues(alpha:.9);
    for(final pt in [Offset(.12,.18),Offset(.25,.12),Offset(.44,.2),Offset(.61,.1),Offset(.91,.17),Offset(.86,.34),Offset(.2,.34)]) {
      final c=Offset(size.width*pt.dx,size.height*pt.dy);
      canvas.drawCircle(c,1.7,stars);
      canvas.drawLine(c-Offset(4,0),c+const Offset(4,0),stars..strokeWidth=.7);
      canvas.drawLine(c-Offset(0,4),c+const Offset(0,4),stars);
    }
    final trees=Paint()..color=C.tree;
    void tree(double x,double y,double h) {
      final w=h*.42;
      final path=Path()..moveTo(x,y-h)..lineTo(x-w*.55,y-h*.55)..lineTo(x-w*.24,y-h*.55)
        ..lineTo(x-w*.8,y-h*.12)..lineTo(x-w*.3,y-h*.12)..lineTo(x-w,y)
        ..lineTo(x+w,y)..lineTo(x+w*.3,y-h*.12)..lineTo(x+w*.8,y-h*.12)
        ..lineTo(x+w*.24,y-h*.55)..lineTo(x+w*.55,y-h*.55)..close();
      canvas.drawPath(path,trees);
    }
    for(var i=0;i<8;i++){tree(size.width*(i/7),size.height*.58,55+(i%3)*17);}
    final house=Paint()..color=C.house;
    final hx=size.width*.38, hy=size.height*.43;
    canvas.drawRect(Rect.fromLTWH(hx,hy,88,68),house);
    final roof=Path()..moveTo(hx-12,hy+5)..lineTo(hx+44,hy-38)..lineTo(hx+101,hy+5)..close();
    canvas.drawPath(roof,Paint()..color=C.deepShadow);
    final glow=Paint()..color=C.warmGlow.withValues(alpha:.85);
    canvas.drawRect(Rect.fromLTWH(hx+15,hy+23,13,19),glow);
    canvas.drawRect(Rect.fromLTWH(hx+58,hy+23,13,19),glow);
    // Warm lantern and a small seated cat silhouette in the moonlit garden.
    final lanternX=size.width*.13, lanternY=size.height*.43;
    canvas.drawCircle(Offset(lanternX,lanternY+14),24,
      Paint()..color=Color(0xFFE3A64D).withValues(alpha:.12)..maskFilter=const MaskFilter.blur(BlurStyle.normal,13));
    final lantern=Paint()..color=Color(0xFF172235);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(lanternX-12,lanternY,24,31),Radius.circular(5)),lantern);
    canvas.drawRect(Rect.fromLTWH(lanternX-9,lanternY+6,18,18),glow);
    final lanternLine=Paint()..color=C.gold..style=PaintingStyle.stroke..strokeWidth=1.5;
    canvas.drawArc(Rect.fromLTWH(lanternX-8,lanternY-10,16,16),math.pi,math.pi, false,lanternLine);
    canvas.drawLine(Offset(lanternX-15,lanternY+32),Offset(lanternX+15,lanternY+32),lanternLine);
    final cat=Paint()..color=const Color(0xFF050911);
    final cx=size.width*.67, cy=size.height*.56;
    canvas.drawOval(Rect.fromCenter(center:Offset(cx,cy+14),width:38,height:31),cat);
    canvas.drawCircle(Offset(cx,cy-5),15,cat);
    final ears=Path()..moveTo(cx-13,cy-13)..lineTo(cx-11,cy-31)..lineTo(cx-1,cy-18)
      ..moveTo(cx+2,cy-18)..lineTo(cx+13,cy-31)..lineTo(cx+14,cy-11);
    canvas.drawPath(ears,cat);
    final tail=Path()..moveTo(cx+14,cy+20)..cubicTo(cx+39,cy+20,cx+33,cy-4,cx+23,cy+2);
    canvas.drawPath(tail,Paint()..color=const Color(0xFF050911)..style=PaintingStyle.stroke..strokeWidth=5..strokeCap=StrokeCap.round);
    final flower=Paint()..color=Color(0xFF8F72A9).withValues(alpha:.85);
    for(var i=0;i<5;i++){
      final x=size.width*(.08+i*.035), y=size.height*(.62+(i%2)*.025);
      canvas.drawCircle(Offset(x,y),2.5,flower);
      canvas.drawCircle(Offset(x+3,y-3),2,flower);
    }
    final gold=Paint()..color=C.gold.withValues(alpha:.8)..style=PaintingStyle.stroke..strokeWidth=1;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(1,1,size.width-2,size.height-2),Radius.circular(20)),gold);
    final vines=Paint()..color=C.gold.withValues(alpha:.75)..style=PaintingStyle.stroke..strokeWidth:1.5;
    for(final side in [0.0,1.0]){
      final x=side==0?12.0:size.width-12;
      final path=Path()..moveTo(x,size.height*.15)..quadraticBezierTo(x+(side==0?18:-18),size.height*.24,x,size.height*.34)
        ..quadraticBezierTo(x+(side==0?18:-18),size.height*.43,x,size.height*.52);
      canvas.drawPath(path,vines);
      for(var i=0;i<3;i++){
        final y=size.height*(.2+i*.13);
        canvas.drawOval(Rect.fromCenter(center:Offset(x+(side==0?8:-8),y),width:8,height:15),
          Paint()..color=C.gold.withValues(alpha:.58));
      }
    }
  }
  @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}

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
            Text('Mein Grimoire',textAlign:TextAlign.center,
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
                hintText:'Suche in deinem Grimoire ...',
                prefixIcon:const Icon(Icons.search),
                suffixIcon:IconButton(tooltip:'Archiv durchsuchen',onPressed:openSearch,
                  icon:const Icon(Icons.tune)))),
          ]),
        )),
      ),
      SizedBox(height:16),
      MoonPhaseCard(),
      SizedBox(height:20),
      Row(children:[
        Expanded(child:Text('DEIN PERSÖNLICHES ARCHIV',
          style:TextStyle(color:C.paleGold,fontSize:12,letterSpacing:1.7,fontWeight:FontWeight.w600))),
        Text('✧  ☾  ✧',style:TextStyle(color:C.gold.withValues(alpha:.9),fontSize:17)),
      ]),
      const SizedBox(height:12),
      GridView.count(
        crossAxisCount:3,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
        crossAxisSpacing:10,mainAxisSpacing:12,childAspectRatio:.83,
        children:[
          GrimoireTile(title:'Ritual-\nbibliothek',icon:Icons.auto_awesome,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'Ritual')))),
          GrimoireTile(title:'Material-\nlexikon',icon:Icons.eco,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const MaterialLexiconPage()))),
          GrimoireTile(title:'Rezept-\nverwaltung',icon:Icons.receipt_long,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const RecipePage()))),
          GrimoireTile(title:'Werkstatt &\nDIY-Projekte',icon:Icons.handyman,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'DIY / Projekt')))),
          GrimoireTile(title:'Wissen',icon:Icons.menu_book,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage(filter:'Wissen')))),
          GrimoireTile(title:'Magisches\nJournal',icon:Icons.edit_note,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const JournalPage()))),
          GrimoireTile(title:'Quellen- &\nÜberlieferungsarchiv',icon:Icons.library_books,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SourceArchivePage()))),
          GrimoireTile(title:'Online-\nRecherche',icon:Icons.travel_explore,
            onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const OnlineResearchPage()))),
        ],
      ),
      const SizedBox(height:14),
      Row(children:[
        Expanded(child:OutlinedButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ObservationDiaryPage())),
          icon:const Icon(Icons.nature_people_outlined,size:17),label:const Text('Sammel- & Beobachtungstagebuch'))),
      ]),
      const SizedBox(height:10),
      Row(children:[
        Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const StockOverviewPage())),icon:const Icon(Icons.inventory_2_outlined,size:17),label:const Text('Vorratsübersicht'))),
        const SizedBox(width:9),
        Expanded(child:OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ReplenishmentPage())),icon:const Icon(Icons.shopping_basket_outlined,size:17),label:const Text('Nachfüllliste'))),
      ]),
      const SizedBox(height:17),
      const OrnamentalDivider(),
      const SizedBox(height:15),
      Row(children:[
        Expanded(child:OutlinedButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CollectionPage())),
          icon:const Icon(Icons.collections_bookmark_outlined,size:17),label:const Text('Meine Sammlung'))),
        const SizedBox(width:10),
        Expanded(child:FilledButton.icon(
          onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage())),
          icon:Icon(Icons.add,size:18),label:const Text('Neuer Eintrag'))),
      ]),
      SizedBox(height:13),
      Center(child:Text('✦  Bewahre Wissen. Entdecke Zusammenhänge.  ✦',
        textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:10,letterSpacing:.5))),
    ],
  );
}

class MaterialUsagePage extends StatefulWidget {
  final int entryId; final String title;
  const MaterialUsagePage({super.key,required this.entryId,required this.title});
  @override State<MaterialUsagePage> createState()=>_MaterialUsagePageState();
}
class _MaterialUsagePageState extends State<MaterialUsagePage> {
  final amount=TextEditingController(),note=TextEditingController();
  DateTime usedAt=DateTime.now();
  late Future<List<Map<String,Object?>>> future;
  @override void initState(){super.initState();future=ArchiveDb.instance.usageForEntry(widget.entryId);}
  @override void dispose(){amount.dispose();note.dispose();super.dispose();}
  Future<void> refresh()async{setState(()=>future=ArchiveDb.instance.usageForEntry(widget.entryId));}
  Future<void> add()async{
    if(amount.text.trim().isEmpty&&note.text.trim().isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte Menge oder Notiz eintragen.')));return;
    }
    await ArchiveDb.instance.addUsage(widget.entryId,amount:amount.text.trim(),note:note.text.trim(),usedAt:usedAt.toIso8601String());
    amount.clear();note.clear();await refresh();
  }
  String dateLabel(String raw){final d=DateTime.tryParse(raw)?.toLocal();if(d==null)return raw;return '${d.day.toString().padLeft(2,'0')}.${d.month.toString().padLeft(2,'0')}.${d.year}';}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Verbrauchshistorie')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.all(15),children:[
        Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(widget.title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
            const SizedBox(height:5),Text('Halte fest, wann und wie viel du verbrauchst.',style:TextStyle(color:C.blue,fontSize:12)),
          ])),
        const SizedBox(height:14),
        Text('Verbrauch eintragen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
        TextField(controller:amount,decoration:const InputDecoration(labelText:'Verbrauchte Menge (z. B. 10 g, 2 Stück, ein Glas)')),
        const SizedBox(height:9),
        OutlinedButton.icon(onPressed:()async{final picked=await showDatePicker(context:context,initialDate:usedAt,firstDate:DateTime(2000),lastDate:DateTime.now().add(const Duration(days:365)));if(picked!=null&&mounted)setState(()=>usedAt=picked);},icon:const Icon(Icons.calendar_today),label:Text('Datum: ${dateLabel(usedAt.toIso8601String())}')),
        const SizedBox(height:9),
        TextField(controller:note,minLines:2,maxLines:4,decoration:const InputDecoration(labelText:'Notiz (optional)',hintText:'Wofür verwendet? Besonderheiten?')),
        const SizedBox(height:10),
        FilledButton.icon(onPressed:add,icon:const Icon(Icons.add),label:const Text('Verbrauch speichern')),
        const SizedBox(height:20),const OrnamentalDivider(),const SizedBox(height:12),
        Text('Bisheriger Verbrauch',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
        FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
          if(snapshot.connectionState==ConnectionState.waiting)return const Padding(padding:EdgeInsets.all(16),child:Center(child:CircularProgressIndicator()));
          if(snapshot.hasError)return Text('Verlauf konnte nicht geladen werden: ${snapshot.error}');
          final rows=snapshot.data??[];
          if(rows.isEmpty)return Padding(padding:const EdgeInsets.symmetric(vertical:18),child:Text('Noch kein Verbrauch dokumentiert.',style:TextStyle(color:C.blue)));
          return Column(children:rows.map((row)=>Card(child:ListTile(
            leading:Icon(Icons.remove_circle_outline,color:C.paleGold),
            title:Text((row['amount'] as String? ?? '').trim().isEmpty?'Verbrauch':row['amount'] as String,style:TextStyle(color:C.paleGold)),
            subtitle:Text('${dateLabel(row['used_at'] as String)}${(row['note'] as String? ?? '').trim().isEmpty?'':' · ${row['note']}'}',style:TextStyle(color:C.blue,fontSize:12)),
            trailing:IconButton(tooltip:'Eintrag löschen',icon:const Icon(Icons.delete_outline),onPressed:()async{await ArchiveDb.instance.deleteUsage(row['id'] as int);await refresh();}),
          ))).toList());
        })
      ])
    )
  );
}

class StockOverviewPage extends StatefulWidget {
  const StockOverviewPage({super.key});
  @override State<StockOverviewPage> createState()=>_StockOverviewPageState();
}
class _StockOverviewPageState extends State<StockOverviewPage> {
  late Future<List<Map<String,Object?>>> future;
  @override void initState(){super.initState();future=_load();}
  Future<List<Map<String,Object?>>> _load() async {
    final rows=await ArchiveDb.instance.all(kind:'Material');
    return rows;
  }
  Future<void> refresh()async{setState(()=>future=_load());}
  Widget group(String title,String subtitle,IconData icon,List<Map<String,Object?>> rows) {
    return Container(margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(13),
      decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.35))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Icon(icon,color:C.paleGold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
          Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
        ])),Text('${rows.length}',style:TextStyle(color:C.gold,fontSize:20,fontWeight:FontWeight.w600))]),
        if(rows.isEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text('Keine Einträge in diesem Bereich.',style:TextStyle(color:C.muted,fontSize:12)))
        else ...[
          const Divider(),
          ...rows.map((row)=>ListTile(
            contentPadding:EdgeInsets.zero,
            title:Text(row['title'] as String? ?? 'Ohne Titel',style:TextStyle(color:C.cream)),
            subtitle:Text([
              if((row['category'] as String? ?? '').trim().isNotEmpty)row['category'] as String,
              if((row['quantity'] as String? ?? '').trim().isNotEmpty)'Menge: ${row['quantity']}',
              if((row['reorder_note'] as String? ?? '').trim().isNotEmpty)'Nachfüllen: ${row['reorder_note']}',
            ].join(' · '),style:TextStyle(color:C.blue,fontSize:11)),
            trailing:const Icon(Icons.chevron_right,color:C.muted),
            onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));if(mounted)await refresh();},
          ))
        ]
      ])
    );
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Vorratsübersicht'),actions:[IconButton(tooltip:'Aktualisieren',onPressed:refresh,icon:const Icon(Icons.refresh))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(snapshot.hasError)return Center(child:Text('Vorrat konnte nicht geladen werden: ${snapshot.error}'));
        final all=snapshot.data??[];
        final depleted=all.where((e)=>e['inventory']=='Aufgebraucht').toList();
        final low=all.where((e)=>e['inventory']=='Teilweise vorhanden').toList();
        final refill=all.where((e)=>(e['reorder_needed'] as int? ?? 0)==1).toList();
        final owned=all.where((e)=>e['inventory']=='Besitze ich').toList();
        return ListView(padding:const EdgeInsets.all(14),children:[
          Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.5))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('Dein Materialvorrat',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:24)),
              const SizedBox(height:4),Text('${all.length} Materialien im Lexikon',style:TextStyle(color:C.blue,fontSize:12)),
              const SizedBox(height:13),
              Wrap(spacing:8,runSpacing:8,children:[
                _stockCount('Aufgebraucht',depleted.length,Icons.remove_shopping_cart_outlined),
                _stockCount('Teilweise',low.length,Icons.inventory_2_outlined),
                _stockCount('Vorhanden',owned.length,Icons.check_circle_outline),
                _stockCount('Nachfüllen',refill.length,Icons.shopping_basket_outlined),
              ])
            ])
          ),
          const SizedBox(height:14),
          group('Aufgebraucht','Materialien, die aktuell nicht mehr vorhanden sind',Icons.remove_shopping_cart_outlined,depleted),
          group('Knapp / teilweise vorhanden','Materialien, bei denen du den Bestand als teilweise vorhanden markiert hast',Icons.inventory_2_outlined,low),
          group('Zum Nachfüllen oder Sammeln','Alle manuell markierten Positionen',Icons.shopping_basket_outlined,refill),
          group('Vorhanden','Materialien, die du als vorhanden markiert hast',Icons.check_circle_outline,owned),
          Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Text('Hinweis: „Knapp“ wird über deinen Status „Teilweise vorhanden“ abgebildet. COMPENDIUM schätzt Mengen nicht automatisch, da die Vorratsangaben unterschiedliche Einheiten haben können.',textAlign:TextAlign.center,style:TextStyle(color:C.muted,fontSize:11))),
        ]);
      })
    )
  );
  Widget _stockCount(String label,int count,IconData icon)=>Container(
    padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),
    decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(12),border:Border.all(color:C.gold.withValues(alpha:.25))),
    child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,color:C.paleGold,size:16),const SizedBox(width:6),Text('$count $label',style:TextStyle(color:C.cream,fontSize:11))])
  );
}

class ReplenishmentPage extends StatefulWidget {
  const ReplenishmentPage({super.key});
  @override State<ReplenishmentPage> createState()=>_ReplenishmentPageState();
}
class _ReplenishmentPageState extends State<ReplenishmentPage> {
  late Future<List<Map<String,Object?>>> future;
  @override void initState(){super.initState();future=_load();}
  Future<List<Map<String,Object?>>> _load() async {
    final rows=await ArchiveDb.instance.all();
    return rows.where((row)=>(row['reorder_needed'] as int? ?? 0)==1).toList();
  }
  Future<void> _refresh() async {setState(()=>future=_load());}
  Future<void> _markDone(Map<String,Object?> row) async {
    await ArchiveDb.instance.save({'reorder_needed':0,'inventory':'Besitze ich'},id:row['id'] as int);
    await _refresh();
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text("${row['title']??'Material'}: als vorhanden markiert.")));
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Nachfüll- & Sammelliste'),actions:[
      IconButton(tooltip:'Aktualisieren',onPressed:_refresh,icon:const Icon(Icons.refresh))
    ]),
    body:Container(
      decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(snapshot.connectionState==ConnectionState.waiting)return const Center(child:CircularProgressIndicator());
        if(snapshot.hasError)return Center(child:Text('Die Liste konnte nicht geladen werden: ${snapshot.error}'));
        final rows=snapshot.data??[];
        if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
          Icon(Icons.inventory_2_outlined,color:C.gold,size:48),
          const SizedBox(height:12),
          Text('Alles auf Vorrat?',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
          const SizedBox(height:6),
          Text('Hier erscheinen Materialien, die du im Eintrag auf deine Nachfüll- oder Sammelliste gesetzt hast.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:13)),
        ])));
        return ListView(padding:const EdgeInsets.all(14),children:[
          Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),child:Row(children:[
            Icon(Icons.shopping_basket_outlined,color:C.paleGold,size:28),const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('${rows.length} offene ${rows.length==1?'Position':'Positionen'}',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
              Text('Materialien zum Nachfüllen oder Sammeln',style:TextStyle(color:C.blue,fontSize:11)),
            ]))
          ])),
          const SizedBox(height:12),
          ...rows.map((row)=>Card(child:ListTile(
            contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:5),
            leading:Checkbox(value:false,onChanged:(_)=>_markDone(row),activeColor:C.gold),
            title:Text(row['title'] as String? ?? 'Ohne Titel',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
            subtitle:Text([
              if((row['category'] as String? ?? '').trim().isNotEmpty)row['category'] as String,
              if((row['quantity'] as String? ?? '').trim().isNotEmpty)'Vorrat: ${row['quantity']}',
              if((row['reorder_note'] as String? ?? '').trim().isNotEmpty)'Nachfüllen: ${row['reorder_note']}',
              if((row['storage_location'] as String? ?? '').trim().isNotEmpty)'Ort: ${row['storage_location']}',
            ].join(' · '),style:TextStyle(color:C.blue,fontSize:12)),
            trailing:Icon(Icons.edit_outlined,color:C.muted),
            onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));if(mounted)await _refresh();},
          ))),
          const SizedBox(height:8),
          Text('Zum Erledigen das Kästchen antippen. Der Eintrag bleibt im Lexikon erhalten.',textAlign:TextAlign.center,style:TextStyle(color:C.muted,fontSize:11)),
        ]);
      }),
    ),
  );
}

class CollectionPage extends StatefulWidget {
  final String? filter; final String initialQuery;
  const CollectionPage({super.key,this.filter,this.initialQuery=''});
  @override State<CollectionPage> createState()=>_CollectionPageState();
}
class _CollectionPageState extends State<CollectionPage>{
  late String? kind=widget.filter;
  late final q=TextEditingController(text:widget.initialQuery);
  bool favoritesOnly=false,ownedOnly=false,wantedOnly=false,transferredOnly=false;
  @override void dispose(){q.dispose();super.dispose();}
  Widget heading(String title,String subtitle,IconData icon)=>Container(
    margin:EdgeInsets.fromLTRB(14,14,14,8),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
      gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
      border:Border.all(color:C.gold.withValues(alpha:.58))),
    child:Row(children:[Icon(icon,color:C.paleGold,size:28),SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),
        Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
      ])),Text('✧  ☾  ✧',style:TextStyle(color:C.gold,fontSize:16))]));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text('Meine Sammlung'),actions:[IconButton(tooltip:'Wissenslandkarte',onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const KnowledgeMapPage())),icon:const Icon(Icons.hub)),IconButton(onPressed:_new,icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,
      colors:[C.pageTop,C.black])),
      child:Column(children:[
        heading('Das Archiv','Alle gesammelten Einträge an einem Ort',Icons.menu_book),
        Padding(padding:EdgeInsets.fromLTRB(14,4,14,12),child:Container(
          padding:EdgeInsets.all(12),
          decoration:BoxDecoration(color:C.panel.withValues(alpha:.8),
            borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.35))),
          child:Column(children:[
            TextField(controller:q,onChanged:(_)=>setState((){}),
              decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Archiv durchsuchen')),
            const SizedBox(height:8),
            Wrap(spacing:6,runSpacing:4,children:[
              FilterChip(label:const Text('Favoriten'),selected:favoritesOnly,onSelected:(v)=>setState(()=>favoritesOnly=v)),
              FilterChip(label:const Text('Besitze ich'),selected:ownedOnly,onSelected:(v)=>setState(()=>ownedOnly=v)),
              FilterChip(label:const Text('Wunschliste'),selected:wantedOnly,onSelected:(v)=>setState(()=>wantedOnly=v)),
              FilterChip(label:const Text('Im Grimoire'),selected:transferredOnly,onSelected:(v)=>setState(()=>transferredOnly=v)),
            ]),
            const SizedBox(height:7),
            DropdownButtonFormField<String?>(initialValue:kind,decoration:const InputDecoration(labelText:'Bereich'),
              items:[const DropdownMenuItem(value:null,child:Text('Alle Bereiche')),...kinds.map((k)=>DropdownMenuItem(value:k,child:Text(k)))],
              onChanged:(v)=>setState(()=>kind=v)),
          ]))),
        Expanded(child:FutureBuilder(future:ArchiveDb.instance.all(kind:kind,query:q.text),builder:(context,s){
          if(!s.hasData)return const Center(child:CircularProgressIndicator());
          final filtered=s.data!.where((r)=>
            (!favoritesOnly || (r['favorite'] as int? ?? 0)==1) &&
            (!ownedOnly || r['inventory']=='Besitze ich') &&
            (!wantedOnly || r['inventory']=='Möchte ich haben') &&
            (!transferredOnly || (r['transferred'] as int? ?? 0)==1)).toList();
          if(filtered.isEmpty)return Center(child:Padding(padding:EdgeInsets.all(28),
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              Icon(Icons.auto_stories,color:C.gold,size:42),SizedBox(height:12),
              Text('Noch keine passenden Einträge',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:18)),
              SizedBox(height:6),const Text('Passe deine Filter an oder lege einen neuen Eintrag an.',
                textAlign:TextAlign.center,style:TextStyle(color:C.blue)),
            ])));
          return ListView(padding:EdgeInsets.fromLTRB(14,0,14,18),
            children:filtered.map((r)=>Container(
              margin:EdgeInsets.only(bottom:9),
              decoration:BoxDecoration(borderRadius:BorderRadius.circular(15),
                gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
                border:Border.all(color:C.gold.withValues(alpha:.42))),
              child:ListTile(
                contentPadding:EdgeInsets.symmetric(horizontal:13,vertical:5),
                leading:Icon((r['favorite'] as int? ?? 0)==1?Icons.star:Icons.menu_book,color:C.paleGold,size:25),
                title:Text(r['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:17)),
                subtitle:Text('\${r['kind']} · \${r['category']??''} · \${r['status']??'Gesammelt'}',
                  style:TextStyle(color:C.blue,fontSize:11)),
                onTap:()=>_edit(r),
                trailing:IconButton(icon:Icon(Icons.delete_outline,color:C.muted),onPressed:()async{
                  await ArchiveDb.instance.delete(r['id'] as int);setState((){});
                }),
              ))).toList());
        })),
      ])),
  );
  Future<void> _new()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage()));setState((){});}
  Future<void> _edit(Map<String,Object?> r)async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:r)));setState((){});}
}

Widget archivePanel(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
  margin:const EdgeInsets.only(bottom:14),padding:const EdgeInsets.fromLTRB(14,13,14,15),
  decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[C.cardStart,C.cardEnd]),border:Border.all(color:C.gold.withValues(alpha:.5))),
  child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[Icon(icon,color:C.paleGold,size:21),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:19)),
      Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))
    ])),Text('✧',style:TextStyle(color:C.gold,fontSize:18))]),
    const SizedBox(height:8),Divider(color:C.gold.withValues(alpha:.25),height:12),...children
  ])
);

class ObservationDiaryPage extends StatefulWidget {
  const ObservationDiaryPage({super.key});
  @override State<ObservationDiaryPage> createState()=>_ObservationDiaryPageState();
}
class _ObservationDiaryPageState extends State<ObservationDiaryPage> {
  final search=TextEditingController();
  String filter='Alle';
  late Future<List<Map<String,Object?>>> future=ArchiveDb.instance.observations();
  void reload()=>setState(()=>future=ArchiveDb.instance.observations());
  Future<void> open([Map<String,Object?>? row])async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>ObservationEditorPage(row:row)));
    reload();
  }
  List<String> photoPaths(Map<String,Object?> row){
    try{return (jsonDecode((row['photos'] as String?)??'[]') as List).whereType<String>().toList();}
    catch(_){return <String>[];}
  }
  String monthLabel(String raw){
    final date=DateTime.tryParse(raw);
    if(date==null)return 'Ohne Datumsangabe';
    const months=['Januar','Februar','März','April','Mai','Juni','Juli','August','September','Oktober','November','Dezember'];
    return '${months[date.month-1]} ${date.year}';
  }
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Sammel- & Beobachtungstagebuch'),actions:[
      IconButton(tooltip:'Neuer Fund',onPressed:()=>open(),icon:const Icon(Icons.add))
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final all=snapshot.data!;
        final withPhotos=all.where((r)=>photoPaths(r).isNotEmpty).length;
        final linked=all.where((r)=>r['plant_entry_id'] is int).length;
        final query=search.text.trim().toLowerCase();
        final rows=all.where((row){
          final photos=photoPaths(row);
          final hasLink=row['plant_entry_id'] is int;
          final matchesFilter=filter=='Alle'||(filter=='Mit Fotos'&&photos.isNotEmpty)||(filter=='Verknüpft'&&hasLink)||(filter=='Nicht verknüpft'&&!hasLink);
          final searchable=['place','weather','condition','notes','observed_at'].map((key)=>(row[key] as String?)??'').join(' ').toLowerCase();
          return matchesFilter&&(query.isEmpty||searchable.contains(query));
        }).toList()
          ..sort((a,b)=>((b['observed_at'] as String?)??'').compareTo((a['observed_at'] as String?)??''));
        final grouped=<String,List<Map<String,Object?>>>{};
        for(final row in rows){final key=monthLabel((row['observed_at'] as String?)??'');grouped.putIfAbsent(key,()=>[]).add(row);}
        return ListView(padding:const EdgeInsets.fromLTRB(14,14,14,26),children:[
          Container(padding:const EdgeInsets.all(15),margin:const EdgeInsets.only(bottom:13),
            decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.5))),
            child:Row(children:[
              Icon(Icons.nature,color:C.paleGold,size:29),const SizedBox(width:11),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Deine Naturchronik',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
                Text('${all.length} Einträge · $withPhotos mit Fotos · $linked verknüpft',style:TextStyle(color:C.blue,fontSize:11))
              ]))
            ])),
          TextField(controller:search,onChanged:(_)=>setState((){}),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Fundort, Wetter, Beschreibung suchen ...')),
          const SizedBox(height:9),
          Wrap(spacing:7,runSpacing:5,children:[
            for(final item in ['Alle','Mit Fotos','Verknüpft','Nicht verknüpft'])
              ChoiceChip(label:Text(item),selected:filter==item,onSelected:(_)=>setState(()=>filter=item))
          ]),
          const SizedBox(height:10),
          if(rows.isEmpty)Padding(padding:const EdgeInsets.symmetric(vertical:38),child:Column(children:[
            Icon(Icons.filter_list_off,color:C.gold,size:38),
            const SizedBox(height:9),
            Text(all.isEmpty?'Dein Sammel- und Beobachtungstagebuch beginnt hier':'Keine passenden Einträge gefunden',
              style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),
            const SizedBox(height:6),
            Text(all.isEmpty?'Halte Pflanzenfunde, Materialien, Fundorte und Beobachtungen fest.':'Ändere den Suchbegriff oder wähle einen anderen Filter.',
              textAlign:TextAlign.center,style:TextStyle(color:C.blue)),
            if(all.isEmpty)Padding(padding:const EdgeInsets.only(top:14),child:FilledButton.icon(onPressed:()=>open(),icon:const Icon(Icons.add),label:const Text('Ersten Fund dokumentieren')))
          ])),
          for(final group in grouped.entries)...[
            Padding(padding:const EdgeInsets.fromLTRB(2,13,2,8),child:Row(children:[
              Text(group.key.toUpperCase(),style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,letterSpacing:1.1,fontSize:16)),
              const SizedBox(width:9),Expanded(child:Divider(color:C.gold.withValues(alpha:.35)))
            ])),
            for(final row in group.value)
              Builder(builder:(context){
                final paths=photoPaths(row);
                final rawDate=(row['observed_at'] as String?)??'';
                final date=DateTime.tryParse(rawDate);
                final dateLabel=date==null?rawDate:'${date.day.toString().padLeft(2,'0')}.${date.month.toString().padLeft(2,'0')}.${date.year}';
                final place=(row['place'] as String?)?.trim()??'';
                final condition=(row['condition'] as String?)?.trim()??'';
                final weather=(row['weather'] as String?)?.trim()??'';
                return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(14),border:Border.all(color:C.gold.withValues(alpha:.38))),
                  child:ListTile(
                    contentPadding:const EdgeInsets.symmetric(horizontal:12,vertical:5),
                    leading:paths.isNotEmpty?ClipRRect(borderRadius:BorderRadius.circular(9),child:Image.file(File(paths.first),width:58,height:58,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Icon(Icons.eco,color:C.gold))):Icon(Icons.eco_outlined,color:C.paleGold,size:29),
                    title:Text(place.isNotEmpty?place:'Fund ohne Ortsangabe',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18)),
                    subtitle:Text([dateLabel,if(weather.isNotEmpty)weather,if(condition.isNotEmpty)condition].join(' · '),maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),
                    trailing:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                      const Icon(Icons.chevron_right,color:C.gold),
                      if(row['plant_entry_id'] is int)Icon(Icons.link,color:C.blue,size:14)
                    ]),
                    onTap:()=>open(row)
                  ));
              })
          ]
        ]);
      })),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>open(),backgroundColor:C.gold,foregroundColor:C.black,icon:const Icon(Icons.add),label:const Text('Fund festhalten')),
  );
}

class ObservationEditorPage extends StatefulWidget {
  final Map<String,Object?>? row;
  const ObservationEditorPage({super.key,this.row});
  @override State<ObservationEditorPage> createState()=>_ObservationEditorPageState();
}
class _ObservationEditorPageState extends State<ObservationEditorPage> {
  final picker=ImagePicker();
  late final place=TextEditingController(text:widget.row?['place'] as String? ?? '');
  late final weather=TextEditingController(text:widget.row?['weather'] as String? ?? '');
  late final condition=TextEditingController(text:widget.row?['condition'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late DateTime observedAt=DateTime.tryParse(widget.row?['observed_at'] as String? ?? '')??DateTime.now();
  int? plantId;
  List<String> photos=[];
  late final Set<String> originalPhotos;
  final Set<String> newlyCreatedPhotos={};
  bool saved=false;
  bool saving=false;
  late Future<List<Map<String,Object?>>> archiveEntries=ArchiveDb.instance.all(kind:'Material');
  @override void initState(){super.initState();plantId=widget.row?['plant_entry_id'] as int?;try{photos=(jsonDecode(widget.row?['photos'] as String? ?? '[]') as List).whereType<String>().toList();}catch(_){photos=[];}originalPhotos=Set<String>.from(photos);}
  @override void dispose(){
    for(final c in [place,weather,condition,notes]){c.dispose();}
    if(!saved){for(final path in newlyCreatedPhotos){try{final file=File(path);if(file.existsSync())file.deleteSync();}catch(_){}}}
    super.dispose();
  }
  Future<void> addPhotos()async{
    final copied=<String>[];
    try{
      final files=await picker.pickMultiImage(imageQuality:88,maxWidth:2200);if(files.isEmpty)return;
      final root=await getApplicationDocumentsDirectory();final folder=Directory(p.join(root.path,'observation_photos'));if(!await folder.exists())await folder.create(recursive:true);
      for(var i=0;i<files.length;i++){
        final ext=p.extension(files[i].path).isEmpty?'.jpg':p.extension(files[i].path);
        final target=p.join(folder.path,'observation_'+DateTime.now().microsecondsSinceEpoch.toString()+'_'+i.toString()+ext);
        final copiedPath=(await File(files[i].path).copy(target)).path;
        copied.add(copiedPath);
        newlyCreatedPhotos.add(copiedPath);
      }
      if(!mounted){
        for(final path in copied){try{final file=File(path);if(await file.exists())await file.delete();}catch(_){}}
        return;
      }
      setState(()=>photos.addAll(copied));
    }catch(e){
      if(mounted){
        if(copied.isNotEmpty)setState(()=>photos.addAll(copied.where((path)=>!photos.contains(path))));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Fotos konnten nicht vollständig hinzugefügt werden: '+e.toString())));
      }
    }
  }
  Future<void> removePhoto(String path)async{if(mounted)setState(()=>photos.remove(path));}
  Future<void> save()async{
    if(saving)return;
    setState(()=>saving=true);
    try{
      await ArchiveDb.instance.saveObservation({'observed_at':observedAt.toIso8601String().substring(0,10),'place':place.text.trim(),'weather':weather.text.trim(),'condition':condition.text.trim(),'notes':notes.text.trim(),'plant_entry_id':plantId,'photos':jsonEncode(photos)},id:widget.row?['id'] as int?);
      saved=true;
      await ArchiveDb.instance._deletePhotoFiles(jsonEncode(removedPhotoPaths({...originalPhotos,...newlyCreatedPhotos},photos)));
      if(mounted)Navigator.pop(context);
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Beobachtung konnte nicht gespeichert werden: $e')));
    }finally{
      if(mounted)setState(()=>saving=false);
    }
  }
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(top:10),child:TextField(controller:c,minLines:lines,maxLines:lines==1?2:lines,decoration:InputDecoration(labelText:label)));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.row==null?'Neuer Sammel- oder Beobachtungseintrag':'Eintrag bearbeiten'),actions:[
      if(widget.row!=null)IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{await ArchiveDb.instance.deleteObservation(widget.row!['id'] as int);if(mounted)Navigator.pop(context);})
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.all(14),children:[
        archivePanel('Sammeln & Beobachten','Datum, Fundort und Umstände festhalten',Icons.nature_people,[
          ListTile(contentPadding:EdgeInsets.zero,leading:Icon(Icons.calendar_month,color:C.gold),title:Text('Datum: ${observedAt.day.toString().padLeft(2,'0')}.${observedAt.month.toString().padLeft(2,'0')}.${observedAt.year}'),
            onTap:()async{final picked=await showDatePicker(context:context,initialDate:observedAt,firstDate:DateTime(1900),lastDate:DateTime(2100));if(picked!=null)setState(()=>observedAt=picked);}),
          field(place,'Fundort / Standort / Sammelstelle'),field(weather,'Wetter / Umgebung / Bedingungen'),field(condition,'Fundbeschreibung / Zustand / Erscheinungsbild'),
          FutureBuilder<List<Map<String,Object?>>>(future:archiveEntries,builder:(context,snapshot){
            final options=snapshot.data??[];
            return DropdownButtonFormField<int>(initialValue:options.any((e)=>e['id']==plantId)?plantId:null,decoration:const InputDecoration(labelText:'Mit Lexikon-Eintrag verknüpfen'),
              items:[const DropdownMenuItem<int>(value:null,child:Text('Keine Verknüpfung')),...options.map((e)=>DropdownMenuItem<int>(value:e['id'] as int,child:Text(e['title'] as String,overflow:TextOverflow.ellipsis)))],onChanged:(v)=>setState(()=>plantId=v));
          }),
          field(notes,'Beobachtungen, Verwendungsideen und persönliche Notizen',lines:5),
        ]),
        archivePanel('Dokumentationsfotos','Mehrere Fotos zum selben Fund oder zur Beobachtung speichern',Icons.photo_library_outlined,[
          if(photos.isNotEmpty)Wrap(spacing:8,runSpacing:8,children:photos.map((path)=>Stack(children:[
            ClipRRect(borderRadius:BorderRadius.circular(10),child:Image.file(File(path),width:94,height:94,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.broken_image))),
            Positioned(right:2,top:2,child:InkWell(onTap:()=>removePhoto(path),child:const CircleAvatar(radius:10,child:Icon(Icons.close,size:12))))
          ])).toList()),
          OutlinedButton.icon(onPressed:addPhotos,icon:const Icon(Icons.add_a_photo_outlined),label:const Text('Fotos hinzufügen')),
        ]),
        FilledButton.icon(onPressed:saving?null:save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:Text(saving?'Wird gespeichert ...':'Beobachtung speichern'))
      ])),
  );
}

class MaterialLexiconPage extends StatefulWidget {
  const MaterialLexiconPage({super.key});
  @override State<MaterialLexiconPage> createState()=>_MaterialLexiconPageState();
}
class _MaterialLexiconPageState extends State<MaterialLexiconPage> {
  final search=TextEditingController();
  String? selectedGroup;
  late Future<List<Map<String,Object?>>> future=ArchiveDb.instance.all(kind:'Material');
  @override void dispose(){search.dispose();super.dispose();}
  void reload()=>setState(()=>future=ArchiveDb.instance.all(kind:'Material',query:search.text));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Natur- & Materiallexikon'),actions:[
      IconButton(tooltip:'Neuer Lexikon-Eintrag',onPressed:_create,icon:const Icon(Icons.add))
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:Column(children:[
        Container(margin:const EdgeInsets.fromLTRB(14,14,14,10),padding:const EdgeInsets.all(15),
          decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
            borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.55))),
          child:Row(children:[
            Icon(Icons.local_florist,color:C.paleGold,size:30),const SizedBox(width:12),
            Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text('NATURA · MATERIA',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),
              Text('Pflanzen · Gewürze · Steine · Kerzenfarben und Naturmaterialien',style:TextStyle(color:C.blue,fontSize:11))
            ]))
          ])),
        Padding(padding:const EdgeInsets.fromLTRB(14,0,14,8),child:TextField(
          controller:search,onChanged:(_)=>reload(),
          decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Lexikon durchsuchen ...'))),
        SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12),
          children:[_groupChip('Alle',null),...materialGroups.map((g)=>_groupChip(g,g))])),
        Expanded(child:FutureBuilder<List<Map<String,Object?>>>(
          future:future,builder:(context,snapshot){
            if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
            final rows=snapshot.data!.where((e)=>selectedGroup==null||e['category']==selectedGroup).toList();
            if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),
              child:Column(mainAxisSize:MainAxisSize.min,children:[
                Icon(Icons.spa_outlined,color:C.gold,size:44),const SizedBox(height:12),
                Text(search.text.isEmpty?'Dein Lexikon ist noch leer':'Keine passenden Einträge gefunden',
                  textAlign:TextAlign.center,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
                const SizedBox(height:6),
                Text('Lege Pflanzen, Kräuter, Steine oder andere Materialien an und sammle dein Wissen an einem Ort.',
                  textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),
                const SizedBox(height:14),
                FilledButton.icon(onPressed:_create,icon:const Icon(Icons.add),label:const Text('Ersten Eintrag anlegen'))
              ])));
            return ListView.builder(padding:const EdgeInsets.fromLTRB(14,4,14,20),itemCount:rows.length,
              itemBuilder:(context,index){
                final row=rows[index];
                final subtitle=[row['category'],row['botanical_name'],row['habitat']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · ');
                return Container(margin:const EdgeInsets.only(bottom:9),
                  decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
                    borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),
                  child:ListTile(
                    leading:Icon(Icons.eco_outlined,color:C.paleGold,size:26),
                    title:Text(row['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:18)),
                    subtitle:Text(subtitle.isEmpty?'Noch keine Kurzdetails':subtitle,style:TextStyle(color:C.blue,fontSize:11),maxLines:2,overflow:TextOverflow.ellipsis),
                    trailing:Icon(Icons.chevron_right,color:C.gold),
                    onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row))).then((_)=>reload()),
                  ));
              });
          })),
      ])),
    floatingActionButton:FloatingActionButton.extended(onPressed:_create,backgroundColor:C.gold,foregroundColor:C.black,
      icon:const Icon(Icons.add),label:const Text('Eintrag')),
  );
  Widget _groupChip(String label,String? value)=>Padding(padding:const EdgeInsets.only(right:6),
    child:ChoiceChip(label:Text(label),selected:selectedGroup==value,onSelected:(_)=>setState(()=>selectedGroup=value)));
  Future<void> _create()async{
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage(initialKind:'Material')));
    reload();
  }
}

class KnowledgeMapPage extends StatefulWidget {
  const KnowledgeMapPage({super.key});
  @override State<KnowledgeMapPage> createState()=>_KnowledgeMapPageState();
}
class _KnowledgeMapPageState extends State<KnowledgeMapPage> {
  late Future<List<Map<String,Object?>>> _entries=ArchiveDb.instance.all();
  late Future<List<Map<String,Object?>>> _links=ArchiveDb.instance.allLinks();
  final search=TextEditingController();
  String selectedKind='Alle';
  void _reload(){setState((){_entries=ArchiveDb.instance.all();_links=ArchiveDb.instance.allLinks();});}
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Wissenslandkarte'),actions:[IconButton(onPressed:_reload,icon:const Icon(Icons.refresh))]),
    body:FutureBuilder<List<Map<String,Object?>>>(
      future:_entries,builder:(context,entrySnap){
        if(!entrySnap.hasData)return const Center(child:CircularProgressIndicator());
        final allEntries=entrySnap.data!;
        final entries=allEntries.where((e)=>(selectedKind=='Alle'||e['kind']==selectedKind)&&
          (search.text.trim().isEmpty||['title','category','kind','tags'].any((k)=>(e[k] as String? ?? '').toLowerCase().contains(search.text.trim().toLowerCase())))).toList();
        return FutureBuilder<List<Map<String,Object?>>>(
          future:_links,builder:(context,linkSnap){
            if(!linkSnap.hasData)return const Center(child:CircularProgressIndicator());
            final links=linkSnap.data!;
            final ids=entries.map((e)=>e['id'] as int).toSet();
            final visibleLinks=links.where((l)=>ids.contains(l['source_id'])&&ids.contains(l['target_id'])).toList();
            final positions=<int,Offset>{};
            for(var i=0;i<entries.length;i++){
              final angle=(2*math.pi*i/math.max(1,entries.length))-math.pi/2;
              final radius=entries.length<=1?0.0:math.min(132.0,45.0+entries.length*5.0).toDouble();
              positions[entries[i]['id'] as int]=Offset(math.cos(angle)*radius,math.sin(angle)*radius);
            }
            return Column(children:[
              Padding(padding:const EdgeInsets.fromLTRB(13,10,13,7),child:TextField(
                controller:search,onChanged:(_)=>setState((){}),
                decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Wissensnetz durchsuchen ...'))),
              SizedBox(height:42,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12),
                children:['Alle',...kinds.where((k)=>k!='Import'&&k!='Journal')].map((k)=>Padding(
                  padding:const EdgeInsets.only(right:6),
                  child:ChoiceChip(label:Text(k),selected:selectedKind==k,onSelected:(_)=>setState(()=>selectedKind=k)))).toList())),
              Expanded(child:LayoutBuilder(builder:(context,constraints){
                final size=Size(constraints.maxWidth,constraints.maxHeight);
                final c=Offset(size.width/2,size.height/2);
                if(entries.isEmpty)return Center(child:Text('Keine passenden Einträge im Wissensnetz.',style:TextStyle(color:C.blue)));
                return InteractiveViewer(minScale:.65,maxScale:2.8,boundaryMargin:const EdgeInsets.all(180),
                  child:SizedBox(width:size.width,height:size.height,child:Stack(children:[
                    Positioned.fill(child:CustomPaint(painter:KnowledgeLinksPainter(
                      positions:positions,links:visibleLinks,center:c,color:C.gold))),
                    for(final entry in entries)
                      Builder(builder:(context){
                        final id=entry['id'] as int;
                        final pos=positions[id]!;
                        final connected=visibleLinks.where((l)=>l['source_id']==id||l['target_id']==id).length;
                        final x=(c.dx+pos.dx-57).clamp(0.0,math.max(0.0,size.width-114)).toDouble();
                        final y=(c.dy+pos.dy-35).clamp(0.0,math.max(0.0,size.height-70)).toDouble();
                        return Positioned(left:x,top:y,width:114,height:70,child:GestureDetector(
                          onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:entry))).then((_)=>_reload()),
                          child:Container(padding:const EdgeInsets.symmetric(horizontal:6,vertical:5),
                            decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(13),
                              border:Border.all(color:C.gold.withValues(alpha:.75)),
                              boxShadow:[BoxShadow(color:C.deepShadow.withValues(alpha:.35),blurRadius:8)]),
                            child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                              Icon(entry['kind']=='Material'?Icons.eco_outlined:Icons.auto_awesome,color:C.paleGold,size:16),
                              Text(entry['title'] as String,maxLines:2,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,
                                style:TextStyle(color:C.cream,fontSize:10,fontWeight:FontWeight.w600)),
                              Text('$connected Verknüpfungen',style:TextStyle(color:C.blue,fontSize:8))
                            ]))));
                      }),
                    if(visibleLinks.isEmpty)Positioned(left:12,right:12,bottom:15,child:Container(padding:const EdgeInsets.all(12),
                      decoration:BoxDecoration(color:C.panel,borderRadius:BorderRadius.circular(12),border:Border.all(color:C.gold.withValues(alpha:.4))),
                      child:Text('Tippe einen Eintrag an und verbinde ihn im Abschnitt „Wissensnetz“ mit anderen Einträgen.',
                        textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12))))
                  ])));
              })),
              Container(width:double.infinity,padding:const EdgeInsets.fromLTRB(14,9,14,12),decoration:BoxDecoration(
                color:C.panel,border:Border(top:BorderSide(color:C.gold.withValues(alpha:.35)))),
                child:Text('${entries.length} Einträge · ${visibleLinks.length} Verbindungen sichtbar · Zum Zoomen auseinanderziehen',
                  style:TextStyle(color:C.blue,fontSize:11),textAlign:TextAlign.center)),
            ]);
          });
      }),
  );
}

class KnowledgeLinksPainter extends CustomPainter {
  final Map<int,Offset> positions;
  final List<Map<String,Object?>> links;
  final Offset center;
  final Color color;
  KnowledgeLinksPainter({required this.positions,required this.links,required this.center,required this.color});
  @override void paint(Canvas canvas,Size size){
    final paint=Paint()..color=color.withValues(alpha:.7)..strokeWidth=1.5..style=PaintingStyle.stroke;
    for(final link in links){
      final a=positions[link['source_id'] as int],b=positions[link['target_id'] as int];
      if(a==null||b==null)continue;
      canvas.drawLine(center+a,center+b,paint);
      final mid=center+(a+b)/2;
      canvas.drawCircle(mid,2.4,Paint()..color=color);
    }
  }
  @override bool shouldRepaint(covariant KnowledgeLinksPainter old)=>old.positions!=positions||old.links!=links||old.center!=center||old.color!=color;
}

class EntryPage extends StatefulWidget{
  final Map<String,Object?>? row; final String? initialKind; const EntryPage({super.key,this.row,this.initialKind});
  @override State<EntryPage> createState()=>_EntryPageState();
}
class _EntryPageState extends State<EntryPage>{
  late final title=TextEditingController(text:widget.row?['title'] as String? ?? '');
  late final category=TextEditingController(text:widget.row?['category'] as String? ?? '');
  late final body=TextEditingController(text:widget.row?['body'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late final tags=TextEditingController(text:widget.row?['tags'] as String? ?? '');
  late final sources=TextEditingController(text:widget.row?['sources'] as String? ?? '');
  late final intention=TextEditingController(text:widget.row?['intention'] as String? ?? '');
  late final materials=TextEditingController(text:widget.row?['materials'] as String? ?? '');
  late final method=TextEditingController(text:widget.row?['method'] as String? ?? '');
  late final tradition=TextEditingController(text:widget.row?['tradition'] as String? ?? '');
  late final safety=TextEditingController(text:widget.row?['safety'] as String? ?? '');
  late final quantity=TextEditingController(text:widget.row?['quantity'] as String? ?? '');
  late final storageLocation=TextEditingController(text:widget.row?['storage_location'] as String? ?? '');
  late final reorderNote=TextEditingController(text:widget.row?['reorder_note'] as String? ?? '');
  late bool reorderNeeded=(widget.row?['reorder_needed'] as int? ?? 0)==1;
  late final related=TextEditingController(text:widget.row?['related'] as String? ?? '');
  late final botanicalName=TextEditingController(text:widget.row?['botanical_name'] as String? ?? '');
  late final habitat=TextEditingController(text:widget.row?['habitat'] as String? ?? '');
  late final partsUsed=TextEditingController(text:widget.row?['parts_used'] as String? ?? '');
  late final properties=TextEditingController(text:widget.row?['properties'] as String? ?? '');
  late final season=TextEditingController(text:widget.row?['season'] as String? ?? '');
  final ImagePicker imagePicker=ImagePicker();
  List<String> photoPaths=[];
  late final Set<String> originalPhotoPaths;
  final Set<String> newlyCreatedPhotoPaths={};
  bool saved=false;
  bool saving=false;
  List<int> linkedIds=[];
  bool linksLoaded=false;
  List<int> selectedSourceIds=[];
  late Future<void> sourcesLoadFuture;
  late String inventory=widget.row?['inventory'] as String? ?? 'Unbekannt';
  late String status=widget.row?['status'] as String? ?? 'Gesammelt';
  late final book=TextEditingController(text:widget.row?['book'] as String? ?? '');
  late final page=TextEditingController(text:widget.row?['page'] as String? ?? '');
  late String kind=widget.row?['kind'] as String? ?? widget.initialKind ?? 'Wissen';
  late bool favorite=(widget.row?['favorite'] as int? ?? 0)==1;
  late bool transferred=(widget.row?['transferred'] as int? ??0)==1;
  @override void initState(){super.initState();_loadLinkedEntries();_loadPhotos();originalPhotoPaths=Set<String>.from(photoPaths);sourcesLoadFuture=_loadLinkedSources();}
  Future<void> _loadLinkedSources()async{
    final id=widget.row?['id'] as int?;
    if(id==null)return;
    final rows=await ArchiveDb.instance.sourcesForTarget('entry',id);
    if(mounted)setState(()=>selectedSourceIds=rows.map((r)=>r['id'] as int).toList());
  }
  Future<void> _chooseSources()async{
    final rows=await ArchiveDb.instance.sources();
    if(!mounted)return;
    final selected=Set<int>.from(selectedSourceIds);
    final result=await showDialog<List<int>>(context:context,builder:(dialogContext){
      var query='';
      return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(
        title:const Text('Quellen zuordnen'),
        content:SizedBox(width:420,height:460,child:Column(children:[
          TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Quellen durchsuchen ...'),onChanged:(v)=>setDialogState(()=>query=v.toLowerCase())),
          const SizedBox(height:8),
          Expanded(child:ListView(children:rows.where((r)=>query.isEmpty||['title','author','tradition','source_type'].any((k)=>((r[k] as String?)??'').toLowerCase().contains(query))).map((r){
            final id=r['id'] as int;
            return CheckboxListTile(value:selected.contains(id),title:Text(r['title'] as String),subtitle:Text([r['source_type'],r['author'],r['tradition']].where((v)=>v!=null&&v.toString().isNotEmpty).join(' · ')),onChanged:(v)=>setDialogState(()=>v==true?selected.add(id):selected.remove(id)));
          }).toList()))
        ])),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(dialogContext,selected.toList()),child:Text('Übernehmen (${selected.length})'))]
      ));
    });
    if(result!=null&&mounted)setState(()=>selectedSourceIds=result);
  }
  void _loadPhotos(){final raw=widget.row?['photos'] as String?;if(raw==null||raw.isEmpty)return;try{final decoded=jsonDecode(raw);if(decoded is List)photoPaths=decoded.whereType<String>().toList();}catch(_){photoPaths=[];}}
  Future<void> _addPhotos() async {
    try {
      final selected=await imagePicker.pickMultiImage(imageQuality:88,maxWidth:2200);
      if(selected.isEmpty)return;
      final root=await getApplicationDocumentsDirectory();
      final folder=Directory(p.join(root.path,'plant_photos'));
      if(!await folder.exists())await folder.create(recursive:true);
      final copied=<String>[];
      for(var i=0;i<selected.length;i++){
        final ext=p.extension(selected[i].path).isEmpty?'.jpg':p.extension(selected[i].path);
        final target=p.join(folder.path,'photo_'+DateTime.now().microsecondsSinceEpoch.toString()+'_'+i.toString()+ext);
        final copiedPath=(await File(selected[i].path).copy(target)).path;
        copied.add(copiedPath);
        newlyCreatedPhotoPaths.add(copiedPath);
      }
      if(!mounted){
        for(final path in copied){try{final file=File(path);if(await file.exists())await file.delete();}catch(_){}}
        return;
      }
      setState(()=>photoPaths.addAll(copied));
    } catch(e) {
      if(mounted){
        if(copied.isNotEmpty)setState(()=>photoPaths.addAll(copied.where((path)=>!photoPaths.contains(path))));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Bilder konnten nicht vollständig hinzugefügt werden: '+e.toString())));
      }
    }
  }
  Future<void> _removePhoto(String path) async {if(mounted)setState(()=>photoPaths.remove(path));}
  Widget _photoSection()=>section('Bilder & Beobachtungen','Eigene Fotos dauerhaft im lokalen Archiv speichern',Icons.photo_library_outlined,[
    if(photoPaths.isNotEmpty)Wrap(spacing:9,runSpacing:9,children:photoPaths.map((path)=>Stack(children:[
      ClipRRect(borderRadius:BorderRadius.circular(12),child:Image.file(File(path),width:104,height:104,fit:BoxFit.cover,errorBuilder:(_,__,___)=>Container(width:104,height:104,color:C.panel,child:Icon(Icons.broken_image,color:C.muted)))),
      Positioned(right:2,top:2,child:InkWell(onTap:()=>_removePhoto(path),child:Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:Colors.black87,shape:BoxShape.circle),child:const Icon(Icons.close,color:Colors.white,size:15))))
    ])).toList()),
    OutlinedButton.icon(onPressed:_addPhotos,icon:const Icon(Icons.add_photo_alternate_outlined),label:Text(photoPaths.isEmpty?'Fotos hinzufügen':'Weitere Fotos hinzufügen')),
    Text(photoPaths.length.toString()+' Foto(s) gespeichert',style:TextStyle(color:C.blue,fontSize:11)),
  ]);
  Future<void> _loadLinkedEntries() async {
    final id=widget.row?['id'] as int?;
    if(id==null){linksLoaded=true;return;}
    final rows=await ArchiveDb.instance.linksFor(id);
    if(mounted)setState(()=>linkedIds=rows.map((e)=>e['id'] as int).toList());
    linksLoaded=true;
  }
  @override void dispose(){
    for(final c in [title,category,body,notes,tags,sources,intention,materials,method,tradition,safety,quantity,storageLocation,related,botanicalName,habitat,partsUsed,properties,season,book,page]){c.dispose();}
    if(!saved){for(final path in newlyCreatedPhotoPaths){try{final file=File(path);if(file.existsSync())file.deleteSync();}catch(_){}}}
    super.dispose();
  }
  String _categoryLabel(String group,String key){
    final g=group.toLowerCase();
    final plant=g.contains('pflanzen')||g.contains('kräuter')||g.contains('gewürze')||g.contains('blüten')||g.contains('wurzeln')||g.contains('rinden')||g.contains('harze')||g.contains('moose')||g.contains('pilze')||g.contains('bäume');
    final stone=g.contains('stein')||g.contains('kristall')||g.contains('mineral');
    final candle=g.contains('kerzen')||g.contains('wachs');
    final animal=g.contains('insekten')||g.contains('spinnen')||g.contains('spinnweben')||g.contains('federn')||g.contains('knochen')||g.contains('fell')||g.contains('krallen')||g.contains('schuppen');
    final bodyMaterial=g.contains('körper')||g.contains('blut')||g.contains('speichel')||g.contains('urin')||g.contains('haare')||g.contains('nägel');
    final water=g.contains('wasser');
    final oil=g.contains('öle');
    final salt=g.contains('salze');
    final incense=g.contains('räucher');
    final jar=g.contains('spelljars');
    if(key=='name'){
      if(plant)return 'Pflanzenname / Gewürz / verwendete Sorte';
      if(stone)return 'Stein-, Kristall- oder Mineralname';
      if(candle)return 'Kerzenart / Wachsart / Farbton';
      if(animal)return 'Tierart / Fundstück / genaue Bezeichnung';
      if(bodyMaterial)return 'Art der Substanz / genaue Bezeichnung';
      if(water)return 'Wasserart / traditionelle Bezeichnung';
      if(oil)return 'Öltyp / Trägeröl';
      if(salt)return 'Salzart / Mineral- oder Kräuterbestandteil';
      if(incense)return 'Räucherstoff / Harz / Pflanzenart';
      if(jar)return 'Name / Art des Zauberglases';
      return 'Bezeichnung / genauer Typ';
    }
    if(key=='origin'){
      if(plant)return 'Herkunft / Lebensraum / Anbauort';
      if(stone)return 'Fundort / geologische Herkunft';
      if(animal)return 'Fundort / Fundumstände';
      if(bodyMaterial)return 'Persönlicher Bezug / Herkunft (privat)';
      if(water)return 'Herkunft / Sammelort / Sammelzeit';
      if(g.contains('friedhof')||g.contains('erde'))return 'Herkunft / Fundort';
      return 'Herkunft / Vorkommen / Fundort';
    }
    if(key=='parts'){
      if(plant)return 'Verwendeter Pflanzenteil / Bestandteile';
      if(stone)return 'Zusammensetzung / Mineralbestandteile';
      if(candle)return 'Wachs, Docht und weitere Bestandteile';
      if(bodyMaterial)return 'Material / persönliche Zuordnung / Bestandteile';
      if(jar)return 'Glas, Inhalt und einzelne Bestandteile';
      if(oil||salt||incense)return 'Zutaten / Bestandteile / Mischungsverhältnis';
      if(water)return 'Wasserbasis / Zusätze';
      return 'Bestandteile / Material / Beschaffenheit';
    }
    if(key=='properties'){
      if(plant)return 'Aussehen, Duft, Aroma und überlieferte Zuordnungen';
      if(stone)return 'Farbe, Struktur und überlieferte Zuordnungen';
      if(candle)return 'Farbe, Symbolik und traditionelle Zuordnungen';
      if(animal)return 'Merkmale, Symbolik und überlieferte Zuordnungen';
      if(bodyMaterial)return 'Magische Bedeutung, Symbolik und überlieferte Zuordnungen';
      if(water)return 'Art, Eigenschaften und symbolische Bedeutung';
      if(oil||salt||incense)return 'Duft, Beschaffenheit, Zweck und traditionelle Zuordnungen';
      if(jar)return 'Symbolik, Zweck und Bedeutung der Bestandteile';
      return 'Merkmale / Eigenschaften / überlieferte Zuordnungen';
    }
    if(key=='season'){
      if(plant)return 'Saison / Ernte- und Sammelzeit';
      if(stone||animal)return 'Fundbedingungen / besondere Zeitpunkte';
      if(candle)return 'Traditionelle Anlässe / passende Themen';
      if(water)return 'Sammelzeit / Mondphase / Wetterereignis';
      return 'Jahreszeit / Zeitpunkt / besondere Anlässe';
    }
    if(key=='materials'){
      if(plant)return 'Kombinationen / zugeordnete Pflanzen und Elemente';
      if(stone)return 'Kombinationen / zugeordnete Elemente';
      if(candle)return 'Kombinationen mit anderen Farben / Materialien';
      if(jar)return 'Zutatenliste mit Mengen und Bedeutung';
      if(oil)return 'Ölzutaten, Trägeröl und Mengenverhältnisse';
      if(salt)return 'Salze, Kräuter und Mischungsverhältnisse';
      if(incense)return 'Harze, Kräuter, Hölzer und Mischungsverhältnisse';
      if(water)return 'Wasser, Zusätze und Mengen';
      if(bodyMaterial)return 'Verbundene Materialien / symbolische Zuordnungen';
      return 'Zutaten / Bestandteile / Kombinationen / Mengen';
    }
    if(key=='method'){
      if(plant)return 'Sammeln / Trocknen / Aufbewahren / Verwendung';
      if(stone)return 'Verwendung / Pflege / Reinigung / Aufbewahrung';
      if(candle)return 'Herstellung / Vorbereitung / Einsatz / Verwendung';
      if(jar)return 'Herstellung / Befüllen / Verschließen / Aktivierung (Schichtaufbau optional)';
      if(oil)return 'Herstellung / Ansatz / Ziehzeit / Filtern / Aufbewahrung';
      if(salt)return 'Herstellung / Mischen / Trocknen / Aufbewahrung';
      if(incense)return 'Herstellung / Trocknung / Mischung / Anwendung';
      if(water)return 'Sammlung / Herstellung / Zeitpunkt / Aufbewahrung';
      if(animal)return 'Fund sichern / Aufbewahrung / symbolische Verwendung';
      if(bodyMaterial)return 'Überlieferte Verwendung / persönliche Zuordnung';
      return 'Verwendung / Zubereitung / Anwendung / Aufbewahrung';
    }
    return '';
  }
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(top:12),child:TextField(controller:c,minLines:lines,maxLines:lines==1?2:lines,decoration:InputDecoration(labelText:label)));
  Widget section(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:EdgeInsets.only(bottom:14),
    padding:EdgeInsets.fromLTRB(14,13,14,15),
    decoration:BoxDecoration(
      borderRadius:BorderRadius.circular(17),
      gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[C.cardStart,C.cardEnd]),
      border:Border.all(color:C.gold.withValues(alpha:.5))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        Icon(icon,color:C.paleGold,size:21),SizedBox(width:9),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:19)),
          Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
        ])),
        Text('✧',style:TextStyle(color:C.gold,fontSize:18)),
      ]),
      SizedBox(height:8),
      Divider(color:C.gold.withValues(alpha:.25),height:12),
      ...children,
    ]),
  );
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.row==null?'Neuer Eintrag':'Eintrag bearbeiten')),
    body:ListView(padding:EdgeInsets.fromLTRB(15,14,15,28),children:[
      Container(padding:EdgeInsets.all(16),margin:const EdgeInsets.only(bottom:15),
        decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
          gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
          border:Border.all(color:C.gold.withValues(alpha:.7))),
        child:Row(children:[
          Icon(Icons.menu_book,color:C.paleGold,size:30),SizedBox(width:12),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Eintrag ins Grimoire',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),
            Text('Sammle Wissen, halte Details fest und verbinde Zusammenhänge.',
              style:TextStyle(color:C.blue,fontSize:12)),
          ])),
        ])),
      section('Grunddaten','Was möchtest du archivieren?',Icons.auto_awesome,[
        DropdownButtonFormField<String>(initialValue:kind,decoration:const InputDecoration(labelText:'Eintragstyp'),
          items:kinds.map((k)=>DropdownMenuItem(value:k,child:Text(k))).toList(),onChanged:(v)=>setState(()=>kind=v??kind)),
        field(title,'Titel *'),
        if(kind=='Material') ...[
          DropdownButtonFormField<String>(initialValue:materialGroups.contains(category.text)?category.text:null,
            decoration:const InputDecoration(labelText:'Materialgruppe'),
            items:materialGroups.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
            onChanged:(v)=>setState(()=>category.text=v??category.text)),
          field(category,'Eigene Kategorie / genauer Typ'),
        ] else field(category,'Kategorie / Unterkategorie'),
        field(intention,kind=='Material'?'Wofür ist es gedacht? / Zweck und Verwendung':'Absicht / Thema'),
        if(kind=='Material') ...[
          field(botanicalName,_categoryLabel(category.text,'name')),
          field(habitat,_categoryLabel(category.text,'origin')),
          field(partsUsed,_categoryLabel(category.text,'parts')),
          field(properties,_categoryLabel(category.text,'properties'),lines:3),
          field(season,_categoryLabel(category.text,'season')),
        ],
      ]),
      if(kind=='Material')_photoSection(),
      if(widget.row!=null)
        section('Quellen & Überlieferungen','Belege und Fundstellen, die zu diesem Eintrag gehören',Icons.library_books,[
          FutureBuilder<List<Map<String,Object?>>>(future:ArchiveDb.instance.sourcesForTarget('entry',widget.row!['id'] as int),builder:(context,snapshot){
            final linked=snapshot.data??[];
            if(linked.isEmpty)return Text('Noch keine Quellen zugeordnet.',style:TextStyle(color:C.blue,fontSize:12));
            return Column(children:linked.map((source)=>ListTile(
              contentPadding:EdgeInsets.zero,
              leading:Icon(Icons.menu_book,color:C.paleGold),
              title:Text(source['title'] as String,style:TextStyle(color:C.paleGold)),
              subtitle:Text([source['source_type'],source['author'],source['year'],source['locator']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · '),maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),
              trailing:Icon(Icons.open_in_new,color:C.muted,size:17),
              onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>SourceEditorPage(row:source)));if(mounted)setState((){});},
            )).toList());
          }),
          OutlinedButton.icon(onPressed:_chooseSources,icon:const Icon(Icons.add_link),label:Text('Quellen zuordnen (${selectedSourceIds.length})'))
        ]),
      section('Wissen & Überlieferung','Bedeutung, Herkunft und praktische Anwendung',Icons.local_florist,[
        field(body,'Magische Bedeutung / Symbolik / wofür es steht',lines:5),
        field(materials,_categoryLabel(category.text,'materials'),lines:4),
        field(method,_categoryLabel(category.text,'method'),lines:5),
        field(tradition,'Überlieferungen / Brauchtum / Traditionen / Herkunft',lines:4),
        field(safety,'Umgang / Hygiene / Aufbewahrung / Haltbarkeit / rechtliche Hinweise (falls relevant)',lines:3),
      ]),
      if(kind=='Material'&&widget.row!=null)
        section('Verbrauchshistorie','Dokumentiere, wann und wie viel du verwendest',Icons.history,[
          OutlinedButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>MaterialUsagePage(entryId:widget.row!['id'] as int,title:title.text))),icon:const Icon(Icons.history),label:const Text('Verbrauch anzeigen und eintragen')),
        ]),
      section('Mein Bestand','Was ist vorhanden und wo liegt es?',Icons.inventory_2_outlined,[
        field(quantity,'Vorhandene Menge (z. B. 2 Gläser, ca. 50 g, 3 Stück)'),
        field(storageLocation,'Aufbewahrungsort'),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Auf die Nachfüll- / Sammelliste setzen'),subtitle:const Text('Markieren, wenn du es wieder besorgen oder sammeln möchtest.'),value:reorderNeeded,onChanged:(v)=>setState(()=>reorderNeeded=v)),
        if(reorderNeeded)field(reorderNote,'Was und wie viel soll nachgefüllt werden?'),
        DropdownButtonFormField<String>(initialValue:inventory,decoration:const InputDecoration(labelText:'Materialbestand'),
          items:inventoryStates.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
          onChanged:(v)=>setState(()=>inventory=v??inventory)),
        DropdownButtonFormField<String>(initialValue:status,decoration:const InputDecoration(labelText:'Bearbeitungsstatus'),
          items:entryStatuses.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),
          onChanged:(v)=>setState(()=>status=v??status)),
      ]),
      if(kind=='Material'&&widget.row!=null)
        section('In welchen Rezepten kommt es vor?','Verknüpfte Rezepte aus deiner Rezeptverwaltung',Icons.menu_book,[
          FutureBuilder<List<Map<String,Object?>>>(future:ArchiveDb.instance.recipesUsingEntry(widget.row!['id'] as int),builder:(context,snapshot){
            if(snapshot.connectionState==ConnectionState.waiting)return const LinearProgressIndicator();
            final recipes=snapshot.data??[];
            if(recipes.isEmpty)return Text('Dieser Eintrag ist noch keiner Rezeptur zugeordnet.',style:TextStyle(color:C.blue,fontSize:12));
            return Column(children:recipes.map((recipe)=>ListTile(
              contentPadding:EdgeInsets.zero,
              leading:Icon(Icons.auto_awesome,color:C.paleGold),
              title:Text(recipe['title'] as String,style:TextStyle(color:C.paleGold)),
              subtitle:Text('${recipe['recipe_type']} · ${(recipe['purpose'] as String? ?? '').trim()}',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),
              trailing:Icon(Icons.edit_outlined,color:C.muted,size:18),
              onTap:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeEditorPage(row:recipe)));if(mounted)setState((){});},
            )).toList());
          })
        ]),
      section('Wissensnetz','Verbinde diesen Eintrag mit anderen Archiv-Einträgen',Icons.hub,[
        FutureBuilder<List<Map<String,Object?>>>(
          future: ArchiveDb.instance.all(),
          builder:(context,snapshot){
            if(!snapshot.hasData)return const LinearProgressIndicator();
            final candidates=snapshot.data!.where((e)=>e['id']!=widget.row?['id']).toList();
            return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              OutlinedButton.icon(
                onPressed:()async{
                  final chosen=await showDialog<List<int>>(context:context,builder:(ctx){
                    final temp=Set<int>.from(linkedIds);
                    return StatefulBuilder(builder:(ctx,setDialog)=>AlertDialog(
                      backgroundColor:C.panel,
                      title:Text('Einträge verbinden',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic)),
                      content:SizedBox(width:double.maxFinite,height:360,child:candidates.isEmpty
                        ?const Center(child:Text('Lege zuerst weitere Einträge an.'))
                        :ListView(children:candidates.map((e){
                          final id=e['id'] as int;
                          return CheckboxListTile(
                            value:temp.contains(id),activeColor:C.gold,
                            title:Text(e['title'] as String,style:TextStyle(color:C.cream)),
                            subtitle:Text('${e['kind']} · ${e['category']??''}',style:TextStyle(color:C.blue,fontSize:11)),
                            onChanged:(v)=>setDialog(()=>v==true?temp.add(id):temp.remove(id)));
                        }).toList())),
                      actions:[
                        TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Abbrechen')),
                        FilledButton(onPressed:()=>Navigator.pop(ctx,temp.toList()),child:const Text('Übernehmen'))
                      ]));
                  });
                  if(chosen!=null)setState(()=>linkedIds=chosen);
                },
                icon:const Icon(Icons.add_link),label:Text('Verknüpfungen auswählen (${linkedIds.length})')),
              if(linkedIds.isNotEmpty)Wrap(spacing:6,runSpacing:4,children:linkedIds.map((id){
                final match=candidates.where((e)=>e['id']==id).toList();
                if(match.isEmpty)return const SizedBox.shrink();
                return Chip(label:Text(match.first['title'] as String),
                  onDeleted:()=>setState(()=>linkedIds.remove(id)));
              }).toList()),
              if(linkedIds.isEmpty)Padding(padding:EdgeInsets.only(top:8),child:Text('Noch keine direkten Verknüpfungen.',style:TextStyle(color:C.blue,fontSize:12)))
            ]);
          }),
      ]),
      section('Persönliche Notizen','Quellen und dein eigenes Wissen',Icons.auto_stories,[
        field(related,'Weitere Verweise / Stichwörter'),
        field(notes,'Eigene Notizen / persönliche Bedeutung',lines:4),
        field(tags,'Tags (mit Komma trennen)'),
        field(sources,'Quellen / Links',lines:3),
      ]),
      section('Dein physisches Grimoire','Markiere, was du bereits übertragen hast',Icons.bookmark_added_outlined,[
        SwitchListTile(title:const Text('Favorit'),value:favorite,onChanged:(v)=>setState(()=>favorite=v)),
        SwitchListTile(title:const Text('Ins physische Grimoire übertragen'),value:transferred,onChanged:(v)=>setState(()=>transferred=v)),
        if(transferred)...[field(book,'Welches Buch?'),field(page,'Seite')],
      ]),
      const SizedBox(height:4),
      FilledButton.icon(onPressed:saving?null:_save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:Text(saving?'Wird gespeichert ...':'Im Grimoire speichern')),
    ]));
  Future<void> _save()async{
    if(saving)return;
    if(title.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel eingeben.')));return;}
    setState(()=>saving=true);
    try{
      if(widget.row!=null&&!linksLoaded)await _loadLinkedEntries();
      await sourcesLoadFuture;
      if(!mounted)return;
      final savedId=await ArchiveDb.instance.saveEntryWithLinks({'title':title.text.trim(),'kind':kind,'category':category.text,'body':body.text,'notes':notes.text,'tags':tags.text,'sources':sources.text,'intention':intention.text,'materials':materials.text,'method':method.text,'tradition':tradition.text,'safety':safety.text,'quantity':quantity.text,'storage_location':storageLocation.text,'reorder_needed':reorderNeeded?1:0,'reorder_note':reorderNote.text,'related':related.text,'botanical_name':botanicalName.text,'habitat':habitat.text,'parts_used':partsUsed.text,'properties':properties.text,'season':season.text,'photos':jsonEncode(photoPaths),'inventory':inventory,'status':transferred?'Ins Grimoire übertragen':status,'favorite':favorite?1:0,'transferred':transferred?1:0,'book':book.text,'page':page.text},id:widget.row?['id'] as int?,linkedEntryIds:linkedIds,sourceIds:selectedSourceIds);
      saved=true;
      await ArchiveDb.instance._deletePhotoFiles(jsonEncode(removedPhotoPaths({...originalPhotoPaths,...newlyCreatedPhotoPaths},photoPaths)));
      if(mounted)Navigator.pop(context);
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Eintrag konnte nicht vollständig gespeichert werden: $e')));
    }finally{
      if(mounted)setState(()=>saving=false);
    }
  }
}

class OnlineResearchPage extends StatefulWidget {
  const OnlineResearchPage({super.key});
  @override State<OnlineResearchPage> createState()=>_OnlineResearchPageState();
}
class _OnlineResearchPageState extends State<OnlineResearchPage> {
  final query=TextEditingController();
  String topic='Rituale',language='Deutsch';
  bool searching=false;
  String error='';
  List<Map<String,String>> results=[];
  static const topics=['Rituale','Flüche','Spelljars','Zauber & Sprüche','Schutz','Reinigung','Liebe & Bindung','Glück & Wohlstand','Öle & Salze','Räucherwerk','Kräuter & Materialien','Folklore & Überlieferungen'];
  @override void dispose(){query.dispose();super.dispose();}
  String get topicHint {
    switch(topic){
      case 'Flüche': return 'z. B. historischer Fluch, Überlieferung, Bannspruch';
      case 'Spelljars': return 'z. B. Schutz-Spelljar, Zutaten, Schichtaufbau';
      case 'Rituale': return 'z. B. Schutzritual, Jahreskreis, Vollmond';
      case 'Folklore & Überlieferungen': return 'z. B. regionale Bräuche, Volksglaube';
      default: return 'Wonach möchtest du suchen?';
    }
  }
  String _resultUrl(String href){
    if(href.startsWith('//'))href='https:$href';
    final parsed=Uri.tryParse(href);
    if(parsed==null)return '';
    final value=parsed.queryParameters['uddg']??href;
    final uri=Uri.tryParse(value);
    return uri!=null&&(uri.scheme=='http'||uri.scheme=='https')&&uri.host.isNotEmpty?uri.toString():'';
  }
  Future<void> searchOnline()async{
    final term=query.text.trim();
    if(term.isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Gib zuerst einen Suchbegriff ein.')));return;}
    setState(() { searching=true; error=''; results=[]; });
    final lang=language=='Deutsch'?'German':'English';
    final fullQuery='$topic $term witchcraft folklore magical practice $lang';
    try{
      final uri=Uri.https('html.duckduckgo.com','/html/',{'q':fullQuery});
      final response=await http.get(uri,headers:{
        'User-Agent':'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
        'Accept':'text/html,application/xhtml+xml'
      }).timeout(const Duration(seconds:20));
      if(response.statusCode!=200)throw Exception('Suchdienst antwortet mit HTTP ${response.statusCode}.');
      final document=html_parser.parse(response.body);
      final found=<Map<String,String>>[];
      for(final anchor in document.querySelectorAll('a.result__a')){
        final title=anchor.text.trim();
        final href=_resultUrl(anchor.attributes['href']??'');
        final container=anchor.parent?.parent;
        final snippet=(container?.querySelector('.result__snippet')?.text??'').trim();
        if(title.isNotEmpty&&href.isNotEmpty&&!found.any((e)=>e['url']==href)){
          found.add({'title':title,'url':href,'snippet':snippet});
        }
      }
      if(!mounted)return;
      setState(()=>results=found);
      if(found.isEmpty)setState(()=>error='Keine Treffer erhalten. Der Suchdienst kann die Anfrage begrenzen. Versuche einen anderen Suchbegriff.');
    }catch(e){
      if(mounted)setState(()=>error='Die Suche hat nicht funktioniert: $e');
    }finally{if(mounted)setState(()=>searching=false);}
  }
  Future<void> saveResult(Map<String,String> result)async{
    final url=result['url']??'';
    final existing=await ArchiveDb.instance.sources(query:url);
    if(existing.any((e)=>e['url']==url)){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Diese Quelle ist bereits im Quellenarchiv.')));
      return;
    }
    await ArchiveDb.instance.saveSource({'title':result['title']??'Online-Fundstück','source_type':'Webseite','url':url,'tradition':topic,'locator':'Online-Recherche','notes':result['snippet']??'','original_text':result['snippet']??''});
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Fundstück im Quellenarchiv gespeichert.')));
  }
  Future<void> openResult(Map<String,String> result)async{
    final url=result['url']??'';
    if(url.isEmpty)return;
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>WebResearchReader(title:result['title']??'Fundstück',url:url,topic:topic,snippet:result['snippet']??'')));
  }
  Future<void> quickSearch(String term)async{query.text=term;await searchOnline();}
  Widget panel(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.4))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:C.paleGold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),
        Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))
      ]))]),const Divider(),...children
    ]));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Online-Recherche')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:const EdgeInsets.all(14),children:[
        Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),borderRadius:BorderRadius.circular(18),border:Border.all(color:C.gold.withValues(alpha:.55))),
          child:Column(children:[
            Icon(Icons.travel_explore,color:C.paleGold,size:34),const SizedBox(height:8),
            Text('Wissen aus dem Netz entdecken',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:23)),
            const SizedBox(height:5),
            Text('Suchergebnisse erscheinen direkt hier. Öffne Fundstücke in der integrierten Leseseite und speichere interessante Quellen in deinem Archiv.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12,height:1.4))
          ])),
        const SizedBox(height:14),
        panel('Deine Suche','Wähle einen Bereich und gib einen Begriff ein.',Icons.search,[
          DropdownButtonFormField<String>(initialValue:topic,decoration:const InputDecoration(labelText:'Themenbereich'),items:topics.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>topic=v??topic)),
          const SizedBox(height:10),
          TextField(controller:query,textInputAction:TextInputAction.search,onSubmitted:(_)=>searchOnline(),decoration:InputDecoration(labelText:'Suchbegriff',hintText:topicHint,prefixIcon:const Icon(Icons.auto_awesome))),
          const SizedBox(height:12),
          DropdownButtonFormField<String>(initialValue:language,decoration:const InputDecoration(labelText:'Sprache'),items:const [DropdownMenuItem(value:'Deutsch',child:Text('Deutsch')),DropdownMenuItem(value:'English',child:Text('English'))],onChanged:(v)=>setState(()=>language=v??language)),
          const SizedBox(height:12),
          SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:searching?null:searchOnline,icon:searching?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.search),label:Text(searching?'Suche läuft ...':'Im Archivnetz suchen')))
        ]),
        if(searching)const Padding(padding:EdgeInsets.all(18),child:Center(child:CircularProgressIndicator())),
        if(error.isNotEmpty)Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(12)),child:Text(error,style:TextStyle(color:C.cream,fontSize:12))),
        if(results.isNotEmpty)...[
          Text('${results.length} Fundstücke',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:21)),
          const SizedBox(height:8),
          ...results.map((result)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(13),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(14),border:Border.all(color:C.gold.withValues(alpha:.32))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(result['title']??'',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontSize:18)),
            const SizedBox(height:5),
            if((result['snippet']??'').isNotEmpty)Text(result['snippet']!,maxLines:4,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.cream,fontSize:12,height:1.35)),
            const SizedBox(height:8),
            Text(Uri.parse(result['url']!).host,style:TextStyle(color:C.blue,fontSize:10)),
            const SizedBox(height:5),
            Row(children:[
              Expanded(child:OutlinedButton.icon(onPressed:()=>openResult(result),icon:const Icon(Icons.chrome_reader_mode_outlined),label:const Text('Lesen'))),
              const SizedBox(width:8),
              IconButton(tooltip:'Im Quellenarchiv speichern',onPressed:()=>saveResult(result),icon:Icon(Icons.bookmark_add_outlined,color:C.paleGold))
            ])
          ])))
        ],
        panel('Schnellzugriff','Ein Thema antippen und direkt suchen.',Icons.auto_awesome,[
          Wrap(spacing:7,runSpacing:7,children:['Schutzritual','Reinigungsritual','Liebeszauber','Bannspruch','Fluch Überlieferung','Schutz-Spelljar','Glücksritual','Mondritual','Räuchermischung'].map((v)=>ActionChip(label:Text(v),onPressed:searching?null:()=>quickSearch(v))).toList())
        ]),
        Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(13),border:Border.all(color:C.gold.withValues(alpha:.25))),
          child:Text('Die Suche nutzt DuckDuckGo. Webseiten werden von ihren jeweiligen Betreibern bereitgestellt und können sich ändern. COMPENDIUM prüft Inhalte nicht automatisch auf Richtigkeit oder Herkunft. Gespeichert werden Titel, URL und der verfügbare Suchausschnitt; den vollständigen Webseiteninhalt kannst du in der Leseseite ansehen.',style:TextStyle(color:C.cream,fontSize:11,height:1.45)))
      ])));
}

class WebResearchReader extends StatefulWidget {
  final String title,url,topic,snippet;
  const WebResearchReader({super.key,required this.title,required this.url,required this.topic,required this.snippet});
  @override State<WebResearchReader> createState()=>_WebResearchReaderState();
}
class _WebResearchReaderState extends State<WebResearchReader>{
  late final WebViewController controller;
  bool loading=true;
  @override void initState(){
    super.initState();
    controller=WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted:(_){if(mounted)setState(()=>loading=true);},
        onPageFinished:(_){if(mounted)setState(()=>loading=false);},
        onWebResourceError:(error){if(mounted)setState(()=>loading=false);}
      ))
      ..loadRequest(Uri.parse(widget.url));
  }
  Future<void> saveSource()async{
    final existing=await ArchiveDb.instance.sources(query:widget.url);
    if(existing.any((e)=>e['url']==widget.url)){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Diese Quelle ist bereits gespeichert.')));
      return;
    }
    var pageText=widget.snippet;
    try{
      final extracted=await controller.runJavaScriptReturningResult('document.body.innerText');
      final textValue=extracted is String?extracted:extracted.toString();
      if(textValue.trim().isNotEmpty)pageText=textValue.trim().substring(0,textValue.trim().length>50000?50000:textValue.trim().length);
    }catch(_){}
    await ArchiveDb.instance.saveSource({'title':widget.title,'source_type':'Webseite','url':widget.url,'tradition':widget.topic,'locator':'Online-Recherche','notes':widget.snippet,'original_text':pageText});
    if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(pageText.length>widget.snippet.length?'Quelle und Webseiten-Text im Quellenarchiv gespeichert.':'Quelle mit Suchausschnitt gespeichert.')));
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(widget.title,maxLines:1,overflow:TextOverflow.ellipsis),actions:[
      IconButton(tooltip:'Quelle speichern',onPressed:saveSource,icon:const Icon(Icons.bookmark_add_outlined)),
      IconButton(tooltip:'Im Browser öffnen',onPressed:()=>launchUrl(Uri.parse(widget.url),mode:LaunchMode.externalApplication),icon:const Icon(Icons.open_in_browser))
    ]),
    body:Stack(children:[WebViewWidget(controller:controller),if(loading)const LinearProgressIndicator()])
  );
}

class ImportPage extends StatefulWidget{const ImportPage({super.key});@override State<ImportPage> createState()=>_ImportPageState();}
class _ImportPageState extends State<ImportPage>{
  final title=TextEditingController(),source=TextEditingController(),original=TextEditingController();
  @override void dispose(){title.dispose();source.dispose();original.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text('Magischer Import')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:EdgeInsets.fromLTRB(15,14,15,28),children:[
        Container(padding:EdgeInsets.all(17),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
            gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),
            border:Border.all(color:C.gold.withValues(alpha:.62))),
          child:Column(children:[
            Icon(Icons.auto_stories,color:C.paleGold,size:34),
            SizedBox(height:8),
            Text('Wissen bewahren',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:24)),
            SizedBox(height:5),
            Text('Originaltexte, Transkripte und Fundstücke an einem sicheren Ort sammeln.',
              textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),
            SizedBox(height:10),const OrnamentalDivider(),
          ])),
        SizedBox(height:14),
        Container(padding:EdgeInsets.all(15),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
            color:C.panel,border:Border.all(color:C.gold.withValues(alpha:.4))),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Neue Quelle',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:20)),
            const SizedBox(height:8),
            TextField(controller:title,decoration:const InputDecoration(labelText:'Titel')),
            const SizedBox(height:10),
            TextField(controller:source,decoration:const InputDecoration(labelText:'Quelle / Link')),
            const SizedBox(height:10),
            TextField(controller:original,minLines:10,maxLines:18,
              decoration:const InputDecoration(labelText:'Originaltext / Transkript',alignLabelWithHint:true)),
            const SizedBox(height:14),
            SizedBox(width:double.infinity,child:FilledButton.icon(
              onPressed:()async{
                await ArchiveDb.instance.save({'title':title.text.trim().isEmpty?'Import':title.text.trim(),
                  'kind':'Import','category':'','body':original.text,'notes':'','tags':'','sources':source.text,
                  'favorite':0,'transferred':0,'book':'','page':''});
                title.clear();source.clear();original.clear();
                if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Import gespeichert.')));
              },icon:const Icon(Icons.save),label:const Text('Im Archiv bewahren'))),
          ])),
      ])),
  );
}


const recipeTypes=['Öle','Salze','Räuchermischungen','Spelljars'];
class RecipePage extends StatefulWidget{const RecipePage({super.key});@override State<RecipePage> createState()=>_RecipePageState();}
class _RecipePageState extends State<RecipePage>{
  final search=TextEditingController();String? selectedType;
  late Future<List<Map<String,Object?>>> future=ArchiveDb.instance.recipes();
  void reload()=>setState(()=>future=ArchiveDb.instance.recipes(type:selectedType,query:search.text));
  Future<void> open([Map<String,Object?>? row])async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>RecipeEditorPage(row:row)));reload();}
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Rezeptverwaltung'),actions:[IconButton(onPressed:()=>open(),icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
      Container(margin:const EdgeInsets.fromLTRB(14,14,14,10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.55))),child:Row(children:[Icon(Icons.menu_book,color:C.paleGold,size:30),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('DIE REZEPTSAMMLUNG',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),Text('Öle · Salze · Räucherwerk · Spelljars',style:TextStyle(color:C.blue,fontSize:11))]))])),
      Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:TextField(controller:search,onChanged:(_)=>reload(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Rezepte durchsuchen ...'))),
      SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:12,vertical:5),children:[ChoiceChip(label:const Text('Alle'),selected:selectedType==null,onSelected:(_){selectedType=null;reload();}),...recipeTypes.map((t)=>Padding(padding:const EdgeInsets.only(left:6),child:ChoiceChip(label:Text(t),selected:selectedType==t,onSelected:(_){selectedType=t;reload();})))])),
      Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());final rows=snapshot.data!;if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.receipt_long,color:C.gold,size:46),const SizedBox(height:12),Text('Deine Rezeptsammlung ist noch leer',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:20)),const SizedBox(height:7),Text('Lege eigene Mischungen und Herstellungsweisen an.',textAlign:TextAlign.center,style:TextStyle(color:C.blue)),const SizedBox(height:14),FilledButton.icon(onPressed:()=>open(),icon:const Icon(Icons.add),label:const Text('Erstes Rezept anlegen'))])));return ListView(padding:const EdgeInsets.all(14),children:rows.map((r)=>Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),child:ListTile(leading:Icon(Icons.auto_awesome,color:C.paleGold),title:Text(r['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:18)),subtitle:Text('${r['recipe_type']} · ${(r['purpose'] as String? ?? '').trim()}',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:C.blue,fontSize:11)),trailing:const Icon(Icons.chevron_right,color:C.gold),onTap:()=>open(r)))).toList());}))
    ])),floatingActionButton:FloatingActionButton.extended(onPressed:()=>open(),backgroundColor:C.gold,foregroundColor:C.black,icon:const Icon(Icons.add),label:const Text('Rezept')));
}
class RecipeEditorPage extends StatefulWidget{final Map<String,Object?>? row;const RecipeEditorPage({super.key,this.row});@override State<RecipeEditorPage> createState()=>_RecipeEditorPageState();}
class _RecipeEditorPageState extends State<RecipeEditorPage>{
  late final title=TextEditingController(text:widget.row?['title'] as String? ?? '');
  late final purpose=TextEditingController(text:widget.row?['purpose'] as String? ?? '');
  late final ingredients=TextEditingController(text:widget.row?['ingredients'] as String? ?? '');
  late final method=TextEditingController(text:widget.row?['method'] as String? ?? '');
  late final preparation=TextEditingController(text:widget.row?['preparation_time'] as String? ?? '');
  late final steeping=TextEditingController(text:widget.row?['steeping_time'] as String? ?? '');
  late final shelfLife=TextEditingController(text:widget.row?['shelf_life'] as String? ?? '');
  late final storage=TextEditingController(text:widget.row?['storage'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late final sources=TextEditingController(text:widget.row?['sources'] as String? ?? '');
  late String type=widget.row?['recipe_type'] as String? ?? recipeTypes.first;
  List<int> selectedEntryIds=[];
  List<int> selectedSourceIds=[];
  bool sourcesLoaded=false,saving=false;
  late Future<void> sourcesLoadFuture;
  late Future<List<Map<String,Object?>>> materialEntries=ArchiveDb.instance.all(kind:'Material');
  @override void initState(){super.initState();try{selectedEntryIds=(jsonDecode(widget.row?['ingredient_entry_ids'] as String? ?? '[]') as List).whereType<int>().toList();}catch(_){selectedEntryIds=[];}sourcesLoadFuture=_loadLinkedSources();}
  Future<void> _loadLinkedSources()async{
    final id=widget.row?['id'] as int?;
    if(id==null){sourcesLoaded=true;return;}
    final rows=await ArchiveDb.instance.sourcesForTarget('recipe',id);
    if(mounted)setState(()=>selectedSourceIds=rows.map((r)=>r['id'] as int).toList());
    sourcesLoaded=true;
  }
  Future<void> _chooseSources()async{
    final rows=await ArchiveDb.instance.sources();
    if(!mounted)return;
    final selected=Set<int>.from(selectedSourceIds);
    final result=await showDialog<List<int>>(context:context,builder:(dialogContext){
      var query='';
      return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(
        title:const Text('Quellen zuordnen'),
        content:SizedBox(width:420,height:460,child:Column(children:[
          TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Quellen durchsuchen ...'),onChanged:(v)=>setDialogState(()=>query=v.toLowerCase())),
          const SizedBox(height:8),
          Expanded(child:ListView(children:rows.where((r)=>query.isEmpty||['title','author','tradition','source_type'].any((k)=>((r[k] as String?)??'').toLowerCase().contains(query))).map((r){
            final id=r['id'] as int;
            return CheckboxListTile(value:selected.contains(id),title:Text(r['title'] as String),subtitle:Text([r['source_type'],r['author'],r['tradition']].where((v)=>v!=null&&v.toString().isNotEmpty).join(' · ')),onChanged:(v)=>setDialogState(()=>v==true?selected.add(id):selected.remove(id)));
          }).toList()))
        ])),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(dialogContext,selected.toList()),child:Text('Übernehmen (${selected.length})'))]
      ));
    });
    if(result!=null&&mounted)setState(()=>selectedSourceIds=result);
  }
  Future<void> addMissingToReplenishment(List<Map<String,Object?>> missing)async{
    var added=0;
    var alreadyListed=0;
    for(final entry in missing){
      final id=entry['id'] as int;
      if((entry['reorder_needed'] as int? ?? 0)==1){alreadyListed++;continue;}
      await ArchiveDb.instance.save({'reorder_needed':1},id:id);
      added++;
    }
    if(!mounted)return;
    setState(()=>materialEntries=ArchiveDb.instance.all(kind:'Material'));
    final message=added==0
      ? 'Alle fehlenden Zutaten stehen bereits auf deiner Nachfüllliste.'
      : '$added ${added==1?'Zutat wurde':'Zutaten wurden'} zur Nachfüllliste hinzugefügt${alreadyListed>0?' · $alreadyListed bereits enthalten':''}.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
  }
  Future<void> chooseMaterials()async{
    final entries=await materialEntries;
    if(!mounted)return;
    final selected=Set<int>.from(selectedEntryIds);
    final result=await showDialog<List<int>>(context:context,builder:(dialogContext){
      var query='';
      return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(
        title:const Text('Zutaten aus dem Lexikon auswählen'),
        content:SizedBox(width:420,height:460,child:Column(children:[
          TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Materialien suchen ...'),onChanged:(v)=>setDialogState(()=>query=v.toLowerCase())),
          const SizedBox(height:8),
          Expanded(child:ListView(children:entries.where((e)=>query.isEmpty||['title','category','botanical_name'].any((k)=>((e[k] as String?)??'').toLowerCase().contains(query))).map((entry){
            final id=entry['id'] as int;
            return CheckboxListTile(value:selected.contains(id),title:Text(entry['title'] as String),subtitle:Text((entry['category'] as String?)??'Material'),onChanged:(checked)=>setDialogState(()=>checked==true?selected.add(id):selected.remove(id)));
          }).toList()))
        ])),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(dialogContext,selected.toList()),child:Text('Übernehmen (${selected.length})'))]
      ));
    });
    if(result!=null&&mounted)setState(()=>selectedEntryIds=result);
  }
  @override void dispose(){for(final c in [title,purpose,ingredients,method,preparation,steeping,shelfLife,storage,notes,sources]){c.dispose();}super.dispose();}
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(top:11),child:TextField(controller:c,minLines:lines,maxLines:lines==1?2:lines,decoration:InputDecoration(labelText:label)));
  Widget panel(String heading,String subtitle,IconData icon,List<Widget> children)=>Container(margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(14),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.4))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon,color:C.paleGold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(heading,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))]))]),const Divider(),...children]));
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.row==null?'Neues Rezept':'Rezept bearbeiten'),actions:[if(widget.row!=null)IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Rezept löschen?'),content:const Text('Dieser Eintrag wird dauerhaft gelöscht.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Löschen'))]));if(ok==true){await ArchiveDb.instance.deleteRecipe(widget.row!['id'] as int);if(mounted)Navigator.pop(context);}})]),body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
    panel('Grunddaten','Art und Zweck deiner Mischung',Icons.auto_awesome,[DropdownButtonFormField<String>(initialValue:type,decoration:const InputDecoration(labelText:'Rezeptbereich'),items:recipeTypes.map((t)=>DropdownMenuItem(value:t,child:Text(t))).toList(),onChanged:(v)=>setState(()=>type=v??type)),field(title,'Rezeptname *'),field(purpose,'Wofür ist das Rezept gedacht? / Bedeutung und Zuordnung',lines:3)]),
    panel('Zutaten','Mengen, Einheiten und Bestandteile',Icons.spa_outlined,[
      Text('Lexikon-Zutaten',style:TextStyle(color:C.paleGold,fontSize:14)),
      Text('Wähle vorhandene Pflanzen, Gewürze, Öle, Salze, Steine oder andere Materialien aus deinem Archiv.',style:TextStyle(color:C.blue,fontSize:11)),
      const SizedBox(height:8),
      if(selectedEntryIds.isNotEmpty)FutureBuilder<List<Map<String,Object?>>>(future:materialEntries,builder:(context,snapshot){
        final rows=snapshot.data??[];
        final selectedRows=rows.where((e)=>selectedEntryIds.contains(e['id'])).toList();
        final available=selectedRows.where((e)=>e['inventory']=='Besitze ich'||e['inventory']=='Teilweise vorhanden').toList();
        final missing=selectedRows.where((e)=>e['inventory']=='Aufgebraucht'||e['inventory']=='Möchte ich haben').toList();
        final unknown=selectedRows.where((e)=>e['inventory']==null||e['inventory']=='Unbekannt').toList();
        return Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Wrap(spacing:6,runSpacing:5,children:selectedRows.map((e)=>InputChip(label:Text(e['title'] as String),onPressed:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:e)));if(mounted)setState(()=>materialEntries=ArchiveDb.instance.all(kind:'Material'));},onDeleted:()=>setState(()=>selectedEntryIds.remove(e['id'] as int)))).toList()),
          const SizedBox(height:10),
          Container(width:double.infinity,padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:C.navy,borderRadius:BorderRadius.circular(13),border:Border.all(color:C.gold.withValues(alpha:.3))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Row(children:[Icon(Icons.fact_check_outlined,color:C.paleGold,size:19),const SizedBox(width:8),Text('Verfügbarkeit der Zutaten',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:17))]),
              const SizedBox(height:8),
              Row(children:[Expanded(child:Text('Vorhanden / teilweise',style:TextStyle(color:C.cream,fontSize:12))),Text('${available.length}',style:TextStyle(color:const Color(0xFF9BC49A),fontWeight:FontWeight.w700))]),
              Row(children:[Expanded(child:Text('Fehlt / aufgebraucht',style:TextStyle(color:C.cream,fontSize:12))),Text('${missing.length}',style:TextStyle(color:const Color(0xFFE59A91),fontWeight:FontWeight.w700))]),
              Row(children:[Expanded(child:Text('Bestand unbekannt',style:TextStyle(color:C.cream,fontSize:12))),Text('${unknown.length}',style:TextStyle(color:C.blue,fontWeight:FontWeight.w700))]),
              const SizedBox(height:7),
              if(missing.isNotEmpty)...[
                Text('Fehlende Zutaten',style:TextStyle(color:C.paleGold,fontSize:12,fontWeight:FontWeight.w600)),
                ...missing.map((e)=>Text('• ${e['title']} · ${e['inventory']}',style:TextStyle(color:const Color(0xFFE59A91),fontSize:11))),
                const SizedBox(height:9),
                SizedBox(width:double.infinity,child:OutlinedButton.icon(
                  onPressed:()=>addMissingToReplenishment(missing),
                  icon:const Icon(Icons.playlist_add),
                  label:const Text('Fehlende Zutaten zur Nachfüllliste hinzufügen'),
                )),
              ],
              if(unknown.isNotEmpty)...[
                const SizedBox(height:5),Text('Noch prüfen',style:TextStyle(color:C.blue,fontSize:11,fontWeight:FontWeight.w600)),
                ...unknown.map((e)=>Text('• ${e['title']}',style:TextStyle(color:C.blue,fontSize:11))),
              ],
              if(selectedRows.isNotEmpty&&missing.isEmpty&&unknown.isEmpty)
                Text('Alle verknüpften Zutaten sind laut deinem Lexikon vorhanden.',style:TextStyle(color:const Color(0xFF9BC49A),fontSize:11)),
              const SizedBox(height:5),
              Text('Die Prüfung basiert auf deinen Bestandsangaben. Mengen und Rezeptbedarf werden nicht automatisch verrechnet.',style:TextStyle(color:C.muted,fontSize:10)),
            ])
          ),
        ]);
      }),
      OutlinedButton.icon(onPressed:chooseMaterials,icon:const Icon(Icons.library_add),label:const Text('Aus Materiallexikon auswählen')),
      field(ingredients,'Menge, Einheit und besondere Hinweise (z. B. 2 TL, getrocknet)',lines:5)
    ]),
    panel('Herstellung','Schritt für Schritt dokumentieren',Icons.auto_awesome_motion,[field(method,type=='Spelljars'?'Herstellung / Befüllen / Verschließen / Aktivierung (Schichtaufbau optional)':'Herstellungsschritte / Reihenfolge / Hinweise',lines:8),field(preparation,'Vorbereitungs- oder Herstellungszeit'),field(steeping,type=='Öle'?'Ansatz- / Ziehzeit':'Trocken-, Reife- oder Ruhezeit')]),
    panel('Aufbewahrung','Haltbarkeit und Lagerung festhalten',Icons.inventory_2_outlined,[field(shelfLife,'Haltbarkeit / empfohlenes Verbrauchsdatum'),field(storage,'Aufbewahrung / Behälter / Lagerbedingungen',lines:3)]),
    panel('Überlieferung & Notizen','Eigene Bedeutungen und Quellen',Icons.auto_stories,[field(notes,'Persönliche Notizen / Traditionen / Symbolik',lines:5),field(sources,'Zusätzliche Quellenangaben / freie Links',lines:3),const SizedBox(height:8),Text('Verknüpfte Quellen aus deinem Quellenarchiv',style:TextStyle(color:C.paleGold,fontSize:13)),Text('Ordne Bücher, Webseiten, Videos und Überlieferungen direkt diesem Rezept zu.',style:TextStyle(color:C.blue,fontSize:11)),if(selectedSourceIds.isNotEmpty)FutureBuilder<List<Map<String,Object?>>>(future:ArchiveDb.instance.sources(),builder:(context,snapshot){final rows=snapshot.data??[];final chosen=rows.where((r)=>selectedSourceIds.contains(r['id'])).toList();return Wrap(spacing:6,runSpacing:5,children:chosen.map((r)=>InputChip(label:Text(r['title'] as String),onDeleted:()=>setState(()=>selectedSourceIds.remove(r['id'] as int)))).toList());}),if(selectedSourceIds.isEmpty)Text('Noch keine Archivquellen verknüpft.',style:TextStyle(color:C.muted,fontSize:11)),OutlinedButton.icon(onPressed:_chooseSources,icon:const Icon(Icons.library_add),label:Text('Quellenarchiv durchsuchen (${selectedSourceIds.length})'))]),
    FilledButton.icon(onPressed:saving?null:save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:Text(saving?'Wird gespeichert ...':'Rezept speichern'))
  ])));
  Future<void> save()async{
    if(saving)return;
    if(title.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Rezeptnamen eingeben.')));return;}
    setState(()=>saving=true);
    try{
      await sourcesLoadFuture;
      if(!mounted)return;
      await ArchiveDb.instance.saveRecipe({'title':title.text.trim(),'recipe_type':type,'purpose':purpose.text.trim(),'ingredients':ingredients.text,'method':method.text,'preparation_time':preparation.text,'steeping_time':steeping.text,'shelf_life':shelfLife.text,'storage':storage.text,'notes':notes.text,'sources':sources.text,'ingredient_entry_ids':jsonEncode(selectedEntryIds)},id:widget.row?['id'] as int?,sourceIds:selectedSourceIds);
      if(mounted)Navigator.pop(context);
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Rezept konnte nicht gespeichert werden: $e')));
    }finally{
      if(mounted)setState(()=>saving=false);
    }
  }
}

class SourceArchivePage extends StatefulWidget {
  const SourceArchivePage({super.key});
  @override State<SourceArchivePage> createState()=>_SourceArchivePageState();
}
class _SourceArchivePageState extends State<SourceArchivePage>{
  final search=TextEditingController();
  late Future<List<Map<String,Object?>>> future=ArchiveDb.instance.sources();
  @override void dispose(){search.dispose();super.dispose();}
  void reload()=>setState(()=>future=ArchiveDb.instance.sources(query:search.text));
  Future<void> openEditor([Map<String,Object?>? row])async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>SourceEditorPage(row:row)));reload();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Quellen & Überlieferungen'),actions:[IconButton(onPressed:()=>openEditor(),icon:const Icon(Icons.add))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:Column(children:[
      Container(margin:const EdgeInsets.fromLTRB(14,14,14,10),padding:const EdgeInsets.all(15),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),borderRadius:BorderRadius.circular(17),border:Border.all(color:C.gold.withValues(alpha:.55))),child:Row(children:[Icon(Icons.library_books,color:C.paleGold,size:30),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('QUELLEN · TRADITIONEN',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),Text('Bücher, Webseiten, Videos und überlieferte Fundstücke bewahren.',style:TextStyle(color:C.blue,fontSize:11))]))])),
      Padding(padding:const EdgeInsets.fromLTRB(14,0,14,10),child:TextField(controller:search,onChanged:(_)=>reload(),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Quellen durchsuchen ...'))),
      Expanded(child:FutureBuilder<List<Map<String,Object?>>>(future:future,builder:(context,snapshot){
        if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
        final rows=snapshot.data!;
        if(rows.isEmpty)return Center(child:Padding(padding:const EdgeInsets.all(25),child:Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.auto_stories,color:C.gold,size:44),const SizedBox(height:12),Text(search.text.isEmpty?'Dein Quellenarchiv ist noch leer':'Keine Quellen gefunden',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),const SizedBox(height:7),Text('Lege Bücher, Webseiten, Videos, Transkripte oder mündliche Überlieferungen an.',textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),const SizedBox(height:14),FilledButton.icon(onPressed:()=>openEditor(),icon:const Icon(Icons.add),label:const Text('Erste Quelle anlegen'))])));
        return ListView.builder(padding:const EdgeInsets.fromLTRB(14,3,14,20),itemCount:rows.length,itemBuilder:(context,index){final row=rows[index];final meta=[row['source_type'],row['author'],row['year'],row['tradition']].where((v)=>v!=null&&v.toString().trim().isNotEmpty).join(' · ');return Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(15),border:Border.all(color:C.gold.withValues(alpha:.4))),child:ListTile(leading:Icon(Icons.menu_book,color:C.paleGold),title:Text(row['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:17)),subtitle:Text(meta.isEmpty?'Quelle ohne weitere Angaben':meta,style:TextStyle(color:C.blue,fontSize:11)),onTap:()=>openEditor(row),trailing:Icon(Icons.edit_outlined,color:C.muted)));});
      }))
    ]))),
    floatingActionButton:FloatingActionButton(onPressed:()=>openEditor(),backgroundColor:C.gold,foregroundColor:C.black,child:const Icon(Icons.add)));
}
class SourceEditorPage extends StatefulWidget{
  final Map<String,Object?>? row;const SourceEditorPage({super.key,this.row});
  @override State<SourceEditorPage> createState()=>_SourceEditorPageState();
}
class _SourceEditorPageState extends State<SourceEditorPage>{
  late final title=TextEditingController(text:widget.row?['title'] as String? ?? '');
  late final author=TextEditingController(text:widget.row?['author'] as String? ?? '');
  late final year=TextEditingController(text:widget.row?['year'] as String? ?? '');
  late final url=TextEditingController(text:widget.row?['url'] as String? ?? '');
  late final tradition=TextEditingController(text:widget.row?['tradition'] as String? ?? '');
  late final locator=TextEditingController(text:widget.row?['locator'] as String? ?? '');
  late final notes=TextEditingController(text:widget.row?['notes'] as String? ?? '');
  late final original=TextEditingController(text:widget.row?['original_text'] as String? ?? '');
  late String sourceType=widget.row?['source_type'] as String? ?? 'Buch';
  List<Map<String,Object?>> selectedTargets=[];
  bool targetsLoaded=false,saving=false;
  late Future<void> targetsLoadFuture;
  final sourceTypes=['Buch','Webseite','Video','TikTok / Social Media','Transkript','Mündliche Überlieferung','Zeitschrift / Artikel','Sonstiges'];
  @override void initState(){super.initState();targetsLoadFuture=_loadTargets();}
  Future<void> _loadTargets()async{
    final id=widget.row?['id'] as int?;if(id==null){targetsLoaded=true;return;}
    final rows=await ArchiveDb.instance.linkedItemsForSource(id);
    if(mounted)setState(()=>selectedTargets=rows.map((r)=>{'target_type':r['target_type'],'target_id':r['target_id'],'title':r['title'],'subtitle':r['subtitle']}).toList());targetsLoaded=true;
  }
  @override void dispose(){for(final c in [title,author,year,url,tradition,locator,notes,original]){c.dispose();}super.dispose();}
  Widget field(TextEditingController c,String label,{int lines=1})=>Padding(padding:const EdgeInsets.only(top:10),child:TextField(controller:c,minLines:lines,maxLines:lines==1?2:lines,decoration:InputDecoration(labelText:label)));
  Widget panel(String heading,String subtitle,IconData icon,List<Widget> children)=>Container(margin:const EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(14),decoration:BoxDecoration(gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),borderRadius:BorderRadius.circular(16),border:Border.all(color:C.gold.withValues(alpha:.4))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Icon(icon,color:C.paleGold),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(heading,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,fontSize:19)),Text(subtitle,style:TextStyle(color:C.blue,fontSize:11))]))]),const Divider(),...children]));
  Future<void> chooseTargets()async{
    final entries=await ArchiveDb.instance.all();final recipes=await ArchiveDb.instance.recipes();if(!mounted)return;
    final selected=Set<String>.from(selectedTargets.map((v)=>'${v['target_type']}:${v['target_id']}'));
    final result=await showDialog<List<String>>(context:context,builder:(dialogContext){var query='';return StatefulBuilder(builder:(context,setDialogState)=>AlertDialog(title:const Text('Einträge und Rezepte verknüpfen'),content:SizedBox(width:430,height:480,child:Column(children:[
      TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Archiv durchsuchen ...'),onChanged:(v)=>setDialogState(()=>query=v.toLowerCase())),
      Expanded(child:ListView(children:[
        Text('ARCHIVEINTRÄGE',style:TextStyle(color:C.gold,fontSize:11)),
        ...entries.where((e)=>query.isEmpty||['title','category','kind'].any((k)=>((e[k] as String?)??'').toLowerCase().contains(query))).map((e){final id=e['id'] as int,key='entry:$id';return CheckboxListTile(value:selected.contains(key),title:Text(e['title'] as String),subtitle:Text('Eintrag · ${e['kind']}'),onChanged:(v)=>setDialogState(()=>v==true?selected.add(key):selected.remove(key)));}),
        const Divider(),Text('REZEPTE',style:TextStyle(color:C.gold,fontSize:11)),
        ...recipes.where((e)=>query.isEmpty||['title','recipe_type'].any((k)=>((e[k] as String?)??'').toLowerCase().contains(query))).map((e){final id=e['id'] as int,key='recipe:$id';return CheckboxListTile(value:selected.contains(key),title:Text(e['title'] as String),subtitle:Text('Rezept · ${e['recipe_type']}'),onChanged:(v)=>setDialogState(()=>v==true?selected.add(key):selected.remove(key)));})
      ]))
    ])),actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(dialogContext,selected.toList()),child:Text('Übernehmen (${selected.length})'))]));});
    if(result!=null&&mounted){final all=[...entries.map((e)=>{'target_type':'entry','target_id':e['id'],'title':e['title'],'subtitle':'Eintrag · ${e['kind']}'}),...recipes.map((e)=>{'target_type':'recipe','target_id':e['id'],'title':e['title'],'subtitle':'Rezept · ${e['recipe_type']}'})];setState(()=>selectedTargets=all.where((v)=>result.contains('${v['target_type']}:${v['target_id']}')).toList());}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.row==null?'Neue Quelle':'Quelle bearbeiten'),actions:[if(widget.row!=null)IconButton(icon:const Icon(Icons.delete_outline),onPressed:()async{final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Quelle löschen?'),content:const Text('Die Quelle und ihre Verknüpfungen werden gelöscht.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Abbrechen')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Löschen'))]));if(ok==true){await ArchiveDb.instance.deleteSource(widget.row!['id'] as int);if(mounted)Navigator.pop(context);}})]),body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),child:ListView(padding:const EdgeInsets.all(14),children:[
    panel('Fundstelle','Was ist deine Quelle?',Icons.library_books,[field(title,'Titel / Bezeichnung *'),DropdownButtonFormField<String>(initialValue:sourceType,decoration:const InputDecoration(labelText:'Quellenart'),items:sourceTypes.map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>sourceType=v??sourceType)),field(author,'Autor / Urheber / Kanal'),field(year,'Erscheinungsjahr / Datum'),field(url,'URL / Link'),field(locator,'Fundstelle: Seite, Kapitel, Abschnitt oder Zeitstempel'),field(tradition,'Tradition / Herkunft / kultureller Zusammenhang')]),
    panel('Inhalt & eigene Einordnung','Was möchtest du daraus bewahren?',Icons.auto_stories,[field(notes,'Zusammenfassung / eigene Notizen / interessante Bedeutungen',lines:5),field(original,'Originaltext / Transkript / Zitat-Auszug',lines:8)]),
    panel('Verknüpfungen','Eine Quelle kann mehreren Einträgen und Rezepten zugeordnet werden.',Icons.hub,[if(selectedTargets.isNotEmpty)Wrap(spacing:6,runSpacing:5,children:selectedTargets.map((v)=>InputChip(label:Text(v['title'] as String),onDeleted:()=>setState(()=>selectedTargets.removeWhere((x)=>x['target_type']==v['target_type']&&x['target_id']==v['target_id'])))).toList()),if(selectedTargets.isEmpty)Text('Noch keine Verknüpfungen ausgewählt.',style:TextStyle(color:C.blue,fontSize:12)),OutlinedButton.icon(onPressed:chooseTargets,icon:const Icon(Icons.add_link),label:Text('Einträge & Rezepte auswählen (${selectedTargets.length})'))]),
    FilledButton.icon(onPressed:saving?null:save,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save),label:Text(saving?'Wird gespeichert ...':'Quelle speichern'))
  ]))),
  );
  Future<void> save()async{
    if(saving)return;
    if(title.text.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Bitte einen Titel eingeben.')));return;}
    setState(()=>saving=true);
    try{
      await targetsLoadFuture;
      if(!mounted)return;
      await ArchiveDb.instance.saveSource({'title':title.text.trim(),'source_type':sourceType,'author':author.text.trim(),'year':year.text.trim(),'url':url.text.trim(),'tradition':tradition.text.trim(),'locator':locator.text.trim(),'notes':notes.text,'original_text':original.text},id:widget.row?['id'] as int?,targets:selectedTargets);
      if(mounted)Navigator.pop(context);
    }catch(e){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Quelle konnte nicht gespeichert werden: $e')));
    }finally{
      if(mounted)setState(()=>saving=false);
    }
  }
}

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});
  @override State<JournalPage> createState()=>_JournalPageState();
}
class _JournalPageState extends State<JournalPage> {
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text('Magisches Journal'),actions:[
      IconButton(onPressed:_new,icon:Icon(Icons.add))
    ]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:FutureBuilder(future:ArchiveDb.instance.all(kind:'Journal'),builder:(context,s){
        if(!s.hasData)return Center(child:CircularProgressIndicator());
        final rows=s.data!;
        if(rows.isEmpty)return Center(child:Padding(padding:EdgeInsets.all(25),
          child:Container(padding:EdgeInsets.all(22),
            decoration:BoxDecoration(borderRadius:BorderRadius.circular(20),
              gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),
              border:Border.all(color:C.gold.withValues(alpha:.55))),
            child:Column(mainAxisSize:MainAxisSize.min,children:[
              Icon(Icons.edit_note,color:C.paleGold,size:48),
              SizedBox(height:12),
              Text('Dein Journal ist noch leer',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:21)),
              SizedBox(height:7),
              Text('Halte Gedanken, Beobachtungen und persönliche Notizen fest.',
                textAlign:TextAlign.center,style:TextStyle(color:C.blue)),
              SizedBox(height:15),
              FilledButton.icon(onPressed:_new,icon:Icon(Icons.add),label:const Text('Ersten Eintrag schreiben')),
            ]))));
        return ListView(padding:EdgeInsets.fromLTRB(14,14,14,24),children:[
          Container(padding:EdgeInsets.all(15),margin:const EdgeInsets.only(bottom:13),
            decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
              gradient:LinearGradient(colors:[C.gradientStart,C.gradientEnd]),
              border:Border.all(color:C.gold.withValues(alpha:.55))),
            child:Row(children:[
              Icon(Icons.nightlight_round,color:C.paleGold,size:27),SizedBox(width:11),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Deine Chronik',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:22)),
                Text('Gedanken und Erlebnisse, die du bewahren möchtest',style:TextStyle(color:C.blue,fontSize:11)),
              ])),Text('✧  ☾',style:TextStyle(color:C.gold,fontSize:16)),
            ])),
          ...rows.map((r)=>Container(
            margin:EdgeInsets.only(bottom:10),
            decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),
              gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
              border:Border.all(color:C.gold.withValues(alpha:.42))),
            child:ListTile(
              contentPadding:EdgeInsets.symmetric(horizontal:14,vertical:7),
              leading:Icon(Icons.bookmark_border,color:C.paleGold,size:25),
              title:Text(r['title'] as String,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:17)),
              subtitle:Text((r['body'] as String? ?? '').replaceAll('\\n',' '),maxLines:2,overflow:TextOverflow.ellipsis,
                style:TextStyle(color:C.blue,fontSize:12)),
              onTap:()=>_edit(r),
              trailing:IconButton(icon:Icon(Icons.delete_outline,color:C.muted),onPressed:()async{
                await ArchiveDb.instance.delete(r['id'] as int);setState((){});
              }),
            ))),
        ]);
      })),
  );
  Future<void> _new()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>const EntryPage(initialKind:'Journal')));setState((){});}
  Future<void> _edit(Map<String,Object?> row)async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>EntryPage(row:row)));setState((){});}
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override State<SettingsPage> createState()=>_SettingsPageState();
}
class _SettingsPageState extends State<SettingsPage> {
  bool busy=false;
  String message='';
  Future<void> backup() async {
    setState(()=>busy=true);
    try {
      final dir=await getApplicationDocumentsDirectory();
      final file=File('${dir.path}/COMPENDIUM_Backup_${DateTime.now().toIso8601String().substring(0,10)}.json');
      await file.writeAsString(await ArchiveDb.instance.makeBackup());
      await Share.shareXFiles([XFile(file.path)],text:'COMPENDIUM Datensicherung');
      if(mounted)setState(()=>message='Sicherungsdatei wurde erstellt.');
    } catch(e) { if(mounted)setState(()=>message='Sicherung fehlgeschlagen: $e'); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  Future<void> restore() async {
    final result=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json']);
    if(result==null || result.files.single.path==null || !mounted)return;
    final fileName=result.files.single.name;
    final confirmed=await showDialog<bool>(
      context:context,
      builder:(dialogContext)=>AlertDialog(
        backgroundColor:C.cardDeep,
        title:Text('Backup wiederherstellen?',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont)),
        content:Text(
          'Die Sicherung „$fileName“ wird mit deinem aktuellen Archiv zusammengeführt. '
          'Passende vorhandene Einträge, Rezepte und Quellen können dabei durch die Sicherungsdaten aktualisiert werden. '
          'Nicht passende Inhalte bleiben erhalten. Möchtest du fortfahren?',
          style:TextStyle(color:C.cream,height:1.45),
        ),
        actions:[
          TextButton(onPressed:()=>Navigator.pop(dialogContext,false),child:Text('Abbrechen')),
          FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:Text('Wiederherstellen')),
        ],
      ),
    );
    if(confirmed!=true || !mounted)return;
    setState(()=>busy=true);
    try {
      final raw=await File(result.files.single.path!).readAsString();
      final count=await ArchiveDb.instance.restoreBackup(raw);
      if(mounted)setState(()=>message='$count Einträge wurden wiederhergestellt bzw. ergänzt.');
    } catch(e) { if(mounted)setState(()=>message='Wiederherstellung fehlgeschlagen: $e'); }
    finally { if(mounted)setState(()=>busy=false); }
  }
  Widget settingPanel(String title,String subtitle,IconData icon,List<Widget> children)=>Container(
    margin:EdgeInsets.only(bottom:13),padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(17),
      gradient:LinearGradient(colors:[C.cardStart,C.cardEnd]),
      border:Border.all(color:C.gold.withValues(alpha:.45))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Icon(icon,color:C.paleGold,size:24),SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:19)),
          Text(subtitle,style:TextStyle(color:C.blue,fontSize:11)),
        ])),Text('✧',style:TextStyle(color:C.gold,fontSize:18))]),
      SizedBox(height:8),Divider(color:C.gold.withValues(alpha:.25),height:12),
      ...children,
    ]));
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text('Einstellungen')),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(
      begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[C.pageTop,C.black])),
      child:ListView(padding:EdgeInsets.fromLTRB(15,14,15,28),children:[
        Container(padding:EdgeInsets.all(18),margin:const EdgeInsets.only(bottom:14),
          decoration:BoxDecoration(borderRadius:BorderRadius.circular(18),
            gradient:LinearGradient(colors:[C.gradientStart,C.cardDeep]),
            border:Border.all(color:C.gold.withValues(alpha:.62))),
          child:Column(children:[
            Icon(Icons.settings,color:C.paleGold,size:32),
            SizedBox(height:8),
            Text('Hinter den Kulissen',style:TextStyle(color:C.paleGold,fontFamily:C.headingFont,fontStyle:FontStyle.italic,shadows:C.headingGlow,fontSize:23)),
            Text('Dein persönliches Archiv – lokal, privat und in deiner Hand.',
              textAlign:TextAlign.center,style:TextStyle(color:C.blue,fontSize:12)),
          ])),
        settingPanel('Erscheinungsbild','Wähle die Atmosphäre deines Grimoire',Icons.palette,[
          SwitchListTile(
            contentPadding:EdgeInsets.zero,
            secondary:Icon(compendiumDarkMode.value ? Icons.dark_mode : Icons.light_mode,color:C.gold),
            title:Text(compendiumDarkMode.value ? 'Dunkler Grimoire-Modus' : 'Heller Pergament-Modus'),
            subtitle:Text(compendiumDarkMode.value
              ? 'Schwarz · Mitternachtsblau · Antikgold'
              : 'Warmes Pergament · Creme · sanftes Gold'),
            value:compendiumDarkMode.value,
            activeColor:C.gold,
            onChanged:(value) async {
              await ArchiveDb.instance.saveDarkMode(value);
              compendiumDarkMode.value=value;
            },
          ),
          Text('Beide Darstellungen behalten denselben Aufbau. Die Überschriften verwenden eine märchenhafte Schreibschrift; längere Texte bleiben gut lesbar.',
            style:TextStyle(color:C.cream,fontSize:12,height:1.4)),
        ]),
        settingPanel('Speicherung','Deine Daten bleiben auf diesem Gerät',Icons.storage,[
          ListTile(contentPadding:EdgeInsets.zero,title:Text('Lokale Speicherung'),
            subtitle:Text('Offline nutzbar · Keine Anmeldung · Keine Cloud-Synchronisierung')),
        ]),
        settingPanel('Datensicherung','Bewahre dein Archiv sicher auf',Icons.auto_stories,[
          Text('Exportiere Einträge, Verknüpfungen, Rezepte, Beobachtungen und angehängte Fotos als JSON-Datei. Du kannst das Archiv auf diesem oder einem anderen Gerät wiederherstellen. Einträge werden anhand ihrer IDs ergänzt bzw. aktualisiert.',
            style:TextStyle(color:C.cream,fontSize:13,height:1.45)),
          const SizedBox(height:12),
          SizedBox(width:double.infinity,child:FilledButton.icon(
            onPressed:busy?null:backup,icon:Icon(Icons.ios_share),label:const Text('Backup erstellen und teilen'))),
          SizedBox(width:double.infinity,child:OutlinedButton.icon(
            onPressed:busy?null:restore,icon:Icon(Icons.settings_backup_restore),label:const Text('Backup wiederherstellen'))),
          if(busy)Padding(padding:EdgeInsets.all(12),child:Center(child:CircularProgressIndicator())),
          if(message.isNotEmpty)Padding(padding:EdgeInsets.only(top:10),
            child:Text(message,style:TextStyle(color:C.blue))),
        ]),
        settingPanel('Recherche','Quellen und Bedeutungen',Icons.travel_explore,[
          Text('Online-Recherche mit Suchergebnissen in der App, integrierter Leseseite und Übernahme von Fundstücken ins Quellenarchiv.',
            style:TextStyle(color:C.cream,fontSize:13,height:1.45)),
        ]),
        Center(child:Text('✦  ARCANA · NATURA · FOLKLORE  ✦',
          style:TextStyle(color:C.gold,fontSize:10,letterSpacing:1.5))),
      ])),
  );
}
