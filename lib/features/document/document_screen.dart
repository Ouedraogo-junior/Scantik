import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/data/local/app_database.dart';
import 'package:scantik/data/local/database_provider.dart';
import 'package:scantik/features/document/page_viewer_screen.dart';
import 'package:scantik/domain/services/scan_service.dart';
import 'package:scantik/features/document/export_flow.dart';
import 'package:scantik/features/document/rename_dialog.dart';

class DocumentScreen extends ConsumerWidget {
  const DocumentScreen({super.key, required this.documentId});

  final int documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final document = ref.watch(documentProvider(documentId));
    final pages = ref.watch(pagesProvider(documentId));
    final repository = ref.read(documentRepositoryProvider);

    return document.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('$error')),
      ),
      data: (doc) {
        if (doc == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.documentNotFound)),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(doc.name),
            actions: [
              IconButton(
                tooltip: l10n.exportAction,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                onPressed: (pages.value ?? const <ScanPage>[]).isEmpty
                    ? null
                    : () => exportDocumentAsPdf(context, ref, doc),
              ),
              IconButton(
                tooltip: l10n.renameAction,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => renameDocument(context, ref, doc),
              ),
            ],
          ),
          floatingActionButton: (pages.value ?? const <ScanPage>[]).isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _addPages(context, ref),
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(l10n.addPagesAction),
                ),
          body: pages.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Center(child: Text('$error')),
            data: (list) => ReorderableListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 88),
              buildDefaultDragHandles: false,
              itemCount: list.length,
              onReorder: (oldIndex, newIndex) {
                // Flutter donne un indice d'arrivée décalé quand on descend.
                if (newIndex > oldIndex) newIndex -= 1;
                repository.reorderPages(documentId, oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final page = list[index];
                return _PageRow(
                  key: ValueKey(page.id),
                  index: index,
                  page: page,
                  onOpen: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PageViewerScreen(
                        documentId: documentId,
                        initialIndex: index,
                      ),
                    ),
                  ),
                  onDelete: () =>
                      _deletePage(context, ref, page, index, list.length),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _addPages(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final repository = ref.read(documentRepositoryProvider);
    final scanService = ref.read(scanServiceProvider);
    final messenger = ScaffoldMessenger.of(context);

    final List<String> images;
    try {
      images = await scanService.scan();
    } catch (error, stackTrace) {
      debugPrint('Scan : $error\n$stackTrace');
      messenger.showSnackBar(SnackBar(content: Text(l10n.scanFailed)));
      return;
    }
    if (images.isEmpty) return; // Scan annulé : rien à faire.

    try {
      await repository.addPages(documentId, images);
    } catch (error, stackTrace) {
      debugPrint('Ajout de pages : $error\n$stackTrace');
      messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }

  // Future<void> _rename(
  //   BuildContext context,
  //   WidgetRef ref,
  //   ScanDocument doc,
  // ) async {
  //   final repository = ref.read(documentRepositoryProvider);
  //   final newName = await showDialog<String>(
  //     context: context,
  //     builder: (context) => _RenameDialog(initialName: doc.name),
  //   );
  //   if (newName == null) return;
  //   await repository.rename(doc.id, newName);
  // }

  Future<void> _deletePage(
    BuildContext context,
    WidgetRef ref,
    ScanPage page,
    int index,
    int pageCount,
  ) async {
    final l10n = context.l10n;
    final repository = ref.read(documentRepositoryProvider);
    final isLastPage = pageCount == 1;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deletePageTitle),
        content: Text(
          isLastPage
              ? l10n.deleteLastPageBody
              : l10n.deletePageBody(index + 1),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    // Si le document disparaît avec sa dernière page, on revient à la liste.
    if (isLastPage) context.pop();
    await repository.deletePage(page.id);
  }
}

class _PageRow extends StatelessWidget {
  const _PageRow({
    super.key,
    required this.index,
    required this.page,
    required this.onOpen,
    required this.onDelete,
  });

  final int index;
  final ScanPage page;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      onTap: onOpen,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.file(
          File(page.imagePath),
          width: 56,
          height: 72,
          fit: BoxFit.cover,
          cacheWidth: 168,
          errorBuilder: (context, error, stackTrace) => const SizedBox(
            width: 56,
            height: 72,
            child: Icon(Icons.broken_image_outlined),
          ),
        ),
      ),
      title: Text(l10n.pageNumber(index + 1)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.deleteAction,
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.drag_handle),
            ),
          ),
        ],
      ),
    );
  }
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