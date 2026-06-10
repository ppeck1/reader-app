import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: const Padding(
      padding: EdgeInsets.all(20),
      child: Text(
        'reader is local-only. No ads, analytics, accounts, cloud sync, network permission, or broad storage permission.',
      ),
    ),
  );
}
