import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Utilitas keamanan sederhana untuk hash PIN lokal.
class SecurityUtils {
  SecurityUtils._();

  static const String _salt = 'cv_artha_techno_salt_v1_';

  static String hashPin(String pin) {
    final bytes = utf8.encode('$_salt${pin.trim()}');
    return sha256.convert(bytes).toString();
  }
}
