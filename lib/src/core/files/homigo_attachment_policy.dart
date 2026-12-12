import 'dart:typed_data';

enum HomiGoAttachmentIssue {
  empty,
  tooLarge,
  unsupportedExtension,
  invalidName,
}

/// Client-side size and type hints, not a security or malware scanner.
/// The backend must independently enforce upload policy and verify content.
class HomiGoAttachmentPolicy {
  HomiGoAttachmentPolicy({
    required this.maxBytes,
    required Set<String> allowedExtensions,
  }) : allowedExtensions = Set.unmodifiable(
         allowedExtensions.map((value) => value.toLowerCase()),
       ) {
    if (maxBytes < 1 || this.allowedExtensions.isEmpty) {
      throw ArgumentError(
        'Positive size limit and allowed extensions required.',
      );
    }
  }

  final int maxBytes;
  final Set<String> allowedExtensions;

  HomiGoAttachmentIssue? validate({required String name, required int size}) {
    if (name.trim().isEmpty ||
        name.contains('/') ||
        name.contains(r'\') ||
        name.codeUnits.any((unit) => unit < 32 || unit == 127)) {
      return HomiGoAttachmentIssue.invalidName;
    }
    if (size <= 0) return HomiGoAttachmentIssue.empty;
    if (size > maxBytes) return HomiGoAttachmentIssue.tooLarge;
    final dot = name.lastIndexOf('.');
    if (dot <= 0 ||
        !allowedExtensions.contains(name.substring(dot + 1).toLowerCase())) {
      return HomiGoAttachmentIssue.unsupportedExtension;
    }
    return null;
  }

  /// Refuses known oversized files before requesting their bytes and checks
  /// the actual returned length again. The reader must enforce bounded IO
  /// for untrusted streams; this helper does not stream or inspect contents.
  Future<Uint8List> readChecked({
    required String name,
    required int size,
    required Future<Uint8List> Function() read,
  }) async {
    final issue = validate(name: name, size: size);
    if (issue != null) throw HomiGoAttachmentException(issue);
    final bytes = await read();
    final actualIssue = validate(name: name, size: bytes.lengthInBytes);
    if (actualIssue != null) throw HomiGoAttachmentException(actualIssue);
    return bytes;
  }
}

class HomiGoAttachmentException implements Exception {
  const HomiGoAttachmentException(this.issue);
  final HomiGoAttachmentIssue issue;
  @override
  String toString() => 'HomiGoAttachmentException: ${issue.name}';
}
