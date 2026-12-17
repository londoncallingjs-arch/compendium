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

  static String _snippetFor(dynamic anchor, List<String> selectors) {
    dynamic node = anchor.parent;
    for (var depth = 0; depth < 4 && node != null; depth++) {
      for (final selector in selectors) {
        final candidate = node.querySelector(selector);
        final text = candidate?.text.trim() ?? '';
        if (text.isNotEmpty) return text;
      }
      node = node.parent;
    }
    return '';
  }

  static bool _isSearchResultHost(String host) {
    return host.isNotEmpty &&
        !host.contains('duckduckgo.com') &&
        !host.contains('startpage.com') &&
        !host.contains('google.com') &&
        !host.contains('bing.com');
  }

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

  static Future<List<Map<String, String>>> _searchStartpage({
    required String query,
    required ResearchProfile profile,
    required String language,
  }) async {
    final uri = Uri.https('www.startpage.com', '/sp/search', {'query': query});
    final response = await http.get(uri, headers: {
      'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml',
    }).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Startpage HTTP ${response.statusCode}');
    }
    final document = html_parser.parse(response.body);
    final found = <Map<String, String>>[];
    final anchors = document.querySelectorAll(
      'a.w-gl__result-title, a.result-link, a[data-testid="result-title-a"]',
    );
    for (final anchor in anchors) {
      final title = anchor.text.trim();
      final url = _resultUrl(anchor.attributes['href'] ?? '');
      final host = _host(url);
      if (title.isEmpty || url.isEmpty || !_isSearchResultHost(host) ||
          found.any((item) => item['url'] == url)) continue;
      final snippet = _snippetFor(anchor, [
        '.w-gl__description', '.result-description', '[data-testid="result-description"]',
        '.result-snippet', 'p',
      ]).replaceAll(title, '').trim();
      final combined = '$title $snippet';
      final flags = safetyFlags(profile, combined);
      final preferred = profile.preferredDomains.any((domain) => _isPreferredDomain(host, domain));
      found.add({
        'title': title,
        'url': url,
        'snippet': snippet.length > 700 ? '${snippet.substring(0, 700)}…' : snippet,
        'profile': profile.id,
        'profile_label': profile.label,
        'evidence_type': evidenceTypeFor(profile, host, combined),
        'confidence': preferred ? 'moderate' : 'limited',
        'safety_flags': flags.join(', '),
        'safety_review': flags.isEmpty ? 'needs_review' : 'safety_attention',
        'preferred_source': preferred ? 'true' : 'false',
        'host': host,
        'search_engine': 'Startpage',
      });
    }
    return found.take(10).toList();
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

  static Future<List<Map<String, String>>> _searchBing({
    required String query,
    required ResearchProfile profile,
    required String requestedTerm,
  }) async {
    final uri = Uri.https('www.bing.com', '/search', {'q': query});
    final response = await http.get(uri, headers: {
      'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml',
    }).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Bing HTTP \${response.statusCode}');
    }
    final document = html_parser.parse(response.body);
    final found = <Map<String, String>>[];
    for (final anchor in document.querySelectorAll('li.b_algo h2 a')) {
      final title = anchor.text.trim();
      final url = _resultUrl(anchor.attributes['href'] ?? '');
      final host = _host(url);
      if (title.isEmpty || url.isEmpty || !_isSearchResultHost(host)) continue;
      final snippet = _snippetFor(anchor, ['.b_caption p', '.b_snippet', 'p']).trim();
      final score = relevanceScore(requestedTerm, title, snippet);
      if (score == 0) continue;
      final combined = '$title $snippet';
      final flags = safetyFlags(profile, combined);
      final preferred = profile.preferredDomains.any((domain) => _isPreferredDomain(host, domain));
      found.add({
        'title': title,
        'url': url,
        'snippet': snippet.length > 700 ? '\${snippet.substring(0, 700)}…' : snippet,
        'profile': profile.id,
        'profile_label': profile.label,
        'evidence_type': evidenceTypeFor(profile, host, combined),
        'confidence': preferred ? 'moderate' : 'limited',
        'relevance_score': score.toString(),
        'safety_flags': flags.join(', '),
        'safety_review': flags.isEmpty ? 'needs_review' : 'safety_attention',
        'preferred_source': preferred ? 'true' : 'false',
        'host': host,
        'search_engine': 'Bing',
      });
    }
    return found;
  }

  static Future<List<Map<String, String>>> _safeProviderSearch(
    Future<List<Map<String, String>>> Function() search,
  ) async {
    try {
      return await search();
    } catch (_) {
      return <Map<String, String>>[];
    }
  }

  static Future<List<Map<String, String>>> searchProfile({
    required String term,
    required ResearchProfile profile,
    String language = 'Deutsch',
    String? relevanceTerm,
  }) async {
    final query = _queryFor(profile, term, language);
    final requestedTerm = (relevanceTerm ?? term).trim();
    final headers = {
      'User-Agent': 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml',
    };
    final attempts = await Future.wait([
      _safeProviderSearch(() async {
        final uri = Uri.https('html.duckduckgo.com', '/html/', {
          'q': query,
          'kl': language == 'Deutsch' ? 'de-de' : 'us-en',
        });
        final response = await http.get(uri, headers: headers)
            .timeout(const Duration(seconds: 20));
        if (response.statusCode != 200) throw Exception('DuckDuckGo HTTP \${response.statusCode}');
        final document = html_parser.parse(response.body);
        final results = <Map<String, String>>[];
        for (final anchor in document.querySelectorAll('a.result__a, a[data-testid="result-title-a"]')) {
          final title = anchor.text.trim();
          final url = _resultUrl(anchor.attributes['href'] ?? '');
          final snippet = _snippetFor(anchor, [
            '.result__snippet', '[data-testid="result-snippet"]', '.result__body',
          ]).trim();
          final host = _host(url);
          if (title.isEmpty || url.isEmpty || !_isSearchResultHost(host)) continue;
          final score = relevanceScore(requestedTerm, title, snippet);
          if (score == 0) continue;
          final combined = '$title $snippet';
          final flags = safetyFlags(profile, combined);
          final preferred = profile.preferredDomains.any((domain) => _isPreferredDomain(host, domain));
          results.add({
            'title': title, 'url': url, 'snippet': snippet,
            'profile': profile.id, 'profile_label': profile.label,
            'evidence_type': evidenceTypeFor(profile, host, combined),
            'confidence': preferred ? 'moderate' : 'limited',
            'relevance_score': score.toString(),
            'safety_flags': flags.join(', '),
            'safety_review': flags.isEmpty ? 'needs_review' : 'safety_attention',
            'preferred_source': preferred ? 'true' : 'false',
            'host': host, 'search_engine': 'DuckDuckGo',
          });
        }
        return results;
      }),
      _safeProviderSearch(() async => (await _searchStartpage(
        query: query, profile: profile, language: language,
      )).where((item) => relevanceScore(
        requestedTerm, item['title'] ?? '', item['snippet'] ?? '',
      ) > 0).toList()),
      _safeProviderSearch(() => _searchBing(
        query: query, profile: profile, requestedTerm: requestedTerm,
      )),
    ]);
    final found = <Map<String, String>>[];
    final seen = <String>{};
    for (final batch in attempts) {
      for (final item in batch) {
        final url = item['url'] ?? '';
        if (url.isNotEmpty && seen.add(url)) {
          item['relevance_score'] ??= relevanceScore(
            requestedTerm, item['title'] ?? '', item['snippet'] ?? '',
          ).toString();
          found.add(item);
        }
      }
    }
    if (found.isEmpty) {
      throw Exception('Keine ausreichend passenden Treffer für „$requestedTerm“ gefunden. Die Suche wurde über mehrere unabhängige Suchanbieter ausgeführt; bitte den Suchbegriff präzisieren oder später erneut versuchen.');
    }
    found.sort((a, b) {
      final preferredA = a['preferred_source'] == 'true';
      final preferredB = b['preferred_source'] == 'true';
      if (preferredA != preferredB) return preferredA ? -1 : 1;
      final score = (int.tryParse(b['relevance_score'] ?? '') ?? 0)
          .compareTo(int.tryParse(a['relevance_score'] ?? '') ?? 0);
      if (score != 0) return score;
      if (language == 'Deutsch') {
        return _germanLanguageScore(b['title'] ?? '', b['snippet'] ?? '')
            .compareTo(_germanLanguageScore(a['title'] ?? '', a['snippet'] ?? ''));
      }
      return 0;
    });
    return found.take(12).toList();
  }

  /// Broad search across all relevant knowledge domains, not one selected profile.
  static Future<List<Map<String, String>>> search({
    required String topic,
    required String term,
    required String language,
  }) async {
    if (term.trim().isEmpty) return const [];
    final profiles = ResearchProfiles.all;
    final searchTerm = [topic.trim(), term.trim()].where((part) => part.isNotEmpty).join(' ');
    final profileFailures = <String>[];
    final batches = await Future.wait(profiles.map((profile) async {
      try {
        return await searchProfile(term: searchTerm, profile: profile, language: language, relevanceTerm: term);
      } catch (error) {
        profileFailures.add('${profile.id}: $error');
        return <Map<String, String>>[];
      }
    }));
    final merged = <Map<String, String>>[];
    final seen = <String>{};
    for (final batch in batches) {
      for (final result in batch) {
        final url = result['url'] ?? '';
        if (url.isNotEmpty && seen.add(url)) merged.add(result);
      }
    }
    merged.sort((a, b) {
      final ap = a['preferred_source'] == 'true';
      final bp = b['preferred_source'] == 'true';
      if (ap != bp) return ap ? -1 : 1;
      return 0;
    });
    if (merged.isEmpty) {
      throw Exception('Die Websuche ist aktuell über die verfügbaren Suchanbieter nicht erreichbar. Deine lokale Bibliothek und das Compendium-Archiv wurden trotzdem durchsucht.');
    }
    // Interleave profiles so the first few domains cannot crowd out later ones.
    final byProfile = <String, List<Map<String, String>>>{};
    for (final result in merged) {
      final profileId = result['profile'] ?? 'unknown';
      byProfile.putIfAbsent(profileId, () => <Map<String, String>>[]).add(result);
    }
    final results = <Map<String, String>>[];
    final profileLists = byProfile.values.toList();
    var index = 0;
    while (results.length < 60 && profileLists.any((items) => index < items.length)) {
      for (final items in profileLists) {
        if (index < items.length && results.length < 60) results.add(items[index]);
      }
      index++;
    }
    final covered = results.map((item) => item['profile']).whereType<String>().toSet();
    for (final result in results) {
      result['profiles_searched'] = profiles.map((profile) => profile.id).join(',');
      result['profiles_with_results'] = covered.join(',');
      result['profile_failures'] = profileFailures.join(' | ');
    }
    return results;
  }
}
