import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/data/local/database_provider.dart';

/// Affiche les pages d'un document en grand : zoom au pincement,
/// balayage gauche/droite pour changer de page.
class PageViewerScreen extends ConsumerStatefulWidget {
  const PageViewerScreen({
    super.key,
    required this.documentId,
    required this.initialIndex,
  });

  final int documentId;
  final int initialIndex;

  @override
  ConsumerState<PageViewerScreen> createState() => _PageViewerScreenState();
}

class _PageViewerScreenState extends ConsumerState<PageViewerScreen> {
  late final PageController _controller;
  late int _current;
  // Quand l'image est zoomée, le balayage sert à la déplacer, pas à changer de page.
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _controller = PageController(initialPage: _current);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = ref.watch(pagesProvider(widget.documentId));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: pages.maybeWhen(
          data: (list) => Text(l10n.pageOfTotal(_current + 1, list.length)),
          orElse: () => const SizedBox.shrink(),
        ),
      ),
      body: pages.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text('$error', style: const TextStyle(color: Colors.white)),
        ),
        data: (list) => PageView.builder(
          controller: _controller,
          physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
          itemCount: list.length,
          onPageChanged: (index) => setState(() => _current = index),
          itemBuilder: (context, index) => _ZoomablePage(
            key: ValueKey(list[index].id),
            imagePath: list[index].imagePath,
            onZoomChanged: (zoomed) {
              if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
            },
          ),
        ),
      ),
    );
  }
}

class _ZoomablePage extends StatefulWidget {
  const _ZoomablePage({
    super.key,
    required this.imagePath,
    required this.onZoomChanged,
  });

  final String imagePath;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomablePage> createState() => _ZoomablePageState();
}

class _ZoomablePageState extends State<_ZoomablePage> {
  final _transformation = TransformationController();
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transformation.addListener(_onTransformChanged);
  }

  @override
  void dispose() {
    _transformation.removeListener(_onTransformChanged);
    _transformation.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final zoomed = _transformation.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _zoomed) {
      _zoomed = zoomed;
      widget.onZoomChanged(zoomed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _transformation,
      minScale: 1,
      maxScale: 5,
      child: Image.file(
        File(widget.imagePath),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Center(
          child: Icon(Icons.broken_image_outlined, color: Colors.white54),
        ),
      ),
    );
  }
}