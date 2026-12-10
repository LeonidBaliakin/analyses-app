import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:document_domain/document_domain.dart';
import 'package:document_processing/document_processing.dart';

import '../../../platform/device_access.dart';

final class OriginalsViewModel extends ChangeNotifier {
  OriginalsViewModel({
    required this.repository,
    required this.profileId,
    required this.newId,
    required this.clock,
    this.device = const UnavailableDeviceAccess(),
    required this.saveCopy,
    required this.gatewayFactory,
    this._gateway,
    this.processingFactory,
    this.acceptLocalAnalysis,
  });
  final OriginalRepository repository;
  final String profileId;
  final String Function() newId;
  final DateTime Function() clock;
  final DeviceAccessGateway device;
  final Future<void> Function(OriginalDocument, Uint8List) saveCopy;
  final DocumentsGateway Function(Uri, String) gatewayFactory;
  final Future<void> Function(OriginalDocument, Uint8List, String)?
  acceptLocalAnalysis;
  DocumentsGateway? _gateway;
  final ProcessingEngine? Function(DocumentsGateway)? processingFactory;
  ProcessingEngine? _processingEngine;
  ProcessingEngine? get processingEngine => _processingEngine;
  bool get connected => _gateway != null;
  bool isCurrentDestination(OriginalDocument original) =>
      _gateway != null && original.cloudDestination == _gateway!.destinationId;
  List<OriginalDocument> originals = const [];
  bool busy = false, _disposed = false;
  bool listLoadFailed = false;
  String? error, notice;
  final Map<SelectedAttachment, OriginalDocument> _pendingImports = {};
  SelectedAttachment? _retrySelection;
  String _retrySource = 'files';
  String? _retryOwnerName;
  bool get canRetryImport => _retrySelection != null;

  bool configure(String endpoint, String token) {
    try {
      connect(gatewayFactory(Uri.parse(endpoint.trim()), token.trim()));
      return true;
    } catch (_) {
      error = 'connection';
      _notify();
      return false;
    }
  }

  void connect(DocumentsGateway gateway) {
    if (busy) {
      gateway.close();
      return;
    }
    _gateway?.close();
    _processingEngine?.close();
    _processingEngine = processingFactory?.call(gateway);
    _gateway = gateway;
    error = null;
    _notify();
  }

  void disconnect() {
    if (busy) return;
    _gateway?.close();
    _gateway = null;
    _processingEngine?.close();
    _processingEngine = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (busy || _disposed) return;
    busy = true;
    error = null;
    notice = null;
    _notify();
    try {
      await action();
    } on OriginalFailure catch (e) {
      error = e.code;
    } on DeviceAccessException catch (e) {
      error = e.issue == AccessIssue.cancelled ? 'cancelled' : 'pick';
    } catch (_) {
      error = 'failed';
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> load() => _run(() async {
    try {
      originals = await repository.listOriginals(profileId);
      listLoadFailed = false;
    } catch (_) {
      listLoadFailed = true;
      rethrow;
    }
  });

  Future<void> pick(AttachmentSource source, {String? defaultOwnerName}) =>
      _run(() async {
        final selected = await device.pick(source);
        if (selected == null) throw const OriginalFailure('cancelled');
        await _import(
          selected,
          source.name,
          defaultOwnerName: defaultOwnerName,
        );
      });

  Future<void> importSelected(SelectedAttachment selected, String source) =>
      _run(() => _import(selected, source));
  Future<bool> importAnalysis(
    String fileName,
    Uint8List bytes,
    AttachmentSource source, {
    String? defaultOwnerName,
  }) async {
    var saved = false;
    await _run(() async {
      final sha256 = originalSha256(bytes);
      // Reload before deduplicating so a retry also finds a committed original
      // after an interrupted read or an app restart.
      originals = await repository.listOriginals(profileId);
      if (!originals.any((original) => original.sha256 == sha256)) {
        await _import(
          SelectedAttachment(
            name: fileName,
            size: bytes.length,
            readBytes: () async => bytes,
          ),
          source.name,
          defaultOwnerName: defaultOwnerName,
        );
      }
      saved = originals.any((original) => original.sha256 == sha256);
    });
    return saved;
  }

  Future<void> retryImport() => _run(() async {
    if (_retrySelection != null) {
      await _import(
        _retrySelection!,
        _retrySource,
        defaultOwnerName: _retryOwnerName,
      );
    }
  });
  Future<void> _import(
    SelectedAttachment selected,
    String source, {
    String? defaultOwnerName,
  }) async {
    _retrySelection = selected;
    _retrySource = source;
    _retryOwnerName = defaultOwnerName;
    final size = await selected.length();
    if (size < 1 || size > maxOriginalBytes) {
      throw const OriginalFailure('too_large');
    }
    final Uint8List bytes;
    if (selected.openRead case final open?) {
      final buffer = BytesBuilder();
      await for (final chunk in open()) {
        if (buffer.length + chunk.length > maxOriginalBytes) {
          throw const OriginalFailure('too_large');
        }
        buffer.add(chunk);
      }
      bytes = buffer.takeBytes();
    } else {
      bytes = await selected.readBytes();
    }
    if (bytes.length != size || bytes.length > maxOriginalBytes) {
      throw const OriginalFailure('integrity');
    }
    final original = _pendingImports.putIfAbsent(
      selected,
      () => OriginalDocument(
        documentId: newId(),
        originalId: newId(),
        profileId: profileId,
        fileName: selected.name,
        mime: originalMime(bytes),
        size: bytes.length,
        sha256: originalSha256(bytes),
        importedAt: clock().toUtc(),
        importSource: source,
      ),
    );
    original.verify(bytes);
    final accept = acceptLocalAnalysis;
    if (accept != null && defaultOwnerName != null) {
      await accept(original, bytes, defaultOwnerName);
    } else {
      await repository.importOriginal(original, bytes);
    }
    originals = await repository.listOriginals(profileId);
    _retrySelection = null;
    _retryOwnerName = null;
    _pendingImports.remove(selected);
    notice = 'local';
  }

  bool canRemove(OriginalDocument original) =>
      repository is LocalOriginalRemoval &&
      original.cloudState == OriginalCloudState.local;

  Future<void> remove(OriginalDocument original) => _run(() async {
    final storage = repository;
    if (storage is! LocalOriginalRemoval) throw const OriginalFailure('in_use');
    await storage.removeUnusedOriginal(profileId, original.originalId);
    originals = await repository.listOriginals(profileId);
    notice = 'removed';
  });

  Future<void> upload(OriginalDocument original) => _run(() async {
    final gateway = _gateway;
    if (gateway == null) throw const OriginalFailure('connection');
    await repository.setOriginalCloudState(
      profileId,
      original.originalId,
      OriginalCloudState.pending,
      destinationId: gateway.destinationId,
    );
    final bytes = await repository.readOriginal(profileId, original.originalId);
    original.verify(bytes);
    originals = await repository.listOriginals(profileId);
    _notify();
    await gateway.upload(original, bytes);
    await repository.setOriginalCloudState(
      profileId,
      original.originalId,
      OriginalCloudState.ready,
      destinationId: gateway.destinationId,
    );
    originals = await repository.listOriginals(profileId);
    notice = 'uploaded';
  });

  Future<void> verifyCloud(OriginalDocument original) => _run(() async {
    if (!isCurrentDestination(original)) {
      throw const OriginalFailure('connection');
    }
    original.verify(await _gateway!.download(original));
    notice = 'verified';
  });

  Future<void> export(OriginalDocument original) => _run(() async {
    final bytes = await repository.readOriginal(profileId, original.originalId);
    original.verify(bytes);
    await saveCopy(original, bytes);
  });
  @override
  void dispose() {
    _disposed = true;
    _gateway?.close();
    _processingEngine?.close();
    super.dispose();
  }
}
