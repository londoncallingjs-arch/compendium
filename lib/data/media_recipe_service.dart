import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:sqflite/sqflite.dart';
import 'archive_db.dart';

class MediaRecipeService {
  MediaRecipeService._();
  static final instance=MediaRecipeService._();
  static const _storage=FlutterSecureStorage();
  static const _apiKeyName='compendium_transcription_api_key';
  Future<void> saveApiKey(String value) async {
    final key=value.trim();
    if(key.isEmpty){await _storage.delete(key:_apiKeyName);}else{await _storage.write(key:_apiKeyName,value:key);}
  }
  Future<bool> hasApiKey() async => (await _storage.read(key:_apiKeyName))?.isNotEmpty==true;

  static String? _jsonObjectAt(String source,int start){
    var depth=0,inString=false,escaped=false;
    for(var i=start;i<source.length;i++){
      final ch=source[i];
      if(inString){
        if(escaped){escaped=false;continue;}
        if(ch=='\\'){escaped=true;continue;}
        if(ch=='"')inString=false;
        continue;
      }
      if(ch=='"'){inString=true;continue;}
      if(ch=='{')depth++;
      if(ch=='}'){
        depth--;
        if(depth==0)return source.substring(start,i+1);
      }
    }
    return null;
  }

  Future<Map<String,String>> fetchVideoMetadata(String rawUrl) async {
    final uri=Uri.tryParse(rawUrl.trim());
    if(uri==null||!['http','https'].contains(uri.scheme)||uri.host.isEmpty)throw const FormatException('Bitte einen gültigen Video-Link einfügen.');
    String title='',creator='',description='',captions='',platform=uri.host.replaceFirst('www.','');
    try{
      final endpoint=uri.host.contains('tiktok.com')
        ?Uri.https('www.tiktok.com','/oembed',{'url':uri.toString()})
        :uri.host.contains('youtube.com')||uri.host.contains('youtu.be')
          ?Uri.https('www.youtube.com','/oembed',{'url':uri.toString(),'format':'json'})
          :null;
      if(endpoint!=null){
        final response=await http.get(endpoint,headers:{'User-Agent':'Mozilla/5.0'}).timeout(const Duration(seconds:12));
        if(response.statusCode==200){
          final data=jsonDecode(response.body);
          if(data is Map){title=(data['title']??'').toString();creator=(data['author_name']??'').toString();}
        }
      }
    }catch(_){}
    try{
      final response=await http.get(uri,headers:{'User-Agent':'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36'}).timeout(const Duration(seconds:15));
      if(response.statusCode==200){
        final doc=html_parser.parse(response.body);
        String meta(String property)=>doc.querySelector('meta[property="$property"]')?.attributes['content']??'';
        title=title.isNotEmpty?title:(meta('og:title').isNotEmpty?meta('og:title'):doc.querySelector('title')?.text??'');
        description=meta('og:description');
        creator=creator.isNotEmpty?creator:meta('og:site_name');
        if(uri.host.contains('youtube.com')||uri.host.contains('youtu.be')){
          try{
            final marker=response.body.indexOf('"playerCaptionsTracklistRenderer":');
            final start=marker<0?-1:response.body.indexOf('{',marker);
            final raw=start<0?null:_jsonObjectAt(response.body,start);
            if(raw!=null){
              final parsed=jsonDecode(raw) as Map<String,dynamic>;
              final tracks=(parsed['captionTracks'] as List?)??[];
              if(tracks.isNotEmpty){
                final track=tracks.first as Map;
                final captionUrl=Uri.tryParse((track['baseUrl']??'').toString());
                if(captionUrl!=null){
                  final captionResponse=await http.get(captionUrl).timeout(const Duration(seconds:12));
                  if(captionResponse.statusCode==200){
                    final captionDoc=html_parser.parse(captionResponse.body);
                    captions=captionDoc.querySelectorAll('text').map((e)=>e.text.trim()).where((e)=>e.isNotEmpty).join(' ');
                  }
                }
              }
            }
          }catch(_){}
        }
        if(description.isEmpty)description=doc.querySelector('meta[name="description"]')?.attributes['content']??'';
      }
    }catch(_){}
    return {'url':uri.toString(),'platform':platform,'title':title,'creator':creator,'description':description,'captions':captions};
  }

  Future<Map<String,String>> structureTranscript(String transcript) async {
    final key=await _storage.read(key:_apiKeyName);
    if(key==null||key.trim().isEmpty)throw StateError('Bitte zuerst einen API-Key hinterlegen.');
    final response=await http.post(Uri.https('api.openai.com','/v1/chat/completions'),
      headers:{'Authorization':'Bearer ${key.trim()}','Content-Type':'application/json'},
      body:jsonEncode({
        'model':'gpt-4o-mini','response_format':{'type':'json_object'},
        'messages':[
          {'role':'system','content':'Du strukturierst ein gesprochenes spirituelles oder folkloristisches Ritual als neutrales Archiv-Rezept. Erfinde keine fehlenden Zutaten, Zeiten oder Schritte. Unbekanntes bleibt leer. Bewahre Warnungen und Unsicherheiten. Gib ausschließlich JSON mit title,purpose,best_time,moon_phase,weekday,festival,ingredients,method zurück. method ist eine nummerierte Schritt-für-Schritt-Anleitung. Zutaten und Schritte dürfen nur aus dem Transkript abgeleitet werden.'},
          {'role':'user','content':transcript}
        ],
        'temperature':0.1
      })).timeout(const Duration(minutes:2));
    if(response.statusCode<200||response.statusCode>=300)throw Exception('KI-Strukturierung fehlgeschlagen (HTTP ${response.statusCode}).');
    final decoded=jsonDecode(response.body) as Map<String,dynamic>;
    final choices=decoded['choices'] as List?;
    if(choices==null||choices.isEmpty)throw const FormatException('Keine strukturierte KI-Antwort erhalten.');
    final content=((choices.first as Map)['message'] as Map)['content'] as String;
    final result=jsonDecode(content) as Map<String,dynamic>;
    return {for(final key in ['title','purpose','best_time','moon_phase','weekday','festival','ingredients','method'])key:(result[key]??'').toString()};
  }

  Future<String> transcribeFile(String path,{String language='de'}) async {
    final key=await _storage.read(key:_apiKeyName);
    if(key==null||key.trim().isEmpty)throw StateError('Bitte hinterlege zuerst deinen Transkriptions-API-Key in den Video-Rezept-Einstellungen.');
    final file=File(path);
    if(!await file.exists())throw StateError('Die ausgewählte Mediendatei ist nicht mehr verfügbar.');
    final size=await file.length();
    if(size>25*1024*1024)throw StateError('Die Datei ist größer als 25 MB. Bitte kürze das Video oder wähle eine kleinere Audiodatei.');
    final uri=Uri.https('api.openai.com','/v1/audio/transcriptions');
    final request=http.MultipartRequest('POST',uri)
      ..headers['Authorization']='Bearer ${key.trim()}'
      ..fields['model']='whisper-1'
      ..fields['language']=language
      ..files.add(await http.MultipartFile.fromPath('file',path));
    final streamed=await request.send().timeout(const Duration(minutes:8));
    final response=await http.Response.fromStream(streamed);
    if(response.statusCode<200||response.statusCode>=300){
      String detail='HTTP ${response.statusCode}';
      try{detail=(jsonDecode(response.body) as Map)['error']?['message']?.toString()??detail;}catch(_){}
      throw Exception('Transkription fehlgeschlagen: $detail');
    }
    final decoded=jsonDecode(response.body);
    final text=(decoded is Map?decoded['text']:'')?.toString().trim()??'';
    if(text.isEmpty)throw const FormatException('Der Dienst hat keinen Transkripttext zurückgegeben.');
    return text;
  }

  Future<List<Map<String,Object?>>> recipes({String filter='all',String query=''}) async {
    final clauses=<String>[],args=<Object?>[];
    if(filter=='open')clauses.add('(transferred_at IS NULL OR transferred_at="")');
    if(filter=='transferred')clauses.add('(transferred_at IS NOT NULL AND transferred_at<>"")');
    if(query.trim().isNotEmpty){clauses.add('(title LIKE ? OR purpose LIKE ? OR ingredients LIKE ? OR transcript LIKE ?)');final q='%${query.trim()}%';args.addAll([q,q,q,q]);}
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
