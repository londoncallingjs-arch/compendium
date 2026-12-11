import 'dart:convert';

bool isValidCompendiumBackup(dynamic decoded) {
  if(decoded is! Map || decoded['format']!='COMPENDIUM_BACKUP' || decoded['entries'] is! List)return false;
  if(decoded['version']!=null && decoded['version'] is! int)return false;
  bool validRows(String key,List<String> requiredStrings,{List<String> requiredInts=const []}) {
    final value=decoded[key];
    if(value==null)return true; // Older backup versions may omit later sections.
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
  if(!validRows('recipes',['title','recipe_type']))return false;
  if(!validRows('sources',['title']))return false;
  if(!validRows('links',[],requiredInts:['source_id','target_id']))return false;
  if(!validRows('source_links',['target_type'],requiredInts:['source_id','target_id']))return false;
  final sourceLinks=decoded['source_links'];
  if(sourceLinks is List && sourceLinks.any((item)=>
      item is! Map || (item['target_type']!='entry' && item['target_type']!='recipe')))return false;
  if(!validRows('material_usage',['used_at'],requiredInts:['entry_id']))return false;
  final version=decoded['version'];
  if(version is int && (version<1 || version>2))return false;

  final photos=decoded['photo_files'];
  final photoMap=<String,String>{};
  if(photos!=null){
    if(photos is! Map)return false;
    for(final item in photos.entries){
      if(item.key is! String || (item.key as String).isEmpty || item.value is! String)return false;
      photoMap[item.key as String]=item.value as String;
    }
  }

  // Every photo path referenced by an archive row must have a matching,
  // non-empty and decodable payload. Otherwise restore would silently drop it.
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
