import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:scantik/core/l10n/l10n_extension.dart';
import 'package:scantik/domain/services/pdf_service.dart';

/// Ce que l'utilisateur veut faire du PDF une fois créé.
enum ExportAction { share, save }

/// Choix de l'utilisateur dans la fenêtre d'export.
class ExportOptions {
  const ExportOptions({
    required this.fileName,
    required this.pageSize,
    required this.quality,
    required this.action,
  });

  final String fileName;
  final PdfPageSize pageSize;
  final PdfQuality quality;
  final ExportAction action;
}

class ExportDialog extends StatefulWidget {
  const ExportDialog({
    super.key,
    required this.initialName,
    required this.sizeEstimate,
    this.afterScan = false,
  });

  final String initialName;

  /// Taille estimée du PDF pour chaque qualité (calculée en arrière-plan).
  final Future<Map<PdfQuality, int>> sizeEstimate;

  /// Vrai quand la fenêtre s'ouvre juste après un scan :
  /// « Annuler » devient « Plus tard », le document étant déjà enregistré.
  final bool afterScan;

  @override
  State<ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<ExportDialog> {
  late final TextEditingController _name;
  PdfPageSize _pageSize = PdfPageSize.a4;
  PdfQuality _quality = PdfQuality.medium;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _name.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initialName.length,
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit(ExportAction action) {
    final name = _name.text.trim();
    Navigator.of(context).pop(
      ExportOptions(
        fileName: name.isEmpty ? widget.initialName : name,
        pageSize: _pageSize,
        quality: _quality,
        action: action,
      ),
    );
  }

  String _formatSize(int bytes) {
    final l10n = context.l10n;
    if (bytes < 1024 * 1024) {
      final kb = (bytes / 1024).round().clamp(1, 1023);
      return l10n.fileSizeKb(kb.toString());
    }
    final locale = Localizations.localeOf(context).toString();
    final mb = NumberFormat('0.0', locale).format(bytes / (1024 * 1024));
    return l10n.fileSizeMb(mb);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    final sizeLabels = {
      PdfPageSize.a4: l10n.pdfFormatA4,
      PdfPageSize.letter: l10n.pdfFormatLetter,
      PdfPageSize.auto: l10n.pdfFormatAuto,
    };
    final qualityLabels = {
      PdfQuality.high: l10n.pdfQualityHigh,
      PdfQuality.medium: l10n.pdfQualityMedium,
      PdfQuality.low: l10n.pdfQualityLow,
    };
    final qualityHint = switch (_quality) {
      PdfQuality.high => l10n.pdfQualityHighHint,
      PdfQuality.medium => l10n.pdfQualityMediumHint,
      PdfQuality.low => l10n.pdfQualityLowHint,
    };

    return AlertDialog(
      title: Text(l10n.exportAction),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.documentNameLabel),
            ),
            const SizedBox(height: 20),
            Text(l10n.pdfPageFormatLabel, style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final size in PdfPageSize.values)
                  ChoiceChip(
                    label: Text(sizeLabels[size]!),
                    selected: _pageSize == size,
                    onSelected: (_) => setState(() => _pageSize = size),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.pdfQualityLabel, style: textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final quality in PdfQuality.values)
                  ChoiceChip(
                    label: Text(qualityLabels[quality]!),
                    selected: _quality == quality,
                    onSelected: (_) => setState(() => _quality = quality),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(qualityHint, style: textTheme.bodySmall),
            const SizedBox(height: 4),
            FutureBuilder<Map<PdfQuality, int>>(
              future: widget.sizeEstimate,
              builder: (context, snapshot) {
                // Si l'estimation échoue, on n'affiche simplement rien.
                if (snapshot.hasError) return const SizedBox.shrink();
                final bytes = snapshot.data?[_quality];
                return Text(
                  bytes == null
                      ? l10n.pdfEstimating
                      : l10n.pdfEstimatedSize(_formatSize(bytes)),
                  style: textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.afterScan ? l10n.laterAction : l10n.cancelAction),
        ),
        OutlinedButton.icon(
          onPressed: () => _submit(ExportAction.save),
          icon: const Icon(Icons.save_alt),
          label: Text(l10n.saveAction),
        ),
        FilledButton.icon(
          onPressed: () => _submit(ExportAction.share),
          icon: const Icon(Icons.share_outlined),
          label: Text(l10n.shareAction),
        ),
      ],
    );
  }
}