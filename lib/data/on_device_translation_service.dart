import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class OnDeviceTranslationService {
  OnDeviceTranslationService._();
  static final instance = OnDeviceTranslationService._();

  final OnDeviceTranslatorModelManager _models = OnDeviceTranslatorModelManager();

  Future<bool> modelsReady() async {
    final english = await _models.isModelDownloaded(TranslateLanguage.english.bcpCode);
    final german = await _models.isModelDownloaded(TranslateLanguage.german.bcpCode);
    return english && german;
  }

  Future<void> downloadModels() async {
    for (final language in [TranslateLanguage.english, TranslateLanguage.german]) {
      final ready = await _models.isModelDownloaded(language.bcpCode);
      if (!ready) {
        final downloaded = await _models.downloadModel(
          language.bcpCode,
          isWifiRequired: true,
        );
        if (!downloaded) {
          throw StateError('Das Sprachmodell für ${language.bcpCode} konnte nicht heruntergeladen werden. Bitte WLAN und freien Speicher prüfen.');
        }
      }
    }
  }

  Future<String> translateEnglishToGerman(String source) async {
    if (source.trim().isEmpty) return '';
    final translator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.german,
    );
    try {
      return await translator.translateText(source);
    } finally {
      await translator.close();
    }
  }
}
