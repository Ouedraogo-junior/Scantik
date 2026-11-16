import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/data/local/database_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final documents = ref.watch(documentsProvider);
    final repository = ref.read(documentRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          // TEMPORAIRE : visible uniquement en développement.
          if (kDebugMode)
            IconButton(
              tooltip: 'Test : ajouter un document',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                final time = DateTime.now().toIso8601String().substring(11, 19);
                repository.create(name: 'Document $time');
              },
            ),
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: documents.when(
        data: (docs) {
          if (docs.isEmpty) return const _EmptyState();
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final doc = docs[index];
              return ListTile(
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: Text(doc.name),
                subtitle: Text(l10n.pagesCount(doc.pageCount)),
                trailing: IconButton(
                  tooltip: l10n.deleteAction,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => repository.delete(doc.id),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('$error')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.scanComingSoon)),
        ),
        icon: const Icon(Icons.document_scanner_outlined),
        label: Text(l10n.scanAction),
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