enum ReaderTheme { system, light, dark }

class EditorSettings {
  const EditorSettings({
    this.theme = ReaderTheme.system,
    this.wordWrap = true,
    this.fontSize = 16,
  });
  final ReaderTheme theme;
  final bool wordWrap;
  final double fontSize;
  EditorSettings copyWith({
    ReaderTheme? theme,
    bool? wordWrap,
    double? fontSize,
  }) => EditorSettings(
    theme: theme ?? this.theme,
    wordWrap: wordWrap ?? this.wordWrap,
    fontSize: fontSize ?? this.fontSize,
  );
}
