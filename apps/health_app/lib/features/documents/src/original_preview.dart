import 'dart:typed_data';

import 'package:document_domain/document_domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../presentation/reference_widgets.dart';

Future<void> showOriginalPreview(
  BuildContext context,
  OriginalRepository repository,
  OriginalDocument original, {
  VoidCallback? onExport,
}) async {
  final result = repository
      .readOriginal(original.profileId, original.originalId)
      .then((bytes) {
        original.verify(bytes);
        return bytes;
      });
  await showReferenceSheet(
    context,
    original.fileName,
    FutureBuilder<Uint8List>(
      future: result,
      builder: (context, snapshot) {
        final l = AppLocalizations.of(context);
        if (snapshot.hasError) return Text(l.originalsFailed);
        final bytes = snapshot.data;
        if (bytes == null) return const LinearProgressIndicator();
        if (original.mime != 'application/pdf') {
          return InteractiveViewer(
            child: Image.memory(
              bytes,
              semanticLabel: original.fileName,
              errorBuilder: (_, _, _) => Text(l.originalsFailed),
            ),
          );
        }
        return SizedBox(
          height: MediaQuery.sizeOf(context).height * .64,
          child: PdfPreview(
            build: (_) => bytes,
            allowPrinting: false,
            allowSharing: false,
            canChangeOrientation: false,
            canChangePageFormat: false,
            canDebug: false,
            useActions: false,
            onError: (_, _) => Center(child: Text(l.originalsFailed)),
          ),
        );
      },
    ),
    footer: onExport == null
        ? null
        : Builder(
            builder: (context) => TextButton(
              onPressed: onExport,
              child: Text(AppLocalizations.of(context).originalsExport),
            ),
          ),
  );
}
