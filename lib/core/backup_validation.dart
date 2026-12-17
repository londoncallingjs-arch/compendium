import 'dart:convert';

bool isValidCompendiumBackup(dynamic decoded) {
  if(decoded is! Map || decoded['format']!='COMPENDIUM_BACKUP' || decoded['entries'] is! List)return false;
  if(decoded['version']!=null && decoded['version'] is! int)return false;
  bool validRows(String key,List<String> requiredStrings,{List<String> requiredInts=const []}) {
    final value=decoded[key];
    if(value==null)return true;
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
  if(decoded['app_settings']!=null){
    final settings=decoded['app_settings'];
    if(settings is! List)return false;
    final keys=<String>{};
    for(final item in settings){
      if(item is! Map || item['setting_key'] is! String || item['setting_value'] is! String)return false;
      final key=(item['setting_key'] as String).trim();
      if(key.isEmpty || !keys.add(key))return false;
    }
  }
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
  if(!validRows('diy_projects',['title','created','updated']))return false;
  final diyRows=decoded['diy_projects'];
  if(diyRows is List){
    for(final row in diyRows){
      if(row is! Map)return false;
      final raw=row['photo_paths'];
      if(raw is! String)return false;
      try{
        final paths=jsonDecode(raw);
        if(paths is! List||paths.any((path)=>path is! String||path.isEmpty))return false;
      }catch(_){return false;}
    }
  }
  if(decoded['diy_project_photo_files']!=null && decoded['diy_project_photo_files'] is! Map)return false;
  if(!validRows('recipes',['title','recipe_type']))return false;
  if(!validRows('sources',['title']))return false;
  if(!validRows('links',[],requiredInts:['source_id','target_id']))return false;
  if(!validRows('source_links',['target_type'],requiredInts:['source_id','target_id']))return false;
  final sourceLinks=decoded['source_links'];
  if(sourceLinks is List && sourceLinks.any((item)=>
      item is! Map || (item['target_type']!='entry' && item['target_type']!='recipe')))return false;
  if(!validRows('material_usage',['used_at'],requiredInts:['entry_id']))return false;
  if(!validRows('knowledge_claims',['claim_type','claim_text','evidence_type','confidence','review_status','language','created','updated'],requiredInts:['entry_id']))return false;
  if(!validRows('knowledge_claim_sources',['created'],requiredInts:['claim_id','source_id']))return false;
  if(!validRows('research_runs',['query','research_profile','status','started'],requiredInts:['entry_id']))return false;
  if(!validRows('festival_traditions',['name','region','description','created','updated']))return false;
  if(!validRows('festivals',['name','region','date_type','date_value','date_rule','customs','seasonal_background','historical_context','source_notes','created','updated'],requiredInts:['tradition_id']))return false;
  if(!validRows('festival_material_links',[],requiredInts:['festival_id','entry_id']))return false;
  if(!validRows('festival_source_links',[],requiredInts:['festival_id','source_id']))return false;
  if(!validRows('collection_lists',['name','description','created','updated']))return false;
  if(!validRows('collection_list_entries',['added_at'],requiredInts:['list_id','entry_id']))return false;
  if(!validRows('custom_categories',['name','description','created','updated']))return false;
  if(!validRows('library_books',['title','author','file_path','file_type','indexed_at','created','updated']))return false;
  if(!validRows('library_book_chunks',['chapter','text_excerpt','full_text'],requiredInts:['book_id']))return false;
  final version=decoded['version'];
  if(version is int && (version<1 || version>7))return false;

  // Resolve every relationship against IDs contained in this same backup.
  // Import must never silently discard a broken link or attach it to a
  // coincidentally matching ID in the destination database.
  Set<int>? idsFor(String section) {
    final rows=decoded[section];
    if(rows==null)return null;
    if(rows is! List)return null;
    final ids=<int>{};
    for(final row in rows){
      if(row is! Map)return null;
      // Older valid backups may omit primary IDs. Validate IDs when present,
      // while relationship checks below still require every referenced ID.
      final id=row['id'];
      if(id==null)continue;
      if(id is! int || !ids.add(id))return null;
    }
    return ids;
  }
  final entryIds=idsFor('entries');
  final recipeIds=idsFor('recipes');
  final sourceIds=idsFor('sources');
  final knowledgeClaimIds=idsFor('knowledge_claims');
  final festivalTraditionIds=idsFor('festival_traditions');
  final festivalIds=idsFor('festivals');
  final collectionListIds=idsFor('collection_lists');
  final libraryBookIds=idsFor('library_books');

  // Reject duplicate or missing primary IDs even when a section has no links.
  for(final section in ['entries','recipes','sources','knowledge_claims',
      'festival_traditions','festivals','collection_lists','library_books']){
    if(decoded[section]!=null && idsFor(section)==null)return false;
  }

  bool referencesExist(String section,String field,Set<int>? validIds) {
    final rows=decoded[section];
    if(rows==null)return true;
    if(rows is! List)return false;
    for(final row in rows){
      if(row is! Map)return false;
      final id=row[field];
      if(id is! int || validIds==null || !validIds.contains(id))return false;
    }
    return true;
  }

  final links=decoded['links'];
  if(links is List){
    for(final link in links){
      if(link is! Map || entryIds==null ||
          !entryIds.contains(link['source_id']) ||
          !entryIds.contains(link['target_id']) ||
          link['source_id']==link['target_id'])return false;
    }
  }
  if(sourceLinks is List){
    for(final link in sourceLinks){
      if(link is! Map || sourceIds==null || !sourceIds.contains(link['source_id']))return false;
      final targetIds=link['target_type']=='entry'?entryIds:recipeIds;
      if(targetIds==null || !targetIds.contains(link['target_id']))return false;
    }
  }
  if(!referencesExist('material_usage','entry_id',entryIds))return false;
  if(!referencesExist('knowledge_claims','entry_id',entryIds))return false;
  if(!referencesExist('research_runs','entry_id',entryIds))return false;
  if(!referencesExist('festivals','tradition_id',festivalTraditionIds))return false;
  if(!referencesExist('festival_material_links','festival_id',festivalIds))return false;
  if(!referencesExist('festival_material_links','entry_id',entryIds))return false;
  if(!referencesExist('festival_source_links','festival_id',festivalIds))return false;
  if(!referencesExist('festival_source_links','source_id',sourceIds))return false;
  if(!referencesExist('collection_list_entries','list_id',collectionListIds))return false;
  if(!referencesExist('collection_list_entries','entry_id',entryIds))return false;
  if(!referencesExist('library_book_chunks','book_id',libraryBookIds))return false;
  final claimSources=decoded['knowledge_claim_sources'];
  if(claimSources is List){
    for(final link in claimSources){
      if(link is! Map || knowledgeClaimIds==null || sourceIds==null ||
          !knowledgeClaimIds.contains(link['claim_id']) || !sourceIds.contains(link['source_id']))return false;
    }
  }

  final observations=decoded['observations'];
  if(observations is List){
    for(final observation in observations){
      if(observation is! Map)return false;
      final plantId=observation['plant_entry_id'];
      if(plantId!=null && (plantId is! int || entryIds==null || !entryIds.contains(plantId)))return false;
    }
  }
  final recipes=decoded['recipes'];
  if(recipes is List){
    for(final recipe in recipes){
      if(recipe is! Map || recipe['ingredient_entry_ids']==null)continue;
      if(recipe['ingredient_entry_ids'] is! String)return false;
      try{
        final ids=jsonDecode(recipe['ingredient_entry_ids'] as String);
        if(ids is! List || ids.any((id)=>id is! int || entryIds==null || !entryIds.contains(id)))return false;
      }catch(_){return false;}
    }
  }

  final recipeImages=decoded['recipe_image_files'];
  if(recipeImages!=null){
    if(recipeImages is! Map)return false;
    for(final item in recipeImages.entries){
      if(item.key is! String || (item.key as String).trim().isEmpty ||
          item.value is! String)return false;
      try{
        if(base64Decode(item.value as String).isEmpty)return false;
      }catch(_){
        return false;
      }
    }
  }

  final photos=decoded['photo_files'];
  final photoMap=<String,String>{};
  if(photos!=null){
    if(photos is! Map)return false;
    for(final item in photos.entries){
      if(item.key is! String || (item.key as String).isEmpty || item.value is! String)return false;
      photoMap[item.key as String]=item.value as String;
    }
  }
  for(final section in ['entries','observations']){
    final rows=decoded[section];
    if(rows is! List)continue;
    for(final row in rows){
      if(row is! Map || row['photos'] is! String)continue;
      final paths=jsonDecode(row['photos'] as String) as List;
      for(final path in paths.cast<String>()){
        final payload=photoMap[path];
        if(payload==null)return false;
        try{
          if(base64Decode(payload).isEmpty)return false;
        }catch(_){
          return false;
        }
      }
    }
  }
  return true;
}

List<String> removedPhotoPaths(Iterable<String> before,Iterable<String> after) =>
    before.toSet().difference(after.toSet()).toList();
