import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'settings_provider.g.dart';

@riverpod
class Settings extends _$Settings {
  @override
  FutureOr<Map<String, String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'apiKey': prefs.getString('apiKey') ?? '',
      'language': prefs.getString('language') ?? 'zh',
      'model': prefs.getString('model') ?? 'whisper-1',
    };
  }

  Future<void> setApiKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('apiKey', key);
    state = AsyncData({...state.value!, 'apiKey': key});
  }

  Future<void> setLanguage(String lang) async {
     final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    state = AsyncData({...state.value!, 'language': lang});
  }
}
