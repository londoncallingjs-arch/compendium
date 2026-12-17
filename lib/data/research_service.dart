import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Seven domain-specific research profiles. Each profile adds its own query
/// vocabulary, source preferences and safety rules to the common search flow.
class ResearchProfile {
  final String id;
  final String label;
  final List<String> queryTerms;
  final List<String> preferredDomains;
  final List<String> safetyTerms;
  const ResearchProfile({
    required this.id,
    required this.label,
    required this.queryTerms,
    this.preferredDomains = const [],
    this.safetyTerms = const [],
  });
}

class ResearchProfiles {
  static const all = <ResearchProfile>[
    ResearchProfile(
      id: 'plants_herbs', label: 'Pflanzen & Kräuter',
      queryTerms: ['botanical name', 'plant identification', 'traditional uses', 'toxicity', 'contraindications'],
      preferredDomains: ['powo.science.kew.org', 'plants.usda.gov', 'ema.europa.eu', 'pubmed.ncbi.nlm.nih.gov'],
      safetyTerms: ['toxic', 'poisonous', 'pregnancy', 'contraindication', 'liver', 'kidney', 'allergy'],
    ),
    ResearchProfile(
      id: 'stones_minerals', label: 'Steine & Mineralien',
      queryTerms: ['mineral composition', 'geology', 'physical properties', 'traditional symbolism', 'dust hazard'],
      preferredDomains: ['mindat.org', 'geology.com', 'webmineral.com'],
      safetyTerms: ['silica', 'asbestos', 'lead', 'mercury', 'radioactive', 'dust', 'fibrous'],
    ),
    ResearchProfile(
      id: 'resins_incense', label: 'Harze & Räucherstoffe',
      queryTerms: ['botanical origin', 'resin chemistry', 'traditional incense', 'smoke safety', 'allergens'],
      preferredDomains: ['pubmed.ncbi.nlm.nih.gov', 'ema.europa.eu', 'powo.science.kew.org'],
      safetyTerms: ['smoke', 'asthma', 'irritant', 'allergen', 'toxic', 'ventilation', 'pregnancy'],
    ),
    ResearchProfile(
      id: 'oils_salts', label: 'Öle & Salze',
      queryTerms: ['composition', 'chemical safety', 'dermal irritation', 'ingestion risk', 'traditional uses'],
      preferredDomains: ['pubmed.ncbi.nlm.nih.gov', 'ema.europa.eu', 'echa.europa.eu'],
      safetyTerms: ['undiluted', 'photosensitivity', 'ingestion', 'irritation', 'corrosive', 'essential oil', 'pregnancy'],
    ),
    ResearchProfile(
      id: 'animal_materials', label: 'Tierische Materialien',
      queryTerms: ['species identification', 'legal protection', 'zoonosis', 'ethical sourcing', 'folklore'],
      preferredDomains: ['cites.org', 'bfn.de', 'iucnredlist.org'],
      safetyTerms: ['protected species', 'endangered', 'pathogen', 'zoonosis', 'biohazard', 'illegal trade'],
    ),
    ResearchProfile(
      id: 'water_earth_found', label: 'Wasser, Erde & Fundstoffe',
      queryTerms: ['environmental contamination', 'microbiology', 'sampling safety', 'local folklore', 'handling precautions'],
      preferredDomains: ['umweltbundesamt.de', 'who.int', 'echa.europa.eu'],
      safetyTerms: ['bacteria', 'parasite', 'sewage', 'heavy metal', 'contamination', 'mold', 'chemical'],
    ),
    ResearchProfile(
      id: 'folklore_symbolism', label: 'Zauber, Spelljars & Folklore',
      queryTerms: ['Zauber', 'Spelljars', 'Zauberglas', 'Hexenglas', 'Spruch', 'Brauch', 'historische Quellen', 'Volkskunde', 'regionale Überlieferungen'],
      preferredDomains: ['de.wikisource.org', 'deutsche-digitale-bibliothek.de', 'volkskundemuseum.at', 'archive.org', 'gutenberg.org', 'journals.openedition.org'],
      safetyTerms: ['cultural appropriation', 'closed practice', 'misattributed', 'modern invention'],
    ),
  ];

  static ResearchProfile byId(String id) =>
      all.firstWhere((profile) => profile.id == id, orElse: () => all.last);

  static ResearchProfile suggest(String category, {String title = ''}) {
    final text = '$category $title'.toLowerCase();
    if (text.contains('ritual') || text.contains('zauber') || text.contains('spell') || text.contains('spelljar') || text.contains('spell jar') || text.contains('zauberglas') || text.contains('hexenglas') || text.contains('spruch') || text.contains('beschwörung') ||
        text.contains('fluch') || text.contains('schutz') || text.contains('reinigung') ||
        text.contains('folklore') || text.contains('überliefer')) return all[6];
    if (text.contains('kräuter') || text.contains('pflanz') || text.contains('blüte') || text.contains('wurzel') || text.contains('gewürz')) return all[0];
    if (text.contains('stein') || text.contains('kristall') || text.contains('mineral')) return all[1];
    if (text.contains('harz') || text.contains('räucher') || text.contains('rauch') || text.contains('weihrauch')) return all[2];
    if (text.contains('öl') || text.contains('salz')) return all[3];
    if (text.contains('tier') || text.contains('feder') || text.contains('knochen') || text.contains('fell') || text.contains('insek')) return all[4];
    if (text.contains('wasser') || text.contains('erde') || text.contains('fund') || text.contains('sand') || text.contains('schlamm')) return all[5];
    return all[6];
  }
}

class ResearchService {
  ResearchService._();

  /// Resolves only known search-provider redirect links. A normal result URL
  /// may legitimately contain its own `url=` or `target=` query parameter;
  /// those must never be mistaken for a search redirect.
  static String resultUrlFromSearchLink(String href) {
    final raw = href.trim();
    if (raw.isEmpty || raw.startsWith('#') ||
        raw.toLowerCase().startsWith('javascript:')) return '';
    final absolute = raw.startsWith('//') ? 'https:$raw' : raw;
    final parsed = Uri.tryParse(absolute);
    if (parsed == null) return '';
    var uri = parsed;

    for (var depth = 0; depth < 3; depth++) {
      final host = uri.host.toLowerCase();
      String? target;
      if (host == 'duckduckgo.com' || host.endsWith('.duckduckgo.com')) {
        target = uri.queryParameters['uddg'];
      } else if (host == 'startpage.com' || host.endsWith('.startpage.com')) {
        target = uri.queryParameters['url'] ??
            uri.queryParameters['target'] ??
            uri.queryParameters['uddg'];
      }
      if (target == null || target.trim().isEmpty) break;
      final next = Uri.tryParse(target.trim());
      if (next == null) return '';
      uri = next;
    }

    if ((uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty || uri.userInfo.isNotEmpty) return '';
    return uri.removeFragment().toString();
  }

  static String _resultUrl(String href) => resultUrlFromSearchLink(href);

  static String _host(String url) => Uri.tryParse(url)?.host.toLowerCase() ?? '';

  static bool _isPreferredDomain(String host, String domain) =>
      host == domain || host.endsWith('.$domain');

  static String _queryFor(ResearchProfile profile, String term, String language) {
    final german = language == 'Deutsch';
    final safety = profile.id == 'folklore_symbolism'
        ? (german ? 'historische Quellen regionale Überlieferungen Volkskunde Brauchtum Ritualgeschichte' : 'historical sources regional folklore ethnography ritual history')
        : (german ? 'Sicherheit Giftigkeit Gefahren Anwendungshinweise' : 'safety toxicology hazards precautions');
    final profileTerms = german ? {
      'plants_herbs':'Pflanzenbestimmung botanischer Name traditionelle Verwendung Giftigkeit Gegenanzeigen',
      'stones_minerals':'Mineral Zusammensetzung Geologie Eigenschaften Symbolik Staubgefahr',
      'resins_incense':'Harz Herkunft Räucherwerk Rauch Sicherheit Allergien',
      'oils_salts':'Zusammensetzung chemische Sicherheit Hautreizung Einnahmerisiken traditionelle Verwendung',
      'animal_materials':'Artbestimmung Artenschutz Hygiene Herkunft Volkskunde',
      'water_earth_found':'Umweltbelastung Verunreinigung Probenahme Sicherheit regionale Überlieferung',
      'folklore_symbolism':'Zauber Spelljars Zauberglas Hexenglas Zaubersprüche Sprüche Beschwörungen Bannzauber Schutzzauber Liebeszauber Volkskunde historische Quellen regionale Bräuche Überlieferungen',
      'diy_projects':'Bastelanleitung DIY Schritt für Schritt Materialliste Werkzeug Anleitung Sicherheit deutschsprachige Anleitung',
    }[profile.id] ?? 'deutschsprachige Fachinformationen'
        : profile.queryTerms.join(' ');
    final languageHint = german ? 'German OR deutschsprachig OR English' : 'English OR German';
    // Do not constrain by country or language: folklore and modern practice
    // are often documented in English-language communities and archives.
    return '${term.trim()} $profileTerms $safety $languageHint';
  }

  static int _germanLanguageScore(String title, String snippet) {
    final text = ' ${title.toLowerCase()} ${snippet.toLowerCase()} ';
    const german = [' der ', ' die ', ' das ', ' und ', ' mit ', ' von ', ' für ', ' über ', ' nicht ', ' sind ', ' wird ', ' werden ', ' kann ', ' können ', ' verwendung ', ' eigenschaften ', ' bedeutung ', ' pflanzen ', ' mineralien ', ' wirkung ', ' herkunft ', ' beschreibung ', ' pflege ', ' reinigen ', ' aufladen '];
    const english = [' the ', ' and ', ' of ', ' with ', ' from ', ' for ', ' this ', ' that ', ' are ', ' is ', ' used ', ' uses ', ' properties ', ' meaning ', ' healing ', ' crystal ', ' stone ', ' plant ', ' traditional ', ' toxicity ', ' safety '];
    return german.where(text.contains).length - english.where(text.contains).length;
  }

  static List<String> safetyFlags(ResearchProfile profile, String text) {
    final lower = text.toLowerCase();
    final flags = <String>[];
    for (final term in profile.safetyTerms) {
      if (lower.contains(term.toLowerCase()) && !flags.contains(term)) flags.add(term);
    }
    return flags;
  }

  static String evidenceTypeFor(ResearchProfile profile, String host, String text) {
    final lowerHost = host.toLowerCase();
    final lowerText = text.toLowerCase();
    if (lowerHost.contains('pubmed') || lowerHost.contains('ema.europa') ||
        lowerHost.contains('echa.europa') || lowerHost.contains('who.int') ||
        lowerHost.contains('umweltbundesamt')) return 'scientific';
    if (lowerHost.contains('kew.org') || lowerHost.contains('mindat.org') ||
        lowerHost.contains('geology.com') || lowerHost.contains('gbif.org')) return 'reference';
    if (profile.id == 'folklore_symbolism') {
      if (lowerHost.contains('reddit.com') || lowerHost.contains('tumblr.com') ||
          lowerHost.contains('patheos.com') ||
          lowerText.contains('modern witchcraft') || lowerText.contains('contemporary practice')) return 'modern_practice';
      if (lowerHost.contains('archive.org') || lowerHost.contains('gutenberg.org') ||
          lowerHost.contains('wikisource') || lowerHost.contains('openedition') ||
          lowerHost.contains('deutsche-digitale-bibliothek') ||
          lowerHost.contains('volkskundemuseum')) return 'historical';
      if (lowerText.contains('traditional') || lowerText.contains('tradition') ||
          lowerText.contains('folklore') || lowerText.contains('folk belief')) return 'traditional';
      return 'unclassified';
    }
    if (host.contains('cites.org') || host.contains('bfn.de') ||
        host.contains('iucnredlist')) return 'regulatory';
    if (text.toLowerCase().contains('traditional') ||
        text.toLowerCase().contains('tradition') ||
        text.toLowerCase().contains('folklore')) return 'traditional';
    return 'unclassified';
  }

  static Set<String> _queryWords(String value) {
    const ignored = {
      'und', 'oder', 'der', 'die', 'das', 'ein', 'eine', 'einer', 'eines',
      'mit', 'von', 'für', 'auf', 'aus', 'zum', 'zur', 'the', 'and', 'for',
      'with', 'from', 'into', 'about', 'what', 'how', 'use', 'uses',
    };
    return value.toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9äöüß]+'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.length >= 3 && !ignored.contains(word))
        .toSet();
  }

  /// Conservative relevance gate: a result must mention the actual requested
  /// subject, not merely the broad profile vocabulary added to the query.
  static int relevanceScore(String requestedTerm, String title, String snippet) {
    final words = _queryWords(requestedTerm);
    if (words.isEmpty) return 0;
    final titleWords = _queryWords(title);
    final bodyWords = _queryWords(snippet);
    final titleText = title.toLowerCase();
    var score = 0;
    var matched = 0;
    for (final word in words) {
      if (titleWords.contains(word)) {
        score += 4;
        matched++;
      } else if (bodyWords.contains(word)) {
        score += 1;
        matched++;
      }
    }
    final normalizedPhrase = requestedTerm.toLowerCase().trim();
    final exactTitle = normalizedPhrase.length >= 4 && titleText.contains(normalizedPhrase);
    if (exactTitle) score += 5;
    if (words.length >= 2 && matched < 2 && !exactTitle) return 0;
    return score;
  }

  static String _plainText(String value) => value
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'\\s+'), ' ')
      .trim();

  static Future<Map<String,dynamic>> _getJson(Uri uri) async {
    final response=await http.get(uri,headers:{
      'Accept':'application/json',
      'User-Agent':'COMPENDIUM/1.0 (personal knowledge archive)',
    }).timeout(const Duration(seconds:12));
    if(response.statusCode<200||response.statusCode>=300){
      throw HttpException('JSON API HTTP ${response.statusCode}',uri:uri);
    }
    final decoded=jsonDecode(response.body);
    if(decoded is! Map<String,dynamic>)throw const FormatException('Ungültige JSON-Antwort.');
    return decoded;
  }

  static Map<String,String>? _apiResult({
    required String title,
    required String url,
    required String snippet,
    required ResearchProfile profile,
    required String provider,
    required String requestedTerm,
  }) {
    final cleanTitle=_plainText(title);
    final cleanSnippet=_plainText(snippet);
    final cleanUrl=resultUrlFromSearchLink(url);
    if(cleanTitle.isEmpty||cleanUrl.isEmpty)return null;
    final score=relevanceScore(requestedTerm,cleanTitle,cleanSnippet);
    if(score<=0)return null;
    final host=_host(cleanUrl);
    final combined='$cleanTitle $cleanSnippet';
    final flags=safetyFlags(profile,combined);
    final preferred=profile.preferredDomains.any((domain)=>_isPreferredDomain(host,domain));
    return {
      'title':cleanTitle,
      'url':cleanUrl,
      'snippet':cleanSnippet.length>700?'${cleanSnippet.substring(0,700)}…':cleanSnippet,
      'profile':profile.id,
      'profile_label':profile.label,
      'evidence_type':evidenceTypeFor(profile,host,combined),
      'confidence':preferred?'moderate':'limited',
      'relevance_score':score.toString(),
      'safety_flags':flags.join(', '),
      'safety_review':flags.isEmpty?'needs_review':'safety_attention',
      'preferred_source':preferred?'true':'false',
      'host':host,
      'search_engine':provider,
    };
  }

  static Future<List<Map<String,String>>> _searchWikipedia({
    required String requestedTerm,
    required String languageCode,
    required ResearchProfile profile,
  }) async {
    final host=languageCode=='de'?'de.wikipedia.org':'en.wikipedia.org';
    final uri=Uri.https(host,'/w/api.php',{
      'action':'query','list':'search','srsearch':requestedTerm,
      'format':'json','origin':'*','srlimit':'10','utf8':'1',
    });
    final json=await _getJson(uri);
    final query=json['query'];
    final items=query is Map?query['search']:null;
    if(items is! List)return <Map<String,String>>[];
    final found=<Map<String,String>>[];
    for(final item in items){
      if(item is! Map)continue;
      final title=item['title']?.toString()??'';
      final snippet=item['snippet']?.toString()??'';
      final url='https://$host/wiki/${Uri.encodeComponent(title.replaceAll(' ','_'))}';
      final result=_apiResult(title:title,url:url,snippet:snippet,profile:profile,
        provider:languageCode=='de'?'Wikipedia DE':'Wikipedia EN',requestedTerm:requestedTerm);
      if(result!=null)found.add(result);
    }
    return found;
  }

  static Future<List<Map<String,String>>> _searchOpenLibrary({
    required String requestedTerm,
    required ResearchProfile profile,
  }) async {
    final uri=Uri.https('openlibrary.org','/search.json',{
      'q':requestedTerm,'limit':'10',
      'fields':'key,title,author_name,first_publish_year,subject',
    });
    final json=await _getJson(uri);
    final docs=json['docs'];
    if(docs is! List)return <Map<String,String>>[];
    final found=<Map<String,String>>[];
    for(final item in docs){
      if(item is! Map)continue;
      final title=item['title']?.toString()??'';
      final authors=item['author_name'] is List?(item['author_name'] as List).take(3).join(', '):'';
      final year=item['first_publish_year']?.toString()??'';
      final subjects=item['subject'] is List?(item['subject'] as List).take(5).join(', '):'';
      final key=item['key']?.toString()??'';
      if(key.isEmpty)continue;
      final snippet=[if(authors.isNotEmpty)'Autor: $authors',if(year.isNotEmpty)'Erstveröffentlichung: $year',if(subjects.isNotEmpty)'Themen: $subjects'].join(' · ');
      final result=_apiResult(title:title,url:'https://openlibrary.org$key',snippet:snippet,
        profile:profile,provider:'Open Library',requestedTerm:requestedTerm);
      if(result!=null)found.add(result);
    }
    return found;
  }

  static Iterable<Map<String,dynamic>> _ddgTopics(dynamic value) sync* {
    if(value is! List)return;
    for(final item in value){
      if(item is! Map)continue;
      if(item['FirstURL'] is String && item['Text'] is String){
        yield Map<String,dynamic>.from(item);
      }else if(item['Topics'] is List){
        yield* _ddgTopics(item['Topics']);
      }
    }
  }

  static Future<List<Map<String,String>>> _searchDuckDuckGoInstant({
    required String requestedTerm,
    required ResearchProfile profile,
  }) async {
    final uri=Uri.https('api.duckduckgo.com','/',{
      'q':requestedTerm,'format':'json','no_html':'1',
      'no_redirect':'1','skip_disambig':'1',
    });
    final json=await _getJson(uri);
    final found=<Map<String,String>>[];
    final abstractText=json['AbstractText']?.toString()??'';
    final abstractUrl=json['AbstractURL']?.toString()??'';
    final heading=json['Heading']?.toString()??requestedTerm;
    if(abstractText.isNotEmpty&&abstractUrl.isNotEmpty){
      final result=_apiResult(title:heading,url:abstractUrl,snippet:abstractText,
        profile:profile,provider:'DuckDuckGo Instant Answer',requestedTerm:requestedTerm);
      if(result!=null)found.add(result);
    }
    for(final item in _ddgTopics(json['RelatedTopics'])){
      final result=_apiResult(title:item['Text']?.toString()??'',
        url:item['FirstURL']?.toString()??'',snippet:item['Text']?.toString()??'',
        profile:profile,provider:'DuckDuckGo Instant Answer',requestedTerm:requestedTerm);
      if(result!=null)found.add(result);
    }
    final instantResults=json['Results'];
    if(instantResults is List){
      for(final item in instantResults){
        if(item is! Map)continue;
        final result=_apiResult(title:item['Text']?.toString()??'',
          url:item['FirstURL']?.toString()??'',snippet:item['Text']?.toString()??'',
          profile:profile,provider:'DuckDuckGo Instant Answer',requestedTerm:requestedTerm);
        if(result!=null)found.add(result);
      }
    }
    return found;
  }

  static Future<List<Map<String,String>>> _safeProviderSearch(
    Future<List<Map<String,String>>> Function() search,
  ) async {
    try{return await search();}catch(_){return <Map<String,String>>[];}
  }

  static Future<List<Map<String,String>>> searchProfile({
    required String term,
    required ResearchProfile profile,
    String language='Deutsch',
    String? relevanceTerm,
  }) async {
    final requestedTerm=(relevanceTerm??term).trim();
    if(requestedTerm.isEmpty)return const [];
    final attempts=await Future.wait([
      _safeProviderSearch(()=>_searchWikipedia(requestedTerm:requestedTerm,languageCode:'de',profile:profile)),
      _safeProviderSearch(()=>_searchWikipedia(requestedTerm:requestedTerm,languageCode:'en',profile:profile)),
      _safeProviderSearch(()=>_searchOpenLibrary(requestedTerm:requestedTerm,profile:profile)),
      _safeProviderSearch(()=>_searchDuckDuckGoInstant(requestedTerm:requestedTerm,profile:profile)),
    ]);
    final found=<Map<String,String>>[];
    final seen=<String>{};
    for(final batch in attempts){
      for(final item in batch){
        final url=item['url']??'';
        if(url.isNotEmpty&&seen.add(url))found.add(item);
      }
    }
    found.sort((a,b){
      final score=(int.tryParse(b['relevance_score']??'')??0)
        .compareTo(int.tryParse(a['relevance_score']??'')??0);
      if(score!=0)return score;
      final preferredA=a['preferred_source']=='true';
      final preferredB=b['preferred_source']=='true';
      if(preferredA!=preferredB)return preferredA?-1:1;
      if(language=='Deutsch'){
        return _germanLanguageScore(b['title']??'',b['snippet']??'')
          .compareTo(_germanLanguageScore(a['title']??'',a['snippet']??''));
      }
      return 0;
    });
    return found.take(24).toList();
  }

  /// Uses public JSON APIs only; no provider HTML scraping or API keys.
  static Future<List<Map<String,String>>> search({
    required String topic,
    required String term,
    required String language,
  }) async {
    final requested=term.trim();
    if(requested.isEmpty)return const [];
    final profile=ResearchProfiles.suggest(topic,title:requested);
    final results=await searchProfile(
      term:requested,profile:profile,language:language,relevanceTerm:requested,
    );
    for(final result in results){
      result['profiles_searched']=profile.id;
      result['profiles_with_results']=profile.id;
      result['profile_failures']='';
    }
    return results;
  }

}
