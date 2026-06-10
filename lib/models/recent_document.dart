import 'document_handle.dart';

class RecentDocument {
  const RecentDocument({required this.handle, required this.lastOpenedAt});
  final DocumentHandle handle;
  final DateTime lastOpenedAt;
  Map<String, Object?> toJson() => {
    'handle': handle.toJson(),
    'lastOpenedAt': lastOpenedAt.toUtc().toIso8601String(),
  };
  factory RecentDocument.fromJson(Map<String, Object?> json) => RecentDocument(
    handle: DocumentHandle.fromJson(
      (json['handle'] as Map).cast<String, Object?>(),
    ),
    lastOpenedAt: DateTime.parse(json['lastOpenedAt']! as String),
  );
}
