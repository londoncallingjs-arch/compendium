import 'archive_db.dart';
import 'archive_schema.dart';
import 'package:sqflite/sqflite.dart';

class CollectionRepository {
  CollectionRepository._();
  static final instance=CollectionRepository._();
  ArchiveDb get _archive=>ArchiveDb.instance;
  static const statuses=['Unbekannt','Vorhanden','Wunschliste','Teilweise vorhanden','Aufgebraucht'];
  Future<List<Map<String,Object?>>> lists()=>_archive.db.query('collection_lists',orderBy:'name COLLATE NOCASE');
  Future<List<Map<String,Object?>>> categories() async {
    await ArchiveSchema.seedCollectionCategories(_archive.db);
    return _archive.db.query('custom_categories',orderBy:'name COLLATE NOCASE');
  }
  Future<int> saveList({int? id,required String name,String description=''}) async {
    final clean=name.trim(); if(clean.isEmpty)throw const FormatException('Bitte gib deiner Liste einen Namen.');
    final now=DateTime.now().toIso8601String(), values={'name':clean,'description':description.trim(),'updated':now};
    if(id==null)return _archive.db.insert('collection_lists',{...values,'created':now});
    final changed=await _archive.db.update('collection_lists',values,where:'id=?',whereArgs:[id]);
    if(changed==0)throw StateError('Die Liste existiert nicht mehr.'); return id;
  }
  Future<void> deleteList(int id) async { await _archive.db.delete('collection_lists',where:'id=?',whereArgs:[id]); }
  Future<int> saveCategory({int? id,required String name,String description=''}) async {
    final clean=name.trim(); if(clean.isEmpty)throw const FormatException('Bitte gib der Kategorie einen Namen.');
    final now=DateTime.now().toIso8601String(), values={'name':clean,'description':description.trim(),'is_custom':1,'updated':now};
    if(id==null)return _archive.db.insert('custom_categories',{...values,'created':now});
    final changed=await _archive.db.update('custom_categories',values,where:'id=?',whereArgs:[id]);
    if(changed==0)throw StateError('Die Kategorie existiert nicht mehr.'); return id;
  }
  Future<void> deleteCategory(int id) async {
    final rows=await _archive.db.query('custom_categories',columns:['name','is_custom'],where:'id=?',whereArgs:[id],limit:1);
    if(rows.isEmpty)return;
    if((rows.first['is_custom'] as int? ?? 0)!=1)throw StateError('Vorhandene Archivkategorien können hier nicht gelöscht werden.');
    final name=rows.first['name'] as String;
    await _archive.db.transaction((txn)async{await txn.update('entries',{'category':''},where:'category=?',whereArgs:[name]);await txn.delete('custom_categories',where:'id=?',whereArgs:[id]);});
  }
  Future<void> setStatus(int entryId,String status) async {
    if(!statuses.contains(status))throw const FormatException('Ungültiger Sammlungsstatus.');
    final changed=await _archive.db.update('entries',{'inventory':status,'updated':DateTime.now().toIso8601String()},where:'id=?',whereArgs:[entryId]);
    if(changed==0)throw StateError('Der Archiveintrag existiert nicht mehr.');
  }
  Future<void> setCategory(int entryId,String category) async {
    final clean=category.trim();
    if(clean.isNotEmpty){final found=await _archive.db.query('custom_categories',columns:['id'],where:'name=? COLLATE NOCASE',whereArgs:[clean],limit:1);if(found.isEmpty)throw StateError('Die Kategorie wurde nicht gefunden.');}
    final changed=await _archive.db.update('entries',{'category':clean,'updated':DateTime.now().toIso8601String()},where:'id=?',whereArgs:[entryId]);
    if(changed==0)throw StateError('Der Archiveintrag existiert nicht mehr.');
  }
  Future<void> setEntryLists(int entryId,List<int> listIds) async {
    await _archive.db.transaction((txn)async{
      final entry=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[entryId],limit:1);
      if(entry.isEmpty)throw StateError('Der Archiveintrag existiert nicht mehr.');
      final ids=listIds.toSet();
      for(final id in ids){final list=await txn.query('collection_lists',columns:['id'],where:'id=?',whereArgs:[id],limit:1);if(list.isEmpty)throw StateError('Eine ausgewählte Liste existiert nicht mehr.');}
      await txn.delete('collection_list_entries',where:'entry_id=?',whereArgs:[entryId]);
      for(final id in ids){await txn.insert('collection_list_entries',{'list_id':id,'entry_id':entryId,'added_at':DateTime.now().toIso8601String()},conflictAlgorithm:ConflictAlgorithm.ignore);}
    });
  }
  Future<List<int>> listIdsForEntry(int entryId) async {final rows=await _archive.db.query('collection_list_entries',columns:['list_id'],where:'entry_id=?',whereArgs:[entryId]);return rows.map((r)=>r['list_id'] as int).toList();}
  Future<List<Map<String,Object?>>> entries({String query='',String? status,String? category,int? listId,String? kind}) async {
    final clauses=<String>[],args=<Object?>[];
    if(status!=null){clauses.add('e.inventory=?');args.add(status);}
    if(category!=null){clauses.add('e.category=?');args.add(category);}
    if(kind!=null){clauses.add('e.kind=?');args.add(kind);}
    if(listId!=null){clauses.add('EXISTS (SELECT 1 FROM collection_list_entries cle WHERE cle.entry_id=e.id AND cle.list_id=?)');args.add(listId);}
    if(query.trim().isNotEmpty){clauses.add("(e.title LIKE ? OR COALESCE(e.category,'') LIKE ? OR COALESCE(e.tags,'') LIKE ?)");final q='%'+query.trim()+'%';args.addAll([q,q,q]);}
    return _archive.db.rawQuery('SELECT e.* FROM entries e'+(clauses.isEmpty?'':' WHERE '+clauses.join(' AND '))+' ORDER BY e.title COLLATE NOCASE',args);
  }
  Future<List<Map<String,Object?>>> listsForEntry(int entryId)=>_archive.db.rawQuery('SELECT l.* FROM collection_lists l JOIN collection_list_entries x ON x.list_id=l.id WHERE x.entry_id=? ORDER BY l.name COLLATE NOCASE',[entryId]);
}
