import 'dart:convert';

import 'package:crypto/crypto.dart';

class LogicHashGenerator {
  const LogicHashGenerator();

  static const String schemaVersion = 'schema:v1';

  String hash({required Map<String, dynamic> canonicalPayload, required String predecessorId}) {
    final canonical = _canonicalJson(canonicalPayload);
    final input = '$canonical|$predecessorId|$schemaVersion';
    return sha256.convert(utf8.encode(input)).toString();
  }

  String _canonicalJson(Map<String, dynamic> map) {
    final sorted = <String, dynamic>{
      for (final key in map.keys.toList()..sort()) key: map[key],
    };
    return jsonEncode(sorted);
  }
}