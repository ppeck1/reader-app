class DocumentHandle {
  const DocumentHandle({
    required this.token,
    required this.displayName,
    required this.canWrite,
    required this.platform,
  });
  final String token;
  final String displayName;
  final bool canWrite;
  final String platform;
  Map<String, Object?> toJson() => {
    'token': token,
    'displayName': displayName,
    'canWrite': canWrite,
    'platform': platform,
  };
  factory DocumentHandle.fromJson(Map<String, Object?> json) => DocumentHandle(
    token: json['token']! as String,
    displayName: json['displayName']! as String,
    canWrite: json['canWrite']! as bool,
    platform: json['platform']! as String,
  );
}
