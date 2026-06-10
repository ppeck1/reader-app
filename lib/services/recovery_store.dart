import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class RecoveryStore {
  Future<File> _file() async => File(
    '${(await getApplicationSupportDirectory()).path}/reader_recovery_v1.json',
  );
  Future<void> write({
    required String displayName,
    required String? documentToken,
    required String text,
  }) async {
    final f = await _file();
    await f.writeAsString(
      jsonEncode({
        'version': 1,
        'savedAt': DateTime.now().toUtc().toIso8601String(),
        'displayName': displayName,
        'documentToken': documentToken,
        'text': text,
      }),
      flush: true,
    );
  }

  Future<Map<String, Object?>?> read() async {
    final f = await _file();
    if (!await f.exists()) return null;
    return (jsonDecode(await f.readAsString()) as Map).cast<String, Object?>();
  }

  Future<void> clear() async {
    final f = await _file();
    if (await f.exists()) await f.delete();
  }
}
