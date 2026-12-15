import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class DeepLTranslationService {
  DeepLTranslationService._();
  static final instance = DeepLTranslationService._();
  static const _storage = FlutterSecureStorage();
  static const _keyName = 'deepl_api_key';

  Future<bool> isConfigured() async => (await _storage.read(key: _keyName))?.trim().isNotEmpty ?? false;
  Future<void> saveApiKey(String key) async {
    final value = key.trim();
    if (value.isEmpty) {
      await _storage.delete(key: _keyName);
    } else {
      await _storage.write(key: _keyName, value: value);
    }
  }

  Future<String> translateEnglishToGerman(String source) async {
    final results = await translateEnglishToGermanBatch([source]);
    return results.first;
  }

  Future<List<String>> translateEnglishToGermanBatch(List<String> sources) async {
    final key = (await _storage.read(key: _keyName))?.trim() ?? '';
    if (key.isEmpty) throw StateError('Bitte hinterlege zuerst deinen DeepL-API-Schlüssel.');
    if (sources.isEmpty) return [];
    if (sources.length > 50) throw ArgumentError('Pro Anfrage sind höchstens 50 Textabschnitte erlaubt.');
    final response = await http.post(
      Uri.parse('https://api-free.deepl.com/v2/translate'),
      headers: {
        'Authorization': 'DeepL-Auth-Key $key',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'text': sources,
        'source_lang': 'EN',
        'target_lang': 'DE',
        'formality': 'prefer_less',
        'preserve_formatting': true,
      }),
    ).timeout(const Duration(seconds: 60));
    if (response.statusCode == 403 || response.statusCode == 401) {
      throw StateError('DeepL hat den API-Schlüssel abgelehnt. Bitte prüfe ihn in den Übersetzungseinstellungen.');
    }
    if (response.statusCode == 456) {
      throw StateError('Das kostenlose DeepL-Zeichenkontingent ist aufgebraucht. Es wurde kein kostenpflichtiger Tarif aktiviert.');
    }
    if (response.statusCode == 429) {
      throw StateError('DeepL begrenzt gerade die Anfragen. Bitte versuche es später erneut.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('DeepL-Fehler (HTTP ${response.statusCode}). Bitte später erneut versuchen.');
    }
    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final translations = decoded['translations'] as List<dynamic>?;
    if (translations == null || translations.length != sources.length) {
      throw StateError('DeepL hat nicht alle Textabschnitte übersetzt.');
    }
    return translations.map((item) {
      final translated = (item as Map<String, dynamic>)['text']?.toString() ?? '';
      if (translated.isEmpty) throw StateError('Eine Teilübersetzung war leer.');
      return translated;
    }).toList();
  }
}
