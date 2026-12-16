import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/data/local/app_database.dart';
import 'package:scantik/data/local/database_provider.dart';
import 'package:scantik/domain/services/scan_service.dart';
import 'package:scantik/features/home/document_list.dart';
import 'package:scantik/features/document/export_flow.dart';
import 'package:scantik/features/document/rename_dialog.dart';

enum _DocumentAction { export, rename, delete }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  bool _searching = false;
  String _query = '';
  DocumentSort _sort = DocumentSort.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() => setState(() => _searching = true);

  void _closeSearch() {
    _searchController.clear();
    setState(() {
      _searching = false;
      _query = '';
    });
  }

  void _clearQuery() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final documents = ref.watch(documentsProvider);
    final hasDocuments = documents.value?.isNotEmpty ?? false;

    return PopScope(
      // La touche retour ferme d'abord la recherche.
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _closeSearch();
      },
      child: Scaffold(
        appBar: _searching ? _buildSearchBar() : _buildNormalBar(hasDocuments),
        body: documents.when(
          data: (docs) {
            if (docs.isEmpty) return const _EmptyState();
            final visible = filterAndSortDocuments(
              docs,
              query: _query,
              sort: _sort,
            );
            if (visible.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.noSearchResults(_query.trim()),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return ListView.separated(
              itemCount: visible.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final doc = visible[index];
                return ListTile(
                  leading: _Thumbnail(doc.thumbnailPath),
                  title: Text(doc.name),
                  subtitle: Text(l10n.pagesCount(doc.pageCount)),
                  onTap: () => context.push('/document/${doc.id}'),
                  onLongPress: () => _showActions(doc),
                  trailing: IconButton(
                    tooltip: l10n.deleteAction,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _confirmDelete(doc),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(child: Text('$error')),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _runScan,
          icon: const Icon(Icons.document_scanner_outlined),
          label: Text(l10n.scanAction),
        ),
      ),
    );
  }

  AppBar _buildNormalBar(bool hasDocuments) {
    final l10n = context.l10n;
    final sortLabels = {
      DocumentSort.newest: l10n.sortNewest,
      DocumentSort.oldest: l10n.sortOldest,
      DocumentSort.nameAsc: l10n.sortNameAsc,
    };
    return AppBar(
      title: Text(l10n.homeTitle),
      actions: [
        if (hasDocuments) ...[
          IconButton(
            tooltip: l10n.searchAction,
            icon: const Icon(Icons.search),
            onPressed: _openSearch,
          ),
          PopupMenuButton<DocumentSort>(
            tooltip: l10n.sortAction,
            icon: const Icon(Icons.sort),
            onSelected: (sort) => setState(() => _sort = sort),
            itemBuilder: (context) => [
              for (final sort in DocumentSort.values)
                CheckedPopupMenuItem<DocumentSort>(
                  value: sort,
                  checked: _sort == sort,
                  child: Text(sortLabels[sort]!),
                ),
            ],
          ),
        ],
        IconButton(
          tooltip: l10n.settingsTitle,
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.push('/settings'),
        ),
      ],
    );
  }

  AppBar _buildSearchBar() {
    final l10n = context.l10n;
    final foreground =
        Theme.of(context).appBarTheme.foregroundColor ?? Colors.white;
    return AppBar(
      leading: IconButton(
        tooltip: l10n.closeSearchAction,
        icon: const Icon(Icons.arrow_back),
        onPressed: _closeSearch,
      ),
      title: TextField(
        controller: _searchController,
        autofocus: true,
        cursorColor: foreground,
        style: TextStyle(color: foreground),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l10n.searchHint,
          hintStyle: TextStyle(color: foreground.withValues(alpha: 0.7)),
          border: InputBorder.none,
        ),
        onChanged: (value) => setState(() => _query = value),
      ),
      actions: [
        if (_query.isNotEmpty)
          IconButton(
            tooltip: l10n.clearAction,
            icon: const Icon(Icons.close),
            onPressed: _clearQuery,
          ),
      ],
    );
  }

  Future<void> _runScan() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final scanService = ref.read(scanServiceProvider);
    final repository = ref.read(documentRepositoryProvider);

    final List<String> images;
    try {
      images = await scanService.scan();
    } catch (error, stackTrace) {
      debugPrint('Scan : $error\n$stackTrace');
      messenger.showSnackBar(SnackBar(content: Text(l10n.scanFailed)));
      return;
    }
    if (images.isEmpty) return; // Scan annulé : rien à faire.

    final int documentId;
    try {
      final stamp = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
      documentId = await repository.createFromScan(
        name: 'Scan $stamp',
        imagePaths: images,
      );
    } catch (error, stackTrace) {
      debugPrint('Enregistrement du scan : $error\n$stackTrace');
      messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
      return;
    }

    // Le document est enregistré : on propose tout de suite de l'exporter.
    final doc = await repository.watchDocument(documentId).first;
    if (doc == null || !mounted) return;
    await exportDocumentAsPdf(context, ref, doc, afterScan: true);
  }

  Future<void> _showActions(ScanDocument doc) async {
    final l10n = context.l10n;
    final action = await showModalBottomSheet<_DocumentAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                doc.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(l10n.pagesCount(doc.pageCount)),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: Text(l10n.exportAction),
              enabled: doc.pageCount > 0,
              onTap: () => Navigator.of(context).pop(_DocumentAction.export),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.renameAction),
              onTap: () => Navigator.of(context).pop(_DocumentAction.rename),
            ),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(l10n.deleteAction),
              onTap: () => Navigator.of(context).pop(_DocumentAction.delete),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;

    switch (action) {
      case _DocumentAction.export:
        await exportDocumentAsPdf(context, ref, doc);
      case _DocumentAction.rename:
        await renameDocument(context, ref, doc);
      case _DocumentAction.delete:
        await _confirmDelete(doc);
    }
  }

  Future<void> _confirmDelete(ScanDocument doc) async {
    final l10n = context.l10n;
    final repository = ref.read(documentRepositoryProvider);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteDocumentTitle),
        content: Text(l10n.deleteDocumentBody(doc.name)),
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
    if (confirmed == true) await repository.delete(doc.id);
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail(this.path);

  final String? path;

  @override
  Widget build(BuildContext context) {
    final path = this.path;
    return SizedBox(
      width: 48,
      height: 48,
      child: path == null
          ? const Icon(Icons.picture_as_pdf_outlined)
          : ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                File(path),
                fit: BoxFit.cover,
                cacheWidth: 144,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.broken_image_outlined),
              ),
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.description_outlined,
              size: 72,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.homeEmptyTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.homeEmptyBody,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}