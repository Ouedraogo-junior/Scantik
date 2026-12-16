import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/data/local/app_database.dart';
import 'package:scantik/data/local/database_provider.dart';

/// Demande un nouveau nom à l'utilisateur, puis renomme le document.
Future<void> renameDocument(
  BuildContext context,
  WidgetRef ref,
  ScanDocument doc,
) async {
  final repository = ref.read(documentRepositoryProvider);
  final newName = await showDialog<String>(
    context: context,
    builder: (context) => _RenameDialog(initialName: doc.name),
  );
  if (newName == null) return;
  await repository.rename(doc.id, newName);
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    // Le nom est présélectionné : on peut le remplacer directement.
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initialName.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.renameDialogTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(labelText: l10n.documentNameLabel),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}