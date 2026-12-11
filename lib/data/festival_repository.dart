import 'package:sqflite/sqflite.dart';
import 'archive_db.dart';

class FestivalRepository {
  FestivalRepository._();
  static final instance=FestivalRepository._();
  ArchiveDb get _archive=>ArchiveDb.instance;

  Future<List<Map<String,Object?>>> traditions() => _archive.db.query(
    'festival_traditions',orderBy:'is_custom ASC,name COLLATE NOCASE');

  Future<int> saveTradition({
    int? id, required String name, String region='', String description='',
    bool isCustom=true,
  }) async {
    final clean=name.trim();
    if(clean.isEmpty)throw const FormatException('Bitte gib der Tradition einen Namen.');
    final now=DateTime.now().toIso8601String();
    final values=<String,Object?>{
      'name':clean,'region':region.trim(),'description':description.trim(),
      'is_custom':isCustom?1:0,'updated':now,
    };
    if(id==null){
      values['created']=now;
      return _archive.db.insert('festival_traditions',values);
    }
    final changed=await _archive.db.update('festival_traditions',values,where:'id=?',whereArgs:[id]);
    if(changed==0)throw StateError('Die Tradition existiert nicht mehr.');
    return id;
  }

  Future<void> deleteTradition(int id) async {
    final festivals=await _archive.db.query('festivals',columns:['id'],where:'tradition_id=?',whereArgs:[id],limit:1);
    if(festivals.isNotEmpty)throw StateError('Diese Tradition enthält noch Feste und kann deshalb nicht gelöscht werden.');
    await _archive.db.delete('festival_traditions',where:'id=? AND is_custom=1',whereArgs:[id]);
  }

  Future<List<Map<String,Object?>>> festivals({int? traditionId,String query=''}) async {
    final clauses=<String>[],args=<Object?>[];
    if(traditionId!=null){clauses.add('f.tradition_id=?');args.add(traditionId);}
    if(query.trim().isNotEmpty){
      clauses.add('(f.name LIKE ? OR f.customs LIKE ? OR f.region LIKE ? OR t.name LIKE ?)');
      final term='%${query.trim()}%';args.addAll([term,term,term,term]);
    }
    return _archive.db.rawQuery('''
      SELECT f.*,t.name AS tradition_name,t.region AS tradition_region
      FROM festivals f JOIN festival_traditions t ON t.id=f.tradition_id
      ${clauses.isEmpty?'':'WHERE ${clauses.join(' AND ')}'}
      ORDER BY f.name COLLATE NOCASE
    ''',args);
  }

  Future<Map<String,Object?>?> festival(int id) async {
    final rows=await _archive.db.rawQuery('''
      SELECT f.*,t.name AS tradition_name FROM festivals f
      JOIN festival_traditions t ON t.id=f.tradition_id WHERE f.id=?
    ''',[id]);
    if(rows.isEmpty)return null;
    final result=Map<String,Object?>.from(rows.first);
    result['material_ids']=(await _archive.db.query('festival_material_links',columns:['entry_id'],where:'festival_id=?',whereArgs:[id])).map((r)=>r['entry_id'] as int).toList();
    result['source_ids']=(await _archive.db.query('festival_source_links',columns:['source_id'],where:'festival_id=?',whereArgs:[id])).map((r)=>r['source_id'] as int).toList();
    return result;
  }

  Future<int> saveFestival({
    int? id, required String name, required int traditionId,
    String region='', required String dateType, String dateValue='',
    String dateRule='', String customs='', String seasonalBackground='',
    String historicalContext='', String sourceNotes='',
    List<int> materialIds=const [], List<int> sourceIds=const [],
    bool isCustom=true,
  }) async {
    const dateTypes={'fixed','lunar','solar','seasonal','variable'};
    if(name.trim().isEmpty)throw const FormatException('Bitte gib dem Fest einen Namen.');
    if(!dateTypes.contains(dateType))throw const FormatException('Ungültige Datumsart.');
    final now=DateTime.now().toIso8601String();
    return _archive.db.transaction((txn)async{
      final tradition=await txn.query('festival_traditions',columns:['id'],where:'id=?',whereArgs:[traditionId],limit:1);
      if(tradition.isEmpty)throw StateError('Die ausgewählte Tradition existiert nicht mehr.');
      final uniqueMaterials=materialIds.toSet(),uniqueSources=sourceIds.toSet();
      for(final entryId in uniqueMaterials){
        final rows=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[entryId],limit:1);
        if(rows.isEmpty)throw StateError('Ein verknüpfter Archiveintrag existiert nicht mehr.');
      }
      for(final sourceId in uniqueSources){
        final rows=await txn.query('sources',columns:['id'],where:'id=?',whereArgs:[sourceId],limit:1);
        if(rows.isEmpty)throw StateError('Eine verknüpfte Quelle existiert nicht mehr.');
      }
      final values=<String,Object?>{
        'name':name.trim(),'tradition_id':traditionId,'region':region.trim(),
        'date_type':dateType,'date_value':dateValue.trim(),'date_rule':dateRule.trim(),
        'customs':customs.trim(),'seasonal_background':seasonalBackground.trim(),
        'historical_context':historicalContext.trim(),'source_notes':sourceNotes.trim(),
        'is_custom':isCustom?1:0,'updated':now,
      };
      final int festivalId;
      if(id==null){values['created']=now;festivalId=await txn.insert('festivals',values);}
      else{
        final changed=await txn.update('festivals',values,where:'id=?',whereArgs:[id]);
        if(changed==0)throw StateError('Das Fest existiert nicht mehr.');
        festivalId=id;
      }
      await txn.delete('festival_material_links',where:'festival_id=?',whereArgs:[festivalId]);
      for(final entryId in uniqueMaterials){
        await txn.insert('festival_material_links',{'festival_id':festivalId,'entry_id':entryId},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
      await txn.delete('festival_source_links',where:'festival_id=?',whereArgs:[festivalId]);
      for(final sourceId in uniqueSources){
        await txn.insert('festival_source_links',{'festival_id':festivalId,'source_id':sourceId},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
      return festivalId;
    });
  }

  Future<List<Map<String,Object?>>> linkedMaterials(int festivalId) => _archive.db.rawQuery('''
    SELECT e.* FROM entries e JOIN festival_material_links l ON l.entry_id=e.id
    WHERE l.festival_id=? ORDER BY e.title COLLATE NOCASE
  ''',[festivalId]);

  Future<List<Map<String,Object?>>> linkedSources(int festivalId) => _archive.db.rawQuery('''
    SELECT s.* FROM sources s JOIN festival_source_links l ON l.source_id=s.id
    WHERE l.festival_id=? ORDER BY s.title COLLATE NOCASE
  ''',[festivalId]);

  Future<void> deleteFestival(int id) => _archive.db.delete('festivals',where:'id=? AND is_custom=1',whereArgs:[id]);
}
