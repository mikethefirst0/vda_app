import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

class FileTooLargeException implements Exception {
  const FileTooLargeException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads a picked file while enforcing [maxBytes] before retaining more bytes.
///
/// Uses [PlatformFile.lengthSync] only as an early reject: it reports a size
/// only when the platform already knows it without I/O. Do not call the async
/// [PlatformFile.length], because the package documents that it may read the
/// entire file to determine its size.
Future<Uint8List> readPickedFile(
  PlatformFile file, {
  required int maxBytes,
  required String tooLargeMessage,
}) async {
  if (maxBytes <= 0) {
    throw ArgumentError.value(maxBytes, 'maxBytes', 'must be positive');
  }
  final declared = file.lengthSync();
  if (declared != null && declared > maxBytes) {
    throw FileTooLargeException(tooLargeMessage);
  }
  final builder = BytesBuilder(copy: false);
  await for (final chunk in file.readAsByteStream()) {
    if (builder.length + chunk.length > maxBytes) {
      throw FileTooLargeException(tooLargeMessage);
    }
    builder.add(chunk);
  }
  return builder.takeBytes();
}
