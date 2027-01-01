import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart';

class QuillTextHelper {
  static String extractPlainText(String rawContent) {
    if (rawContent.trim().isEmpty) {
      return '';
    }

    try {
      final dynamic decoded = jsonDecode(rawContent);
      if (decoded is List) {
        return Document.fromJson(decoded).toPlainText();
      }
      return rawContent;
    } catch (_) {
      return rawContent;
    }
  }
}
