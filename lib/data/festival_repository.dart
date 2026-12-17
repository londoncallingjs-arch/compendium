import 'package:sqflite/sqflite.dart';
import 'archive_db.dart';

class FestivalDateCalculator {
  static const double _synodicMonth=29.530588853;
  static final DateTime _knownNewMoon=DateTime.utc(2000,1,6,18,14);

  /// Returns an approximate next occurrence for common solar and lunar rules.
  /// Solar dates are calendar approximations; exact equinox/solstice times
  /// vary by year and timezone. Lunar dates use a mean synodic month.
  static DateTime? nextOccurrence({
    required String dateType,
    required String dateValue,
    required String dateRule,
    DateTime? from,
  }) {
    final now=from??DateTime.now();
    final text='$dateValue $dateRule'.toLowerCase();
    if(dateType=='lunar'){
      final full=text.contains('vollmond')||text.contains('full moon');
      final days=now.toUtc().difference(_knownNewMoon).inMinutes/1440.0;
      var age=days%_synodicMonth;
      if(age<0)age+=_synodicMonth;
      var delta=full?(_synodicMonth/2-age):(_synodicMonth-age);
      if(delta<0.25)delta+=_synodicMonth;
      return now.add(Duration(minutes:(delta*1440).round()));
    }
    if(dateType=='solar'){
      DateTime? candidate;
      if(text.contains('wintersonnenwende')||text.contains('winter solstice'))candidate=DateTime(now.year,12,21);
      else if(text.contains('sommersonnenwende')||text.contains('summer solstice'))candidate=DateTime(now.year,6,21);
      else if(text.contains('frühlings')||text.contains('spring equinox'))candidate=DateTime(now.year,3,20);
      else if(text.contains('herbst')||text.contains('autumn equinox')||text.contains('fall equinox'))candidate=DateTime(now.year,9,22);
      if(candidate==null)return null;
      if(!candidate.isAfter(DateTime(now.year,now.month,now.day))) {
        final nextYear=now.year+1;
        if(candidate.month==12)candidate=DateTime(nextYear,12,21);
        else if(candidate.month==6)candidate=DateTime(nextYear,6,21);
        else if(candidate.month==3)candidate=DateTime(nextYear,3,20);
        else candidate=DateTime(nextYear,9,22);
      }
      return candidate;
    }
    return null;
  }
}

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

  DateTime? _festivalOccurrence(Map<String,Object?> row,DateTime today) {
    final type=(row['date_type']??'').toString();
    final value=(row['date_value']??'').toString();
    final rule=(row['date_rule']??'').toString();
    if(type=='fixed') {
      final match=RegExp(r'(\\d{1,2})\\.\\s*([\\p{L}]+)',unicode:true).firstMatch(value);
      if(match==null)return null;
      const months=<String,int>{
        'januar':1,'februar':2,'märz':3,'maerz':3,'april':4,'mai':5,
        'juni':6,'juli':7,'august':8,'september':9,'oktober':10,'november':11,'dezember':12,
      };
      final month=months[match.group(2)!.toLowerCase()];
      final day=int.tryParse(match.group(1)!);
      if(month==null||day==null)return null;
      var date=DateTime(today.year,month,day);
      if(date.month!=month||date.day!=day)return null;
      if(date.isBefore(DateTime(today.year,today.month,today.day)))date=DateTime(today.year+1,month,day);
      return date;
    }
    return FestivalDateCalculator.nextOccurrence(
      dateType:type,dateValue:value,dateRule:rule,from:today,
    );
  }

  Future<List<Map<String,Object?>>> festivals({int? traditionId,String query=''}) async {
    final clauses=<String>[],args=<Object?>[];
    if(traditionId!=null){clauses.add('f.tradition_id=?');args.add(traditionId);}
    if(query.trim().isNotEmpty){
      clauses.add('(f.name LIKE ? OR f.customs LIKE ? OR f.region LIKE ? OR t.name LIKE ?)');
      final term='%${query.trim()}%';args.addAll([term,term,term,term]);
    }
    final rows=await _archive.db.rawQuery('''
      SELECT f.*,t.name AS tradition_name,t.region AS tradition_region
      FROM festivals f JOIN festival_traditions t ON t.id=f.tradition_id
      ${clauses.isEmpty?'':'WHERE ${clauses.join(' AND ')}'}
    ''',args);
    final today=DateTime.now();
    final todayDate=DateTime(today.year,today.month,today.day);
    final dated=<Map<String,Object?>>[];
    for(final raw in rows) {
      final row=Map<String,Object?>.from(raw);
      final occurrence=_festivalOccurrence(row,todayDate);
      row['occurrence_date']=occurrence?.toIso8601String();
      final isToday=occurrence!=null&&occurrence.year==todayDate.year&&occurrence.month==todayDate.month&&occurrence.day==todayDate.day;
      row['occurrence_status']=occurrence==null?'undated':isToday?'today':occurrence.isAfter(todayDate)?'upcoming':'past';
      dated.add(row);
    }
    dated.sort((a,b) {
      int rank(Map<String,Object?> row)=>switch(row['occurrence_status']){'today'=>0,'upcoming'=>1,'past'=>2,_=>3};
      final byStatus=rank(a).compareTo(rank(b));
      if(byStatus!=0)return byStatus;
      final aDate=DateTime.tryParse((a['occurrence_date']??'').toString());
      final bDate=DateTime.tryParse((b['occurrence_date']??'').toString());
      if(aDate==null||bDate==null)return (a['name']??'').toString().compareTo((b['name']??'').toString());
      return rank(a)==2?bDate.compareTo(aDate):aDate.compareTo(bDate);
    });
    return dated;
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
