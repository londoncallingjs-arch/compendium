import 'archive_db.dart';

class MediaRecipeService {
  MediaRecipeService._();
  static final instance=MediaRecipeService._();

  Future<List<Map<String,Object?>>> recipes({String filter='all',String query=''}) async {
    final clauses=<String>[],args=<Object?>[];
    if(filter=='open')clauses.add('(transferred_at IS NULL OR transferred_at="")');
    if(filter=='transferred')clauses.add('(transferred_at IS NOT NULL AND transferred_at<>"")');
    if(query.trim().isNotEmpty){
      clauses.add('(title LIKE ? OR purpose LIKE ? OR ingredients LIKE ? OR transcript LIKE ?)');
      final q='%${query.trim()}%';
      args.addAll([q,q,q,q]);
    }
    return ArchiveDb.instance.db.query('recipes',where:clauses.isEmpty?null:clauses.join(' AND '),whereArgs:args.isEmpty?null:args,orderBy:'updated DESC');
  }

  Future<void> setPhysicalTransfer(int id,{required bool transferred,String note='',String book='',String page=''}) async {
    await ArchiveDb.instance.db.update('recipes',{
      'transferred_at':transferred?DateTime.now().toIso8601String():null,
      'physical_note':note.trim(),
      'physical_book':book.trim(),
      'physical_page':page.trim(),
      'updated':DateTime.now().toIso8601String(),
    },where:'id=?',whereArgs:[id]);
  }
}
