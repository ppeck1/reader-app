import 'package:flutter/services.dart';

import '../models/document_handle.dart';
import 'document_io.dart';

class MobileDocumentIo implements DocumentIo {
  MobileDocumentIo({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('reader/document_io');

  final MethodChannel _channel;

  @override
  Future<DocumentHandle?> openDocument() async {
    final raw = await _channel.invokeMapMethod<Object?, Object?>(
      'openDocument',
    );
    return raw == null ? null : _parseHandle(raw);
  }

  @override
  Future<DocumentHandle?> createDocument({
    required String suggestedName,
    String initialText = '',
  }) async {
    final raw = await _channel.invokeMapMethod<Object?, Object?>(
      'createDocument',
      {'suggestedName': suggestedName, 'initialText': initialText},
    );
    return raw == null ? null : _parseHandle(raw);
  }

  @override
  Future<String> readText(DocumentHandle handle) async {
    final text = await _channel.invokeMethod<String>('readText', {
      'token': handle.token,
    });
    if (text == null) {
      throw const DocumentIoException(
        'Native document reader returned no text.',
      );
    }
    return text;
  }

  @override
  Future<void> writeText(DocumentHandle handle, String text) => _channel
      .invokeMethod<void>('writeText', {'token': handle.token, 'text': text});

  @override
  Future<DocumentHandle?> saveAs({
    required String suggestedName,
    required String text,
  }) => createDocument(suggestedName: suggestedName, initialText: text);

  DocumentHandle _parseHandle(Map<Object?, Object?> raw) => DocumentHandle(
    token: raw['token']! as String,
    displayName: raw['displayName']! as String,
    canWrite: raw['canWrite']! as bool,
    platform: raw['platform']! as String,
  );
}
