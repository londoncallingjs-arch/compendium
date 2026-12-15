import 'dart:io';
import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:read_pdf_text/read_pdf_text.dart';
import 'package:sqflite/sqflite.dart';
import 'archive_db.dart';
import 'repositories.dart';

class LibraryRepository {
  LibraryRepository._();
  static final instance=LibraryRepository._();
  Future<List<Map<String,Object?>>> books()=>ArchiveDb.instance.db.rawQuery('SELECT b.*, COUNT(c.id) AS indexed_chunks FROM library_books b LEFT JOIN library_book_chunks c ON c.book_id=b.id GROUP BY b.id ORDER BY b.title COLLATE NOCASE');

  Future<int> importBook(String path,{String title='',String author='',int? existingBookId}) async {
    final source=File(path);
    if(!await source.exists())throw StateError('Die Buchdatei ist nicht mehr erreichbar.');
    final ext=p.extension(path).toLowerCase().replaceFirst('.','');
    if(!['pdf','epub','txt'].contains(ext))throw const FormatException('Unterstützt werden PDF, EPUB und TXT.');

    // Keep a private, durable app-managed copy. Picker cache paths and external
    // folder permissions are not reliable after the app is closed or restarted.
    final support=await getApplicationSupportDirectory();
    final libraryDir=Directory(p.join(support.path,'compendium_library'));
    await libraryDir.create(recursive:true);
    final normalizedSource=p.normalize(source.absolute.path);
    final normalizedLibrary=p.normalize(libraryDir.absolute.path)+p.separator;
    final File storedFile;
    final bool createdCopy=!normalizedSource.startsWith(normalizedLibrary);
    if(!createdCopy){
      storedFile=source;
    }else{
      final safeName=p.basename(path).replaceAll(RegExp(r'[^A-Za-z0-9._-]'),'_');
      final destination=p.join(libraryDir.path,'${DateTime.now().microsecondsSinceEpoch}_$safeName');
      storedFile=await source.copy(destination);
    }

    try {
      final bytes=await storedFile.readAsBytes();
      final pages=await _extract(bytes,ext,path:storedFile.path);
      final now=DateTime.now().toIso8601String();
      final cleanTitle=title.trim().isEmpty?p.basenameWithoutExtension(path):title.trim();
      final reference=storedFile.path;
      return await ArchiveDb.instance.db.transaction((txn)async{
        final found=existingBookId==null
          ? await txn.query('library_books',columns:['id'],where:'file_path=? OR (title=? AND file_size=?)',whereArgs:[reference,cleanTitle,bytes.length],limit:1)
          : await txn.query('library_books',columns:['id'],where:'id=?',whereArgs:[existingBookId],limit:1);
        final values=<String,Object?>{'title':cleanTitle,'author':author.trim(),'file_path':reference,'file_type':ext,'file_size':bytes.length,'indexed_at':now,'updated':now};
        final int id;
        if(found.isEmpty){id=await txn.insert('library_books',{...values,'created':now});}
        else{id=found.first['id'] as int;await txn.update('library_books',values,where:'id=?',whereArgs:[id]);await txn.delete('library_book_chunks',where:'book_id=?',whereArgs:[id]);}
        for(final page in pages){
          final text=page.text.trim();
          if(text.isEmpty)continue;
          final chunks=_chunks(text,1400);
          for(final chunk in chunks){
            await txn.insert('library_book_chunks',{'book_id':id,'chapter':page.chapter,'page_number':page.page,'text_excerpt':chunk.length>260?chunk.substring(0,260):chunk,'full_text':chunk});
          }
        }
        return id;
      });
    } catch (_) {
      if(createdCopy){try{await storedFile.delete();}catch(_){}}
      rethrow;
    }
  }

  Future<String?> existingBookPath(int id) async {
    final rows=await ArchiveDb.instance.db.query('library_books',columns:['file_path'],where:'id=?',whereArgs:[id],limit:1);
    if(rows.isEmpty)return null;
    final path=(rows.first['file_path']??'').toString();
    if(path.isEmpty||path.startsWith('picked://'))return null;
    return await File(path).exists()?path:null;
  }

  Future<List<_BookPage>> _extract(List<int> bytes,String type,{String? path}) async {
    if(type=='txt'){
      final text=utf8.decode(bytes,allowMalformed:true);
      return _chunks(text,5000).asMap().entries.map((e)=>_BookPage('Text',null,e.value)).toList();
    }
    if(type=='pdf'){
      if(path==null)throw StateError('Für PDF-Textauslesung wird der lokale Dateipfad benötigt.');
      final pageTexts=await ReadPdfText.getPDFtextPaginated(path);
      return pageTexts.asMap().entries.where((e)=>e.value.trim().isNotEmpty)
        .map((e)=>_BookPage('Seite ${e.key+1}',e.key+1,e.value)).toList();
    }
    final archive=ZipDecoder().decodeBytes(bytes);
    final htmlFiles=archive.files.where((f)=>f.isFile&&['.xhtml','.html','.htm'].any((ext)=>f.name.toLowerCase().endsWith(ext))).toList();
    final result=<_BookPage>[];
    for(final file in htmlFiles){
      final content=file.content;
      if(content is! List<int>)continue;
      final doc=html_parser.parse(utf8.decode(content,allowMalformed:true));
      final body = doc.body;
      final structured = body == null
          ? ''
          : body.querySelectorAll('h1,h2,h3,h4,p,li,blockquote')
              .map((node) => node.text.trim())
              .where((value) => value.isNotEmpty)
              .join('\\n\\n');
      final text=structured.trim().isNotEmpty
          ? structured
          : (body?.text??doc.documentElement?.text??'');
      if(text.trim().isEmpty)continue;
      final chapter=p.basenameWithoutExtension(file.name);
      result.addAll(_chunks(text,5000).asMap().entries.map((e)=>_BookPage(chapter,null,e.value)));
    }
    return result;
  }

  List<String> _chunks(String text,int max){
    final normalized=text
        .replaceAll('\r\n','\n')
        .replaceAll('\r','\n')
        .split(RegExp(r'\n[ \t]*\n+'))
        .map((paragraph)=>paragraph.replaceAll(RegExp(r'[ \t]+'),' ').trim())
        .where((paragraph)=>paragraph.isNotEmpty)
        .toList();
    if(normalized.isEmpty)return [];
    final out=<String>[];
    var buffer='';
    void flush(){
      if(buffer.trim().isNotEmpty)out.add(buffer.trim());
      buffer='';
    }
    for(final paragraph in normalized){
      if(paragraph.length<=max){
        final candidate=buffer.isEmpty?paragraph:'$buffer\n\n$paragraph';
        if(candidate.length<=max){buffer=candidate;continue;}
        flush();
        buffer=paragraph;
        continue;
      }
      flush();
      final words=paragraph.split(' ');
      var part='';
      for(final word in words){
        final candidate=part.isEmpty?word:'$part $word';
        if(candidate.length>max&&part.isNotEmpty){out.add(part);part=word;}
        else{part=candidate;}
      }
      if(part.isNotEmpty)buffer=part;
    }
    flush();
    return out;
  }

  Future<List<Map<String,Object?>>> searchBooks(String query,{int limit=160}) async {
    final term=query.trim();
    if(term.isEmpty)return [];
    String normalize(String value)=>value.toLowerCase()
      .replaceAll('ä','ae').replaceAll('ö','oe').replaceAll('ü','ue')
      .replaceAll('ß','ss').replaceAll(RegExp(r'[^a-z0-9 ]'),' ')
      .replaceAll(RegExp(r'\s+'),' ').trim();
    final words=normalize(term).split(' ').where((word)=>word.length>1).toSet();
    if(words.isEmpty)return [];
    final rows=await ArchiveDb.instance.db.rawQuery('''
      SELECT c.id AS chunk_id,b.id AS book_id,c.chapter,c.page_number,
        COALESCE(c.text_excerpt,'') AS text_excerpt,
        COALESCE(c.full_text,'') AS full_text,b.title AS book_title,b.author
      FROM library_books b
      INNER JOIN library_book_chunks c ON c.book_id=b.id
    ''');
    final matches=<Map<String,Object?>>[];
    for(final row in rows){
      final full=(row['full_text']??'').toString();
      final metadata='${row['book_title']??''} ${row['author']??''}';
      final searchable=normalize('$metadata $full');
      final score=words.where(searchable.contains).length;
      if(score==0)continue;
      final hit=Map<String,Object?>.from(row);
      final lower=full.toLowerCase();
      final first=words.map((word)=>lower.indexOf(word)).where((index)=>index>=0)
        .fold<int?>(null,(best,index)=>best==null||index<best?index:best);
      if(first!=null){
        final from=(first-100).clamp(0,full.length).toInt();
        final to=(from+280).clamp(0,full.length).toInt();
        hit['text_excerpt']=full.substring(from,to);
      }
      hit['_match_score']=score;
      matches.add(hit);
    }
    matches.sort((a,b)=>(b['_match_score'] as int).compareTo(a['_match_score'] as int));
    return matches.take(limit).map((row){
      final clean=Map<String,Object?>.from(row)..remove('_match_score');
      return clean;
    }).toList();
  }

  Future<void> removeBook(int id) async => ArchiveDb.instance.db.delete('library_books',where:'id=?',whereArgs:[id]);

  Future<List<Map<String,Object?>>> translationChunks(int bookId) =>
      ArchiveDb.instance.db.query('library_book_chunks',where:'book_id=?',whereArgs:[bookId],orderBy:'id ASC');

  Future<String?> cachedTranslation(int bookId,int chunkId) async {
    final key='book_translation_${bookId}_${chunkId}';
    final rows=await ArchiveDb.instance.db.query('app_settings',columns:['setting_value'],where:'setting_key=?',whereArgs:[key],limit:1);
    return rows.isEmpty?null:rows.first['setting_value']?.toString();
  }

  Future<void> saveCachedTranslation(int bookId,int chunkId,String translated) async {
    final key='book_translation_${bookId}_${chunkId}';
    await ArchiveDb.instance.db.insert('app_settings',{'setting_key':key,'setting_value':translated},conflictAlgorithm:ConflictAlgorithm.replace);
  }

  Future<int> saveBookHit(Map<String,Object?> hit,{String? targetType,int? targetId}) async {
    final title=(hit['book_title']??'Unbekanntes Buch').toString();
    final author=(hit['author']??'').toString();
    final locator=[hit['chapter'],hit['page_number']==null?null:'Seite ${hit['page_number']}'].where((v)=>v!=null&&v.toString().isNotEmpty).join(' · ');
    final candidates=await SourceRepository.instance.sources();
    final existing=candidates.where((source)=>
      source['source_type']=='Lokales Buch' &&
      source['title']==title &&
      (source['author']??'').toString()==author &&
      (source['locator']??'').toString()==locator &&
      (source['original_text']??'').toString()==(hit['full_text']??'').toString()
    ).toList();
    final int sourceId;
    if(existing.isEmpty){
      sourceId=await SourceRepository.instance.saveSource({
        'title':title,'source_type':'Lokales Buch','author':author,
        'locator':locator,'notes':hit['text_excerpt']??'','original_text':hit['full_text']??'',
        'tradition':'Eigene Bibliothek',
      });
    }else{
      sourceId=existing.first['id'] as int;
    }
    if(targetType!=null&&targetId!=null){
      final linked=await SourceRepository.instance.sourceLinks(sourceId);
      final targets=linked.map((link)=> <String,Object?>{
        'target_type':link['target_type'],'target_id':link['target_id'],
      }).toList();
      targets.add({'target_type':targetType,'target_id':targetId});
      await SourceRepository.instance.setSourceLinks(sourceId,targets);
    }
    return sourceId;
  }
}
class _BookPage {final String chapter;final int? page;final String text;const _BookPage(this.chapter,this.page,this.text);}
