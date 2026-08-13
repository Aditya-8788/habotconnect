import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/domain/services/trace_id_generator.dart';

void main() {
  const generator = TraceIdGenerator();

  final uuidV4 = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  group('TraceIdGenerator', () {
    test('generates a UUID v4 string', () {
      expect(generator.generate(), matches(uuidV4));
    });

    test('generates a unique id per call', () {
      expect(generator.generate(), isNot(equals(generator.generate())));
    });
  });
}