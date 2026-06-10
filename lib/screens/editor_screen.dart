import 'package:flutter/material.dart';

import '../controllers/editor_controller.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.controller});

  final EditorController controller;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final TextEditingController textController;
  final searchController = TextEditingController();

  int activeMatch = 0;
  List<int> matches = [];
  bool _canPop = false;

  @override
  void initState() {
    super.initState();
    textController = TextEditingController(text: widget.controller.text);
    widget.controller.addListener(_sync);
  }

  void _sync() {
    if (textController.text != widget.controller.text) {
      textController.text = widget.controller.text;
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    textController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<bool> _confirm() async {
    if (!widget.controller.isDirty) {
      return true;
    }

    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Save changes to ${widget.controller.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: const Text('Discard'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'save'),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (action == 'discard') {
      await widget.controller.discardDraft();
      return true;
    }
    if (action == 'save') {
      return widget.controller.save();
    }
    return false;
  }

  void _runSearch(String query) {
    matches = findOffsets(textController.text, query);
    activeMatch = 0;
    if (matches.isNotEmpty) {
      final offset = matches.first;
      textController.selection = TextSelection(
        baseOffset: offset,
        extentOffset: offset + query.length,
      );
    }
    setState(() {});
  }

  void _showSearch() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 12,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: searchController,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Search',
                  helperText: matches.isEmpty
                      ? ''
                      : '${activeMatch + 1} / ${matches.length}',
                ),
                onChanged: _runSearch,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _canPop,
    onPopInvokedWithResult: (didPop, result) async {
      if (didPop) {
        return;
      }
      if (await _confirm() && context.mounted) {
        setState(() => _canPop = true);
        Navigator.pop(context);
      }
    },
    child: Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.controller.title}${widget.controller.isDirty ? ' *' : ''}',
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: _showSearch),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'save') {
                await widget.controller.save();
              }
              if (value == 'saveAs') {
                await widget.controller.saveAs();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'save', child: Text('Save')),
              PopupMenuItem(value: 'saveAs', child: Text('Save As')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.controller.phase == EditorPhase.saving ||
              widget.controller.phase == EditorPhase.loading)
            const LinearProgressIndicator(),
          Expanded(
            child: TextField(
              controller: textController,
              expands: true,
              maxLines: null,
              minLines: null,
              keyboardType: TextInputType.multiline,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(16),
              ),
              onChanged: widget.controller.updateText,
            ),
          ),
          Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text('UTF-8    ${widget.controller.phase.name}'),
          ),
        ],
      ),
    ),
  );
}
