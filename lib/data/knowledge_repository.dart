import 'package:sqflite/sqflite.dart';
import 'archive_db.dart';

/// Stores source-backed, individually reviewable knowledge statements.
class KnowledgeRepository {
  KnowledgeRepository._();
  static final instance = KnowledgeRepository._();
  ArchiveDb get _archive => ArchiveDb.instance;

  Future<List<Map<String,Object?>>> claimsForEntry(int entryId,{String? claimType}) {
    return _archive.db.query(
      'knowledge_claims',
      where: claimType == null ? 'entry_id=?' : 'entry_id=? AND claim_type=?',
      whereArgs: claimType == null ? [entryId] : [entryId,claimType],
      orderBy: 'claim_type ASC, updated DESC, id DESC',
    );
  }

  Future<List<Map<String,Object?>>> sourcesForClaim(int claimId) {
    return _archive.db.rawQuery('''
      SELECT s.*, k.locator AS claim_locator, k.supporting_note
      FROM sources s
      INNER JOIN knowledge_claim_sources k ON k.source_id=s.id
      WHERE k.claim_id=?
      ORDER BY s.title COLLATE NOCASE
    ''',[claimId]);
  }

  Future<int> saveClaim({
    int? id,
    required int entryId,
    required String claimType,
    required String claimText,
    required String evidenceType,
    required String confidence,
    required String reviewStatus,
    String language='de',
    String contextNote='',
    required List<int> sourceIds,
    Map<int,String> sourceLocators=const {},
  }) async {
    const claimTypes={'botany','traditional_use','symbolism','safety','history','other'};
    const evidenceTypes={'scientific','historical','ethnographic','traditional','community','unclassified'};
    const confidenceLevels={'high','moderate','limited','unassessed'};
    const reviewStatuses={'needs_review','reviewed','rejected'};
    if(!claimTypes.contains(claimType) || !evidenceTypes.contains(evidenceType) ||
       !confidenceLevels.contains(confidence) || !reviewStatuses.contains(reviewStatus)) {
      throw const FormatException('Ungültige Wissenskategorie oder Prüfkennzeichnung.');
    }
    final text=claimText.trim();
    if(text.isEmpty) throw const FormatException('Eine Wissensaussage darf nicht leer sein.');
    final uniqueSources=sourceIds.toSet();
    if(uniqueSources.isEmpty) throw const FormatException('Bitte verknüpfe mindestens eine Quelle mit der Wissensaussage.');
    final now=DateTime.now().toIso8601String();
    return _archive.db.transaction((txn) async {
      final entry=await txn.query('entries',columns:['id'],where:'id=?',whereArgs:[entryId],limit:1);
      if(entry.isEmpty) throw StateError('Der Archiveintrag existiert nicht mehr.');
      for(final sourceId in uniqueSources) {
        final source=await txn.query('sources',columns:['id'],where:'id=?',whereArgs:[sourceId],limit:1);
        if(source.isEmpty) throw StateError('Eine ausgewählte Quelle existiert nicht mehr.');
      }
      final values=<String,Object?>{
        'entry_id':entryId,'claim_type':claimType,'claim_text':text,
        'evidence_type':evidenceType,'confidence':confidence,
        'review_status':reviewStatus,'language':language,
        'context_note':contextNote.trim(),'updated':now,
      };
      final int claimId;
      if(id==null) {
        values['created']=now;
        claimId=await txn.insert('knowledge_claims',values);
      } else {
        final changed=await txn.update('knowledge_claims',values,where:'id=?',whereArgs:[id]);
        if(changed==0) throw StateError('Die Wissensaussage existiert nicht mehr.');
        claimId=id;
      }
      await txn.delete('knowledge_claim_sources',where:'claim_id=?',whereArgs:[claimId]);
      for(final sourceId in uniqueSources) {
        await txn.insert('knowledge_claim_sources',{
          'claim_id':claimId,'source_id':sourceId,
          'locator':sourceLocators[sourceId],
          'supporting_note':'','created':now,
        },conflictAlgorithm:ConflictAlgorithm.ignore);
      }
      return claimId;
    });
  }

  Future<void> deleteClaim(int claimId) async {
    await _archive.db.delete('knowledge_claims',where:'id=?',whereArgs:[claimId]);
  }

  Future<int> startResearchRun({
    required int entryId,
    required String query,
    required String researchProfile,
  }) async {
    final entry=await _archive.db.query('entries',columns:['id'],where:'id=?',whereArgs:[entryId],limit:1);
    if(entry.isEmpty) throw StateError('Der Archiveintrag existiert nicht mehr.');
    return _archive.db.insert('research_runs',{
      'entry_id':entryId,'query':query.trim(),
      'research_profile':researchProfile,'status':'running',
      'started':DateTime.now().toIso8601String(),
    });
  }

  Future<void> finishResearchRun(
    int runId, {
    required String status,
    String? summary,
    String? error,
  }) async {
    const allowed={'completed','failed','cancelled'};
    if(!allowed.contains(status)) throw const FormatException('Ungültiger Recherche-Status.');
    final changed=await _archive.db.update('research_runs',{
      'status':status,'completed':DateTime.now().toIso8601String(),
      'result_summary':summary,'error_message':error,
    },where:'id=?',whereArgs:[runId]);
    if(changed==0) throw StateError('Der Recherchevorgang existiert nicht mehr.');
  }

  Future<List<Map<String,Object?>>> researchHistory(int entryId) {
    return _archive.db.query('research_runs',where:'entry_id=?',
      whereArgs:[entryId],orderBy:'started DESC');
  }
}
