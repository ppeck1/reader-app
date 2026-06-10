import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/document_handle.dart';
import '../models/recent_document.dart';
import '../services/document_io.dart';
import '../services/preferences_store.dart';
import '../services/recovery_store.dart';

enum EditorPhase { empty, loading, clean, dirty, saving, error }

class EditorController extends ChangeNotifier {
  EditorController({
    required DocumentIo documentIo,
    required RecoveryStore recoveryStore,
    required PreferencesStore preferencesStore,
  }) : _documentIo = documentIo,
       _recoveryStore = recoveryStore,
       _preferencesStore = preferencesStore;
  final DocumentIo _documentIo;
  final RecoveryStore _recoveryStore;
  final PreferencesStore _preferencesStore;
  DocumentHandle? handle;
  String text = '';
  String _baseline = '';
  EditorPhase phase = EditorPhase.empty;
  String? errorMessage;
  Timer? _recoveryDebounce;
  List<RecentDocument> recents = [];
  bool get isDirty => text != _baseline;
  String get title => handle?.displayName ?? 'untitled.txt';
  Future<void> initialize() async {
    recents = await _preferencesStore.loadRecents();
    final draft = await _recoveryStore.read();
    if (draft != null) {
      text = (draft['text'] as String?) ?? '';
      _baseline = '';
      phase = EditorPhase.dirty;
    }
    notifyListeners();
  }

  Future<bool> openFromPicker() async {
    final next = await _documentIo.openDocument();
    if (next == null) return false;
    await openHandle(next);
    return phase != EditorPhase.error;
  }

  Future<void> openHandle(DocumentHandle next) async {
    phase = EditorPhase.loading;
    errorMessage = null;
    notifyListeners();
    try {
      final value = await _documentIo.readText(next);
      handle = next;
      text = value;
      _baseline = value;
      phase = EditorPhase.clean;
      await _recoveryStore.clear();
      await _touchRecent(next);
    } catch (e) {
      phase = EditorPhase.error;
      errorMessage = e.toString();
    }
    notifyListeners();
  }

  void updateText(String value) {
    text = value;
    phase = isDirty ? EditorPhase.dirty : EditorPhase.clean;
    _scheduleRecovery();
    notifyListeners();
  }

  Future<bool> save() async {
    final current = handle;
    if (current == null) return saveAs();
    phase = EditorPhase.saving;
    notifyListeners();
    try {
      await _documentIo.writeText(current, text);
      _baseline = text;
      phase = EditorPhase.clean;
      await _recoveryStore.clear();
      await _touchRecent(current);
      notifyListeners();
      return true;
    } catch (e) {
      phase = EditorPhase.error;
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> saveAs() async {
    phase = EditorPhase.saving;
    notifyListeners();
    try {
      final next = await _documentIo.saveAs(suggestedName: title, text: text);
      if (next == null) {
        phase = isDirty ? EditorPhase.dirty : EditorPhase.clean;
        notifyListeners();
        return false;
      }
      handle = next;
      _baseline = text;
      phase = EditorPhase.clean;
      await _recoveryStore.clear();
      await _touchRecent(next);
      notifyListeners();
      return true;
    } catch (e) {
      phase = EditorPhase.error;
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> newDocument() async {
    handle = null;
    text = '';
    _baseline = '';
    phase = EditorPhase.clean;
    errorMessage = null;
    await _recoveryStore.clear();
    notifyListeners();
  }

  Future<void> discardDraft() async {
    _baseline = text;
    phase = EditorPhase.clean;
    await _recoveryStore.clear();
    notifyListeners();
  }

  void _scheduleRecovery() {
    _recoveryDebounce?.cancel();
    if (!isDirty) {
      _recoveryStore.clear();
      return;
    }
    _recoveryDebounce = Timer(const Duration(milliseconds: 1500), () {
      _recoveryStore.write(
        displayName: title,
        documentToken: handle?.token,
        text: text,
      );
    });
  }

  Future<void> _touchRecent(DocumentHandle h) async {
    recents = [
      RecentDocument(handle: h, lastOpenedAt: DateTime.now().toUtc()),
      ...recents.where((r) => r.handle.token != h.token),
    ].take(20).toList();
    await _preferencesStore.saveRecents(recents);
  }

  @override
  void dispose() {
    _recoveryDebounce?.cancel();
    super.dispose();
  }
}

List<int> findOffsets(String text, String query) {
  if (query.isEmpty) return const [];
  final h = text.toLowerCase(), n = query.toLowerCase();
  final o = <int>[];
  var s = 0;
  while (true) {
    final i = h.indexOf(n, s);
    if (i < 0) break;
    o.add(i);
    s = i + n.length;
  }
  return o;
}
