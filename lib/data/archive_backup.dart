import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../core/backup_validation.dart';
import 'photo_storage.dart';

/// Handles portable archive export and restore independently of database setup.
class ArchiveBackupService {
  ArchiveBackupService(this._db);

  final Database _db;

Future<String> makeBackup() async {
  final rows=await _db.query('entries',orderBy:'id ASC');
  final observationsRows=await _db.query('observations',orderBy:'id ASC');
  final recipeRows=await _db.query('recipes',orderBy:'id ASC');
  final diyProjectRows=await _db.query('diy_projects',orderBy:'id ASC');
  final diyProjectPhotoFiles=<String,String>{};
  for(final project in diyProjectRows){
    final raw=project['photo_paths'] as String? ?? '[]';
    final paths=(jsonDecode(raw) as List).whereType<String>();
    for(final path in paths){
      if(diyProjectPhotoFiles.containsKey(path))continue;
      final file=File(path);
      if(!await file.exists())throw StateError('Ein DIY-Projektfoto fehlt: ${p.basename(path)}. Das Backup wurde abgebrochen.');
      diyProjectPhotoFiles[path]=base64Encode(await file.readAsBytes());
    }
  }
  final photoFiles=<String,String>{};
  final recipeImageFiles=<String,String>{};
  for(final recipe in recipeRows){
    final imagePath=recipe['image_asset'] as String?;
    if(imagePath==null||imagePath.isEmpty||imagePath.startsWith('assets/'))continue;
    final file=File(imagePath);
    if(!await file.exists()){
      throw StateError('Ein Rezeptbild fehlt auf dem Gerät: ${p.basename(imagePath)}. Das Backup wurde abgebrochen, damit kein unvollständiges Archiv entsteht.');
    }
    recipeImageFiles[imagePath]=base64Encode(await file.readAsBytes());
  }
  for(final row in [...rows,...observationsRows]){
    final rawPhotos=row['photos'] as String?;
    if(rawPhotos==null||rawPhotos.isEmpty)continue;
    final decodedPaths=jsonDecode(rawPhotos);
    if(decodedPaths is! List || decodedPaths.any((path)=>path is! String || path.isEmpty)){
      throw const FormatException('Ein Fotoverweis im Archiv ist ungültig. Bitte prüfe die betroffenen Einträge vor dem Backup.');
    }
    for(final path in decodedPaths.cast<String>()){
      if(photoFiles.containsKey(path))continue;
      final file=File(path);
      if(!await file.exists()){
        throw StateError('Ein angehängtes Foto fehlt auf dem Gerät: ${p.basename(path)}. Das Backup wurde abgebrochen, damit kein unvollständiges Archiv entsteht.');
      }
      photoFiles[path]=base64Encode(await file.readAsBytes());
    }
  }
  return const JsonEncoder.withIndent('  ').convert({
    'format':'COMPENDIUM_BACKUP','version':7,
    'created':DateTime.now().toIso8601String(),
    'entries':rows,'links':await _db.query('entry_links'),
    'app_settings':await _db.query('app_settings',orderBy:'setting_key ASC'),
    'diy_projects':diyProjectRows,'diy_project_photo_files':diyProjectPhotoFiles,
    'observations':observationsRows,'recipes':recipeRows,'recipe_image_files':recipeImageFiles,
    'sources':await _db.query('sources'),'source_links':await _db.query('source_links'),'material_usage':await _db.query('material_usage'),
    'knowledge_claims':await _db.query('knowledge_claims'),
    'knowledge_claim_sources':await _db.query('knowledge_claim_sources'),
    'research_runs':await _db.query('research_runs'),
    'festival_traditions':await _db.query('festival_traditions'),
    'festivals':await _db.query('festivals'),
    'festival_material_links':await _db.query('festival_material_links'),
    'festival_source_links':await _db.query('festival_source_links'),
    'collection_lists':await _db.query('collection_lists'),
    'collection_list_entries':await _db.query('collection_list_entries'),
    'custom_categories':await _db.query('custom_categories'),
    'library_books':await _db.query('library_books'),
    'library_book_chunks':await _db.query('library_book_chunks'),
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
  final diyProjectPhotoFiles=decoded['diy_project_photo_files'] is Map
    ? Map<String,dynamic>.from(decoded['diy_project_photo_files'] as Map) : <String,dynamic>{};
  final recipeImageFiles=decoded['recipe_image_files'] is Map
    ? Map<String,dynamic>.from(decoded['recipe_image_files'] as Map) : <String,dynamic>{};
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
  final decodedDiyProjectPhotoBytes=<String,List<int>>{};
  for(final item in diyProjectPhotoFiles.entries){
    try{final bytes=base64Decode(item.value as String);if(bytes.isEmpty)throw const FormatException('Leere Bilddatei.');decodedDiyProjectPhotoBytes[item.key]=bytes;}
    on FormatException{throw FormatException('Ein DIY-Projektfoto ist beschädigt: ${item.key}');}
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
  final decodedRecipeImageBytes=<String,List<int>>{};
  for(final item in recipeImageFiles.entries){
    try{
      final bytes=base64Decode(item.value as String);
      if(bytes.isEmpty)throw const FormatException('Leere Bilddatei.');
      decodedRecipeImageBytes[item.key]=bytes;
    }on FormatException{
      throw FormatException('Ein Rezeptbild in der Sicherung ist beschädigt: ${item.key}');
    }
  }
  final restoredPaths=<String,String>{};
  final restoredDiyPhotoPaths=<String,String>{};
  final restoredRecipeImagePaths=<String,String>{};
  final createdPhotoPaths=<String>[];
  final replacedPhotoReferences=<String?>[];
  try{
  if(decodedDiyProjectPhotoBytes.isNotEmpty){
    final root=await getApplicationDocumentsDirectory();
    final folder=Directory(p.join(root.path,'diy_project_photos'));
    await folder.create(recursive:true);
    for(final item in decodedDiyProjectPhotoBytes.entries){
      final safeName=p.basename(item.key).isEmpty?'project.jpg':p.basename(item.key);
      final target=p.join(folder.path,'restored_'+DateTime.now().microsecondsSinceEpoch.toString()+'_'+restoredDiyPhotoPaths.length.toString()+'_'+safeName);
      createdPhotoPaths.add(target);
      await File(target).writeAsBytes(item.value,flush:true);
      restoredDiyPhotoPaths[item.key]=target;
    }
  }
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
  if(decodedRecipeImageBytes.isNotEmpty){
    final root=await getApplicationDocumentsDirectory();
    final folder=Directory(p.join(root.path,'recipe_images'));
    await folder.create(recursive:true);
    for(final item in decodedRecipeImageBytes.entries){
      final oldName=p.basename(item.key);
      final safeName=oldName.isEmpty?'recipe.jpg':oldName;
      final target=p.join(folder.path,'restored_'+DateTime.now().microsecondsSinceEpoch.toString()+'_'+restoredRecipeImagePaths.length.toString()+'_'+safeName);
      createdPhotoPaths.add(target);
      await File(target).writeAsBytes(item.value,flush:true);
      restoredRecipeImagePaths[item.key]=target;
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
  final recipeRowsToRestore=(decoded['recipes'] is List ? decoded['recipes'] as List : const []).whereType<Map>().map((item){
    final row=Map<String,Object?>.from(item);
    final imagePath=row['image_asset'];
    if(imagePath is String && restoredRecipeImagePaths.containsKey(imagePath)){
      row['image_asset']=restoredRecipeImagePaths[imagePath];
    }else if(imagePath is String && imagePath.isNotEmpty && !imagePath.startsWith('assets/')){
      // Older v7 exports may contain an absolute device-local path but no
      // embedded image payload. Never restore that unusable path on a new device.
      row['image_asset']=null;
    }
    return row;
  }).toList();
  var count=0;
  await _db.transaction((txn) async {
    final entryIds=<int,int>{}, recipeIds=<int,int>{}, sourceIds=<int,int>{}, claimIds=<int,int>{}, traditionIds=<int,int>{}, festivalIds=<int,int>{}, listIds=<int,int>{}, bookIds=<int,int>{};
    Future<int> merge(String table,Map<String,Object?> original,List<String> keys) async {
      final row=Map<String,Object?>.from(original);
      final oldId=row.remove('id');
      final clauses=<String>[],args=<Object?>[];
      for(final key in keys){
        final value=row[key];
        if(value==null){
          clauses.add('$key IS NULL');
        }else{
          clauses.add('$key=?');
          args.add(value);
        }
      }
      final existing=await txn.query(table,columns:['id'],where:clauses.join(' AND '),whereArgs:args,limit:1);
      final int id;
      if(existing.isNotEmpty){
        id=existing.first['id'] as int;
        if(table=='entries'){
          final previous=await txn.query(table,columns:['photos'],where:'id=?',whereArgs:[id],limit:1);
          if(previous.isNotEmpty)replacedPhotoReferences.add(previous.first['photos'] as String?);
        }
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
      if(row['inventory']=='Besitze ich')row['inventory']='Vorhanden';
      if(row['inventory']=='Möchte ich haben')row['inventory']='Wunschliste';
      await merge('entries',row,['title','kind','category','created']);
      count++;
    }
    for(final item in recipeRowsToRestore){
      if(item['title'] is! String||item['recipe_type'] is! String)continue;
      await merge('recipes',item,['title','recipe_type','created']);
    }
    if(decoded['diy_projects'] is List){
      for(final item in decoded['diy_projects']){
        if(item is! Map||item['title'] is! String)continue;
        final row=Map<String,Object?>.from(item)..remove('id');
        final raw=row['photo_paths'] as String? ?? '[]';
        try{final old=(jsonDecode(raw) as List).whereType<String>();row['photo_paths']=jsonEncode(old.map((path)=>restoredDiyPhotoPaths[path]).whereType<String>().toList());}catch(_){row['photo_paths']='[]';}
        final found=await txn.query('diy_projects',columns:['id'],where:'title=? AND created=?',whereArgs:[row['title'],row['created']],limit:1);
        if(found.isEmpty)await txn.insert('diy_projects',row);else await txn.update('diy_projects',row,where:'id=?',whereArgs:[found.first['id']]);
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
      final observationKeys=['observed_at','place','weather','condition','notes'];
      final clauses=<String>[],args=<Object?>[];
      for(final key in observationKeys){
        final value=row[key];
        if(value==null){
          clauses.add('$key IS NULL');
        }else{
          clauses.add('$key=?');
          args.add(value);
        }
      }
      final existing=await txn.query('observations',columns:['id'],where:clauses.join(' AND '),whereArgs:args,limit:1);
      if(existing.isEmpty){
        await txn.insert('observations',copy);
      }else{
        final existingId=existing.first['id'];
        final previous=await txn.query('observations',columns:['photos'],where:'id=?',whereArgs:[existingId],limit:1);
        if(previous.isNotEmpty)replacedPhotoReferences.add(previous.first['photos'] as String?);
        await txn.update('observations',copy,where:'id=?',whereArgs:[existingId]);
      }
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
    if(decoded['knowledge_claims'] is List){
      for(final item in decoded['knowledge_claims']){
        if(item is! Map)continue;
        final row=Map<String,Object?>.from(item);
        final oldId=row.remove('id'),oldEntry=row['entry_id'];
        if(oldEntry is! int||!entryIds.containsKey(oldEntry)||row['claim_type'] is! String||row['claim_text'] is! String)continue;
        row['entry_id']=entryIds[oldEntry]!;
        final duplicate=await txn.query('knowledge_claims',columns:['id'],
          where:'entry_id=? AND claim_type=? AND claim_text=? AND evidence_type=?',
          whereArgs:[row['entry_id'],row['claim_type'],row['claim_text'],row['evidence_type']??'unclassified'],limit:1);
        final int newId;
        if(duplicate.isNotEmpty){
          newId=duplicate.first['id'] as int;
          await txn.update('knowledge_claims',row,where:'id=?',whereArgs:[newId]);
        }else{
          newId=await txn.insert('knowledge_claims',row);
        }
        if(oldId is int)claimIds[oldId]=newId;
      }
    }
    if(decoded['knowledge_claim_sources'] is List){
      for(final item in decoded['knowledge_claim_sources']){
        if(item is! Map)continue;
        final oldClaim=item['claim_id'],oldSource=item['source_id'];
        if(oldClaim is! int||oldSource is! int||!claimIds.containsKey(oldClaim)||!sourceIds.containsKey(oldSource))continue;
        final row=<String,Object?>{
          'claim_id':claimIds[oldClaim]!,
          'source_id':sourceIds[oldSource]!,
          'locator':item['locator'],
          'supporting_note':item['supporting_note'],
          'created':item['created']??DateTime.now().toIso8601String(),
        };
        await txn.insert('knowledge_claim_sources',row,conflictAlgorithm:ConflictAlgorithm.ignore);
      }
    }
    if(decoded['research_runs'] is List){
      for(final item in decoded['research_runs']){
        if(item is! Map)continue;
        final row=Map<String,Object?>.from(item)..remove('id');
        final oldEntry=row['entry_id'];
        if(oldEntry is! int||!entryIds.containsKey(oldEntry)||row['query'] is! String||row['research_profile'] is! String)continue;
        row['entry_id']=entryIds[oldEntry]!;
        final duplicate=await txn.query('research_runs',columns:['id'],
          where:'entry_id=? AND query=? AND research_profile=? AND started=?',
          whereArgs:[row['entry_id'],row['query'],row['research_profile'],row['started']],limit:1);
        if(duplicate.isEmpty)await txn.insert('research_runs',row);
      }
    }
    if(decoded['festival_traditions'] is List){
      for(final item in decoded['festival_traditions']){
        if(item is! Map||item['name'] is! String)continue;
        final row=Map<String,Object?>.from(item)..remove('id');
        final name=row['name'] as String;
        final existing=await txn.query('festival_traditions',columns:['id'],where:'name=?',whereArgs:[name],limit:1);
        final id=existing.isNotEmpty
          ? existing.first['id'] as int
          : await txn.insert('festival_traditions',row);
        if(existing.isNotEmpty)await txn.update('festival_traditions',row,where:'id=?',whereArgs:[id]);
        final oldId=item['id']; if(oldId is int)traditionIds[oldId]=id;
      }
    }
    if(decoded['festivals'] is List){
      for(final item in decoded['festivals']){
        if(item is! Map)continue;
        final row=Map<String,Object?>.from(item);
        final oldId=row.remove('id'),oldTradition=row.remove('tradition_id');
        if(oldTradition is! int||!traditionIds.containsKey(oldTradition)||row['name'] is! String)continue;
        row['tradition_id']=traditionIds[oldTradition]!;
        final existing=await txn.query('festivals',columns:['id'],
          where:'name=? AND tradition_id=?',whereArgs:[row['name'],row['tradition_id']],limit:1);
        final id=existing.isNotEmpty
          ? existing.first['id'] as int
          : await txn.insert('festivals',row);
        if(existing.isNotEmpty)await txn.update('festivals',row,where:'id=?',whereArgs:[id]);
        if(oldId is int)festivalIds[oldId]=id;
      }
    }
    if(decoded['festival_material_links'] is List){
      for(final item in decoded['festival_material_links']){
        if(item is! Map)continue;
        final oldFestival=item['festival_id'],oldEntry=item['entry_id'];
        if(oldFestival is! int||oldEntry is! int||!festivalIds.containsKey(oldFestival)||!entryIds.containsKey(oldEntry))continue;
        await txn.insert('festival_material_links',{'festival_id':festivalIds[oldFestival]!, 'entry_id':entryIds[oldEntry]!},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
    }
    if(decoded['festival_source_links'] is List){
      for(final item in decoded['festival_source_links']){
        if(item is! Map)continue;
        final oldFestival=item['festival_id'],oldSource=item['source_id'];
        if(oldFestival is! int||oldSource is! int||!festivalIds.containsKey(oldFestival)||!sourceIds.containsKey(oldSource))continue;
        await txn.insert('festival_source_links',{'festival_id':festivalIds[oldFestival]!, 'source_id':sourceIds[oldSource]!},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
    }
    if(decoded['custom_categories'] is List){
      for(final item in decoded['custom_categories']){
        if(item is! Map||item['name'] is! String)continue;
        final row=Map<String,Object?>.from(item)..remove('id');final name=(row['name'] as String).trim();if(name.isEmpty)continue;
        final found=await txn.query('custom_categories',columns:['id'],where:'name=? COLLATE NOCASE',whereArgs:[name],limit:1);
        if(found.isEmpty)await txn.insert('custom_categories',row);else await txn.update('custom_categories',row,where:'id=?',whereArgs:[found.first['id']]);
      }
    }
    if(decoded['collection_lists'] is List){
      for(final item in decoded['collection_lists']){
        if(item is! Map||item['name'] is! String)continue;
        final row=Map<String,Object?>.from(item)..remove('id');final name=(row['name'] as String).trim();if(name.isEmpty)continue;
        final found=await txn.query('collection_lists',columns:['id'],where:'name=?',whereArgs:[name],limit:1);
        final id=found.isEmpty?await txn.insert('collection_lists',row):found.first['id'] as int;
        if(found.isNotEmpty)await txn.update('collection_lists',row,where:'id=?',whereArgs:[id]);
        final old=item['id'];if(old is int)listIds[old]=id;
      }
    }
    if(decoded['collection_list_entries'] is List){
      for(final item in decoded['collection_list_entries']){
        if(item is! Map)continue;final oldList=item['list_id'],oldEntry=item['entry_id'];
        if(oldList is! int||oldEntry is! int||!listIds.containsKey(oldList)||!entryIds.containsKey(oldEntry))continue;
        await txn.insert('collection_list_entries',{'list_id':listIds[oldList]!, 'entry_id':entryIds[oldEntry]!, 'added_at':item['added_at']??DateTime.now().toIso8601String()},conflictAlgorithm:ConflictAlgorithm.ignore);
      }
    }
    if(decoded['library_books'] is List){
      for(final item in decoded['library_books']){
        if(item is! Map||item['title'] is! String||item['file_type'] is! String)continue;
        final row=Map<String,Object?>.from(item)..remove('id');
        final title=(row['title'] as String).trim();
        if(title.isEmpty)continue;
        // The source file is never embedded in the backup; only its reference and text index travel.
        final found=await txn.query('library_books',columns:['id'],where:'file_path=? OR (title=? AND author=? AND file_type=?)',whereArgs:[row['file_path'],title,row['author']??'',row['file_type']],limit:1);
        final id=found.isEmpty?await txn.insert('library_books',row):found.first['id'] as int;
        if(found.isNotEmpty)await txn.update('library_books',row,where:'id=?',whereArgs:[id]);
        final old=item['id'];if(old is int)bookIds[old]=id;
      }
    }
    if(decoded['library_book_chunks'] is List){
      for(final item in decoded['library_book_chunks']){
        if(item is! Map)continue;
        final oldBook=item['book_id'];
        if(oldBook is! int||!bookIds.containsKey(oldBook)||item['full_text'] is! String)continue;
        final row=Map<String,Object?>.from(item)..remove('id');
        row['book_id']=bookIds[oldBook]!;
        final duplicate=await txn.query('library_book_chunks',columns:['id'],where:'book_id=? AND chapter=? AND page_number IS ? AND text_excerpt=?',whereArgs:[row['book_id'],row['chapter'],row['page_number'],row['text_excerpt']],limit:1);
        if(duplicate.isEmpty)await txn.insert('library_book_chunks',row);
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
    if(decoded['app_settings'] is List){
      for(final item in decoded['app_settings']){
        if(item is! Map || item['setting_key'] is! String || item['setting_value'] is! String)continue;
        final key=(item['setting_key'] as String).trim();
        if(key.isEmpty)continue;
        // Settings are merged by key; unrelated local settings remain untouched.
        await txn.insert('app_settings',{'setting_key':key,'setting_value':item['setting_value']},
          conflictAlgorithm:ConflictAlgorithm.replace);
      }
    }
  });
  // Replaced photos are removed only after the database transaction commits;
  // the storage service checks every remaining reference before deleting files.
  final photoStorage=PhotoStorageService(_db);
  for(final rawPhotos in replacedPhotoReferences){
    await photoStorage.deleteUnusedPhotos(rawPhotos);
  }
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
