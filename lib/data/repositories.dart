import 'archive_db.dart';
import 'photo_storage.dart';
import 'package:sqflite/sqflite.dart';

class EntryRepository {
  EntryRepository._();
  static final instance=EntryRepository._();
  ArchiveDb get _db=>ArchiveDb.instance;
  Future<List<Map<String,Object?>>> all({String? kind,String query=''})=>_db.all(kind:kind,query:query);
  Future<int> save(Map<String,Object?> values,{int? id})=>_db.save(values,id:id);
  Future<int> saveEntryWithLinks(Map<String,Object?> values,{int? id,required List<int> linkedEntryIds,required List<int> sourceIds})=>_db.saveEntryWithLinks(values,id:id,linkedEntryIds:linkedEntryIds,sourceIds:sourceIds);
  Future<void> delete(int id)=>_db.delete(id);
  Future<List<Map<String,Object?>>> linksFor(int id)=>_db.linksFor(id);
  Future<void> setLinks(int id,List<int> targets)=>_db.setLinks(id,targets);
  Future<List<Map<String,Object?>>> allLinks()=>_db.allLinks();
  Future<List<Map<String,Object?>>> sourcesForTarget(String type,int id)=>_db.sourcesForTarget(type,id);
  Future<List<Map<String,Object?>>> recipesUsingEntry(int id)=>_db.recipesUsingEntry(id);
}

class ObservationRepository {
  ObservationRepository._();
  static final instance=ObservationRepository._();
  ArchiveDb get _db=>ArchiveDb.instance;
  Future<List<Map<String,Object?>>> observations({String query=''})=>_db.observations(query:query);
  Future<int> saveObservation(Map<String,Object?> values,{int? id})=>_db.saveObservation(values,id:id);
  Future<void> deleteObservation(int id)=>_db.deleteObservation(id);
}

class RecipeRepository {
  RecipeRepository._();
  static final instance=RecipeRepository._();
  ArchiveDb get _db=>ArchiveDb.instance;
  Future<List<Map<String,Object?>>> recipes({String? type,String query=''})=>_db.recipes(type:type,query:query);
  Future<int> saveRecipe(Map<String,Object?> values,{int? id,List<int>? sourceIds})=>_db.saveRecipe(values,id:id,sourceIds:sourceIds);
  Future<void> deleteRecipe(int id)=>_db.deleteRecipe(id);
}

class SourceRepository {
  SourceRepository._();
  static final instance=SourceRepository._();
  ArchiveDb get _db=>ArchiveDb.instance;
  Future<List<Map<String,Object?>>> sources({String query=''})=>_db.sources(query:query);
  Future<List<Map<String,Object?>>> sourcesByUrl(String url)=>_db.sourcesByUrl(url);
  Future<int> saveSource(Map<String,Object?> values,{int? id,List<Map<String,Object?>>? targets})=>_db.saveSource(values,id:id,targets:targets);
  Future<void> deleteSource(int id)=>_db.deleteSource(id);
  Future<List<Map<String,Object?>>> sourcesForTarget(String type,int id)=>_db.sourcesForTarget(type,id);
  Future<List<Map<String,Object?>>> linkedItemsForSource(int id)=>_db.linkedItemsForSource(id);
}

class MaterialUsageRepository {
  MaterialUsageRepository._();
  static final instance=MaterialUsageRepository._();
  ArchiveDb get _db=>ArchiveDb.instance;
  Future<List<Map<String,Object?>>> usageForEntry(int id)=>_db.usageForEntry(id);
  Future<int> addUsage(int id,{required String amount,required String note,required String usedAt})=>_db.addUsage(id,amount:amount,note:note,usedAt:usedAt);
  Future<void> deleteUsage(int id)=>_db.deleteUsage(id);
}


class DiyProjectRepository {
  DiyProjectRepository._();
  static final instance=DiyProjectRepository._();
  ArchiveDb get _db=>ArchiveDb.instance;
  Future<List<Map<String,Object?>>> projects({String query=''})=>_db.diyProjects(query:query);
  Future<int> save(Map<String,Object?> values,{int? id})=>_db.saveDiyProject(values,id:id);
  Future<void> delete(int id)=>_db.deleteDiyProject(id);
}

class ArchiveSettingsRepository {
  ArchiveSettingsRepository._();
  static final instance=ArchiveSettingsRepository._();
  ArchiveDb get _db=>ArchiveDb.instance;
  Future<String> getSetting(String key) async {
    final rows = await _db.db.query(
      'app_settings',
      columns: ['setting_value'],
      where: 'setting_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? '' : rows.first['setting_value'] as String? ?? '';
  }
  Future<void> setSetting(String key, String value) async {
    await _db.db.insert(
      'app_settings',
      {'setting_key': key, 'setting_value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<bool> loadDarkMode() async {
    final rows = await _db.db.query(
      'app_settings',
      columns: ['setting_value'],
      where: 'setting_key = ?',
      whereArgs: ['dark_mode'],
      limit: 1,
    );
    return rows.isEmpty ? false : rows.first['setting_value'] == 'true';
  }
  Future<void> saveDarkMode(bool value) => setSetting('dark_mode', value ? 'true' : 'false');

  Future<List<Map<String,Object?>>> diyProjects({String query=''})=>_db.diyProjects(query:query);
  Future<int> saveDiyProject(Map<String,Object?> values,{int? id})=>_db.saveDiyProject(values,id:id);
  Future<void> deleteDiyProject(int id)=>_db.deleteDiyProject(id);

  Future<String> makeBackup()=>_db.makeBackup();
  Future<int> restoreBackup(String raw)=>_db.restoreBackup(raw);
}

class PhotoRepository {
  PhotoRepository._();
  static final instance=PhotoRepository._();
  ArchiveDb get _db=>ArchiveDb.instance;
  Future<void> deleteUnusedPhotos(String? raw)=>PhotoStorageService(_db.db).deleteUnusedPhotos(raw);
}
