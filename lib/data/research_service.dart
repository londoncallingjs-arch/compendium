import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;

/// Performs the external web search and normalizes result URLs.
class ResearchService {
  ResearchService._();

  static String _resultUrl(String href) {
    if (href.startsWith('//')) href = 'https:$href';
    final parsed = Uri.tryParse(href);
    if (parsed == null) return '';
    final value = parsed.queryParameters['uddg'] ?? href;
    final uri = Uri.tryParse(value);
    return uri != null &&
            (uri.scheme == 'http' || uri.scheme == 'https') &&
            uri.host.isNotEmpty
        ? uri.toString()
        : '';
  }

  static Future<List<Map<String, String>>> search({
    required String topic,
    required String term,
    required String language,
  }) async {
    final lang = language == 'Deutsch' ? 'German' : 'English';
    final fullQuery = '$topic $term witchcraft folklore magical practice $lang';
    final uri = Uri.https('html.duckduckgo.com', '/html/', {'q': fullQuery});
    final response = await http.get(uri, headers: {
      'User-Agent':
          'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/124.0 Mobile Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml',
    }).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Suchdienst antwortet mit HTTP ${response.statusCode}.');
    }

    final document = html_parser.parse(response.body);
    final found = <Map<String, String>>[];
    for (final anchor in document.querySelectorAll('a.result__a')) {
      final title = anchor.text.trim();
      final href = _resultUrl(anchor.attributes['href'] ?? '');
      final container = anchor.parent?.parent;
      final snippet =
          (container?.querySelector('.result__snippet')?.text ?? '').trim();
      if (title.isNotEmpty &&
          href.isNotEmpty &&
          !found.any((entry) => entry['url'] == href)) {
        found.add({'title': title, 'url': href, 'snippet': snippet});
      }
    }
    return found;
  }
}
