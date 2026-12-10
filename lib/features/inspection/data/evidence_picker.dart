import 'package:flutter/foundation.dart'
    show TargetPlatform, compute, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image/image.dart' as image;
import 'package:image_picker/image_picker.dart';

import '../domain/reports.dart';

Uint8List? normalizePhoto(Uint8List bytes) {
  if (bytes.length < 8 || bytes.length > 16000000) return null;
  final image.Decoder decoder;
  if (bytes[0] == 0xff && bytes[1] == 0xd8) {
    decoder = image.JpegDecoder();
  } else if (bytes[0] == 0x89 && bytes[1] == 0x50) {
    decoder = image.PngDecoder();
  } else {
    return null;
  }
  final info = decoder.startDecode(bytes);
  if (info == null ||
      info.width <= 0 ||
      info.height <= 0 ||
      info.width * info.height > 16000000) {
    return null;
  }
  final decoded = decoder.decodeFrame(0);
  if (decoded == null) return null;
  final upright = image.bakeOrientation(decoded);
  const maxEdge = 1280;
  final scaled = upright.width <= maxEdge && upright.height <= maxEdge
      ? upright
      : image.copyResize(
          upright,
          width: upright.width >= upright.height ? maxEdge : null,
          height: upright.height > upright.width ? maxEdge : null,
          interpolation: image.Interpolation.average,
        );
  final clean = image.Image(width: scaled.width, height: scaled.height);
  image.compositeImage(clean, scaled);
  final jpeg = image.encodeJpg(clean, quality: 83);
  if (jpeg.length <= maxEvidenceBytes) return jpeg;
  final compact = image.encodeJpg(clean, quality: 65);
  return compact.length <= maxEvidenceBytes ? compact : null;
}

class DeviceEvidencePicker implements EvidencePicker {
  DeviceEvidencePicker(this.storage, this.scope, {required this.demo});
  final FlutterSecureStorage storage;
  final String scope;
  final bool demo;
  final _picker = ImagePicker();

  static Future<Uint8List?> sample() async {
    final data = await rootBundle.load('assets/demo-inspection.png');
    return compute(
      normalizePhoto,
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  }

  Future<Uint8List?> _read(XFile file) async {
    if (await file.length() > 16000000) return null;
    return compute(normalizePhoto, await file.readAsBytes());
  }

  @override
  Future<Result<Uint8List?>> pick(String id, PhotoKind kind) async {
    try {
      if (kind == PhotoKind.sample) {
        final bytes = demo ? await sample() : null;
        return bytes == null
            ? const Failure(InspectionIssue.invalidPhoto)
            : Success(bytes);
      }
      await storage.write(key: '$scope.picker', value: id);
      final file = await _picker.pickImage(
        source: kind == PhotoKind.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        requestFullMetadata: false,
      );
      if (file == null) return const Success(null);
      final bytes = await _read(file);
      return bytes == null
          ? const Failure(InspectionIssue.invalidPhoto)
          : Success(bytes);
    } on Exception {
      return const Failure(InspectionIssue.invalidPhoto);
    }
  }

  @override
  Future<RecoveredPhoto?> recover() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    final id = await storage.read(key: '$scope.picker');
    if (id == null) return null;
    final recovered = await _picker.retrieveLostData();
    final file = recovered.files?.firstOrNull;
    final bytes = file == null ? null : await _read(file);
    return bytes == null ? null : (id: id, bytes: bytes);
  }

  @override
  Future<void> clearRecovery() => storage.delete(key: '$scope.picker');
}
