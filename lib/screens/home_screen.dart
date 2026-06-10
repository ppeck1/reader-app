import 'package:flutter/material.dart';

import '../controllers/editor_controller.dart';
import 'editor_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final EditorController controller;

  Future<void> _openEditor(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditorScreen(controller: controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text('reader'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            onPressed: () async {
              final opened = await controller.openFromPicker();
              if (context.mounted && opened) {
                await _openEditor(context);
              }
            },
            icon: const Icon(Icons.folder_open),
            label: const Text('Open file'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await controller.newDocument();
              if (context.mounted) {
                await _openEditor(context);
              }
            },
            icon: const Icon(Icons.note_add_outlined),
            label: const Text('New file'),
          ),
          const SizedBox(height: 28),
          Text('Recent', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (controller.recents.isEmpty) const Text('No recent files yet.'),
          for (final recent in controller.recents)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.description_outlined),
              title: Text(recent.handle.displayName),
              subtitle: Text(recent.handle.platform),
              onTap: () async {
                await controller.openHandle(recent.handle);
                if (context.mounted && controller.phase != EditorPhase.error) {
                  await _openEditor(context);
                }
              },
            ),
          if (controller.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                controller.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    ),
  );
}
