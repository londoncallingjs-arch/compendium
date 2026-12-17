import 'dart:convert';
import 'archive_backup.dart';
import 'photo_storage.dart';
import 'archive_schema.dart';
import 'material_catalog.dart';
import 'practice_catalog.dart';
import 'magical_oil_recipe_seed.dart';
import 'festival_source_seed.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../core/search_query.dart';

class ArchiveDb {
  ArchiveDb._();
  static final instance = ArchiveDb._();
  Database? _db;
  Future<void> init() async {
    final path = p.join(await getDatabasesPath(), 'compendium.db');
    _db = await openDatabase(path, version: 22, onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    }, onCreate: (db, v) => ArchiveSchema.create(db),
    onUpgrade: (db, oldVersion, newVersion) =>
        ArchiveSchema.upgrade(db, oldVersion, newVersion));
    await MaterialCatalog.seed(_db!);
    await PracticeCatalog.seed(_db!);
    await MagicalOilRecipeSeed.seed(_db!);
    await FestivalSourceSeed.seed(_db!);
  }
  Database get db => _db!;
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
    final search=SearchQuery.contains(query,const ['title','source_type','author','year','url','tradition','locator','notes','original_text']);
    return db.query('sources',where:search?.where,whereArgs:search?.arguments,orderBy:'updated DESC');
  }
  Future<List<Map<String,Object?>>> sourcesByUrl(String url) =>
      db.query('sources',where:'url = ?',whereArgs:[url],limit:1);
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
  Future<List<Map<String,Object?>>> sourcesForTarget(String targetType,int targetId) {
    return db.rawQuery('''
      SELECT s.*
      FROM sources s
      INNER JOIN source_links l ON l.source_id=s.id
      WHERE l.target_type=? AND l.target_id=?
      ORDER BY s.updated DESC
    ''',[targetType,targetId]);
  }
  Future<List<Map<String,Object?>>> linkedItemsForSource(int id) {
    return db.rawQuery('''
      SELECT l.target_type,l.target_id,
        CASE WHEN l.target_type='entry' THEN e.title ELSE r.title END AS title,
        CASE WHEN l.target_type='entry'
          THEN ('Eintrag · ' || COALESCE(e.kind,''))
          ELSE ('Rezept · ' || COALESCE(r.recipe_type,'')) END AS subtitle
      FROM source_links l
      LEFT JOIN entries e ON l.target_type='entry' AND e.id=l.target_id
      LEFT JOIN recipes r ON l.target_type='recipe' AND r.id=l.target_id
      WHERE l.source_id=?
      ORDER BY l.id ASC
    ''',[id]);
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
    if(rows.isNotEmpty)await PhotoStorageService(db).deleteUnusedPhotos(rows.first['photos'] as String?);
  }
  Future<List<Map<String,Object?>>> all({String? kind, String query = ''}) async {
    final clauses=<String>[]; final args=<Object?>[];
    if(kind!=null){clauses.add('kind=?');args.add(kind);}
    final search=SearchQuery.contains(query,const [
      'title','category','body','notes','tags','sources','intention','materials',
      'tradition','botanical_name','habitat','parts_used','properties','season',
      'traditional_uses','pairings','care','charging','wearing',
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
    if(rows.isNotEmpty)await PhotoStorageService(db).deleteUnusedPhotos(rows.first['photos'] as String?);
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
  /// Adds one relationship without replacing or deleting any existing links.
  Future<void> addLink(int sourceId,int targetId) async {
    if(sourceId==targetId) return;
    await db.transaction((txn) async {
      final rows=await txn.query('entries',columns:['id'],where:'id IN (?,?)',whereArgs:[sourceId,targetId]);
      if(rows.length!=2) throw StateError('Ein Archiveintrag existiert nicht mehr.');
      await txn.insert('entry_links',{'source_id':sourceId,'target_id':targetId},
        conflictAlgorithm:ConflictAlgorithm.ignore);
    });
  }

  Future<List<Map<String,Object?>>> allLinks() async {
    return db.rawQuery('''SELECT l.source_id,l.target_id,
      a.title AS source_title,b.title AS target_title,
      a.kind AS source_kind,b.kind AS target_kind
      FROM entry_links l JOIN entries a ON a.id=l.source_id
      JOIN entries b ON b.id=l.target_id ORDER BY a.title COLLATE NOCASE''');
  }



  Future<List<Map<String,Object?>>> diyProjects({String query=''}) async {
    final search=SearchQuery.contains(query,const ['title','description','category','materials','tools','notes','status']);
    return db.query('diy_projects',where:search?.where,whereArgs:search?.arguments,orderBy:'updated DESC');
  }
  Future<int> saveDiyProject(Map<String,Object?> values,{int? id}) async {
    final now=DateTime.now().toIso8601String();
    values['updated']=now;
    if(id==null){values['created']=now;return db.insert('diy_projects',values);}
    final changed=await db.update('diy_projects',values,where:'id=?',whereArgs:[id]);
    if(changed==0)throw StateError('Das DIY-Projekt existiert nicht mehr.');
    return id;
  }
  Future<void> deleteDiyProject(int id)=>db.delete('diy_projects',where:'id=?',whereArgs:[id]);

  Future<String> makeBackup() => ArchiveBackupService(db).makeBackup();

  Future<int> restoreBackup(String raw) => ArchiveBackupService(db).restoreBackup(raw);

}

