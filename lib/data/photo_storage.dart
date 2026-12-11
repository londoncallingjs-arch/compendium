import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Safely removes unreferenced images from Compendium-managed folders.
class PhotoStorageService {
  PhotoStorageService(this._database);

  final Database _database;

  Future<void> deleteUnusedPhotos(String? raw) async {
    if(raw==null||raw.isEmpty)return;
    try{
      final candidates=(jsonDecode(raw) as List).whereType<String>().toSet();
      final referenced=<String>{};
      for(final table in ['entries','observations']){
        final rows=await _database.query(table,columns:['photos']);
        for(final row in rows){
          final decoded=jsonDecode(row['photos'] as String? ?? '[]');
          // If any record has malformed photo metadata, we cannot know which
          // files are still in use. Abort cleanup rather than risk data loss.
          if(decoded is! List || decoded.any((path)=>path is! String || path.isEmpty))return;
          referenced.addAll(decoded.cast<String>());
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
}
