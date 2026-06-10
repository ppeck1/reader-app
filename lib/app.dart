import 'package:flutter/material.dart';
import 'controllers/editor_controller.dart';
import 'screens/home_screen.dart';
import 'services/mobile_document_io.dart';
import 'services/preferences_store.dart';
import 'services/recovery_store.dart';

class ReaderApp extends StatefulWidget {
  const ReaderApp({super.key});
  @override
  State<ReaderApp> createState() => _ReaderAppState();
}

class _ReaderAppState extends State<ReaderApp> {
  late final EditorController controller;
  @override
  void initState() {
    super.initState();
    controller = EditorController(
      documentIo: MobileDocumentIo(),
      recoveryStore: RecoveryStore(),
      preferencesStore: PreferencesStore(),
    )..initialize();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'reader',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
      useMaterial3: true,
    ),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blueGrey,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    ),
    home: HomeScreen(controller: controller),
  );
}
