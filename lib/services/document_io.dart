import '../models/document_handle.dart';

abstract interface class DocumentIo {
  Future<DocumentHandle?> openDocument();
  Future<DocumentHandle?> createDocument({
    required String suggestedName,
    String initialText = '',
  });
  Future<String> readText(DocumentHandle handle);
  Future<void> writeText(DocumentHandle handle, String text);
  Future<DocumentHandle?> saveAs({
    required String suggestedName,
    required String text,
  });
}

class DocumentIoException implements Exception {
  const DocumentIoException(this.message);
  final String message;
  @override
  String toString() => message;
}
