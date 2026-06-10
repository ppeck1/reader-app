import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/editor_settings.dart';
import '../models/recent_document.dart';

class PreferencesStore {
  static const _theme = 'reader.settings.theme',
      _wrap = 'reader.settings.wordWrap',
      _font = 'reader.settings.fontSize',
      _recents = 'reader.recents.v1';
  Future<EditorSettings> loadSettings() async {
    final p = await SharedPreferences.getInstance();
    return EditorSettings(
      theme: ReaderTheme.values.firstWhere(
        (e) => e.name == (p.getString(_theme) ?? 'system'),
        orElse: () => ReaderTheme.system,
      ),
      wordWrap: p.getBool(_wrap) ?? true,
      fontSize: p.getDouble(_font) ?? 16,
    );
  }

  Future<void> saveSettings(EditorSettings s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_theme, s.theme.name);
    await p.setBool(_wrap, s.wordWrap);
    await p.setDouble(_font, s.fontSize);
  }

  Future<List<RecentDocument>> loadRecents() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_recents);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => RecentDocument.fromJson((e as Map).cast<String, Object?>()))
        .toList();
  }

  Future<void> saveRecents(List<RecentDocument> v) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
      _recents,
      jsonEncode(v.take(20).map((e) => e.toJson()).toList()),
    );
  }
}
