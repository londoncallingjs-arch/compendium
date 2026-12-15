import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;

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

  static String _resultUrl(String href) {
    if (href.startsWith('//')) href = 'https:$href';
    final parsed = Uri.tryParse(href);
    if (parsed == null) return '';
    final value = parsed.queryParameters['uddg'] ?? href;
    final uri = Uri.tryParse(value);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty ? uri.toString() : '';
  }

  static String _host(String url) => Uri.tryParse(url)?.host.toLowerCase() ?? '';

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
    final germanSites = german
        ? '(site:.de OR site:.at OR site:.ch OR site:deutschlandfunk.de OR site:wissenschaft.de)'
        : '';
    final languageHint = german
        ? 'deutsch OR deutschsprachig -English'
        : 'English';
    return '${term.trim()} $profileTerms $safety $languageHint $germanSites';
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
    if (profile.id == 'folklore_symbolism') return 'historical';
    if (host.contains('pubmed') || host.contains('ema.europa') ||
        host.contains('echa.europa') || host.contains('who.int') ||
        host.contains('umweltbundesamt')) return 'scientific';
    if (host.contains('cites.org') || host.contains('bfn.de') ||
        host.contains('iucnredlist')) return 'historical';
    if (text.toLowerCase().contains('traditional') ||
        text.toLowerCase().contains('tradition') ||
        text.toLowerCase().contains('folklore')) return 'traditional';
    return 'unclassified';
  }

  static Future<List<Map<String,String>>> _fallbackEncyclopediaSearch({
    required String term,
    required ResearchProfile profile,
    required String language,
  }) async {
    if(term.trim().isEmpty)return const [];
    final languages=language=='Deutsch'?<String>['de','en']:<String>['en','de'];
    final results=<Map<String,String>>[];
    for(final lang in languages){
      final uri=Uri.https('$lang.wikipedia.org','/w/api.php',{
        'action':'query','format':'json','generator':'search',
        'gsrsearch':term.trim(),'gsrnamespace':'0','gsrlimit':'8',
        'prop':'extracts|info','exintro':'1','explaintext':'1',
        'inprop':'url','origin':'*',
      });
      try{
        final response=await http.get(uri,headers:{'User-Agent':'CompendiumArchive/1.0 (educational reference app)'})
          .timeout(const Duration(seconds:12));
        if(response.statusCode!=200)continue;
        final json=jsonDecode(response.body) as Map<String,dynamic>;
        final pages=(json['query']?['pages'] as Map<String,dynamic>?)?.values??const [];
        for(final raw in pages){
          final page=raw as Map<String,dynamic>;
          final title=(page['title']??'').toString();
          final extract=(page['extract']??'').toString();
          final url=(page['fullurl']??'').toString();
          if(title.isEmpty||url.isEmpty||extract.isEmpty)continue;
          if(results.any((item)=>item['url']==url))continue;
          results.add({
            'title':title,
            'url':url,
            'snippet':extract.length>900?'${extract.substring(0,900)}…':extract,
            'host':'$lang.wikipedia.org',
            'profile':profile.id,
            'profile_label':'${profile.label} · Enzyklopädie-Fallback',
            'evidence_type':'unclassified',
            'confidence':'limited',
            'safety_flags':'',
            'safety_review':'needs_review',
            'source_note':'Wikipedia-Fallback, keine Fachquelle; Angaben anhand der verlinkten Originalquellen prüfen.',
          });
        }
        if(results.length>=8)break;
      }catch(_){continue;}
    }
    return results.take(8).toList();
  }

  static Future<List<Map<String, String>>> searchProfile({
    required String term,
    required ResearchProfile profile,
    String language = 'Deutsch',
  }) async {
    final query = _queryFor(profile, term, language);
    final uri = Uri.https('html.duckduckgo.com', '/html/', {'q': query, if(language == 'Deutsch') 'kl':'de-de' else 'kl':'us-en'});
    final response = await http.get(uri, headers: {
      'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml',
    }).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      final fallback=await _fallbackEncyclopediaSearch(term:term,profile:profile,language:language);
      if(fallback.isNotEmpty)return fallback;
      throw Exception('Die Websuche ist vorübergehend nicht erreichbar (HTTP ${response.statusCode}). Die lokale Suche im Compendium-Archiv funktioniert unabhängig davon.');
    }
    final document = html_parser.parse(response.body);
    final found = <Map<String, String>>[];
    for (final anchor in document.querySelectorAll('a.result__a')) {
      final title = anchor.text.trim();
      final url = _resultUrl(anchor.attributes['href'] ?? '');
      final container = anchor.parent?.parent;
      final snippet = (container?.querySelector('.result__snippet')?.text ?? '').trim();
      if (title.isEmpty || url.isEmpty || found.any((item) => item['url'] == url)) continue;
      final host = _host(url);
      final combined = '$title $snippet';
      final flags = safetyFlags(profile, combined);
      if (term.trim().isNotEmpty) {
        String normalize(String value) => value.toLowerCase()
          .replaceAll('ä','ae').replaceAll('ö','oe').replaceAll('ü','ue')
          .replaceAll('ß','ss').replaceAll(RegExp(r'[^a-z0-9 ]'),' ')
          .replaceAll(RegExp(r'\s+'),' ').trim();
        const ignored = {'und','oder','mit','für','von','der','die','das','ein','eine','einer','eines','zum','zur','bei','aus','the','and','with','for'};
        final words = normalize(term).split(' ')
          .where((word) => word.length >= 6 && !ignored.contains(word)).toSet();
        final searchable = normalize(combined);
        if (words.isNotEmpty && !words.any((word) => searchable.contains(word))) continue;
      }
      final preferred = profile.preferredDomains.any((domain) => host.endsWith(domain));
      if(language == 'Deutsch') {
        final score=_germanLanguageScore(title,snippet);
        final germanDomain=['.de','.at','.ch'].any((suffix)=>host.endsWith(suffix));
        if(score<=-1 || (score==0 && !germanDomain)) continue;
      }
      found.add({
        'title': title, 'url': url, 'snippet': snippet,
        'profile': profile.id, 'profile_label': profile.label,
        'evidence_type': evidenceTypeFor(profile, host, combined),
        'confidence': preferred ? 'moderate' : 'limited',
        'safety_flags': flags.join(', '),
        'safety_review': flags.isEmpty ? 'needs_review' : 'safety_attention',
        'preferred_source': preferred ? 'true' : 'false',
        'host': host,
      });
    }
    // Preferred domain results appear first without hiding less-established sources.
    found.sort((a, b) {
      if(language == 'Deutsch') {
        final aScore=_germanLanguageScore(a['title']??'',a['snippet']??'');
        final bScore=_germanLanguageScore(b['title']??'',b['snippet']??'');
        final languageOrder=bScore.compareTo(aScore);
        if(languageOrder!=0)return languageOrder;
        final aGerman=['.de','.at','.ch'].any((suffix)=>(a['host']??'').endsWith(suffix));
        final bGerman=['.de','.at','.ch'].any((suffix)=>(b['host']??'').endsWith(suffix));
        if(aGerman!=bGerman)return aGerman?-1:1;
      }
      return (b['preferred_source']=='true'?1:0).compareTo(a['preferred_source']=='true'?1:0);
    });
    return found.take(12).toList();
  }

  /// Backwards-compatible search used by the general online research page.
  static Future<List<Map<String, String>>> search({
    required String topic,
    required String term,
    required String language,
  }) async {
    final profile = ResearchProfiles.suggest(topic, title: term);
    return searchProfile(term: term, profile: profile, language: language);
  }
}
