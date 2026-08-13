import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/data/mock_lsa_api_client.dart';
import 'package:lsa/features/profile_verification/domain/models/api_request.dart';

void main() {
  const request = ApiRequest(
    payload: {'full_name': 'Rhea'},
    headers: {'trace_id': 'id-123', 'logic_hash': 'abc', 'adapter': 'byt/lsa@1'},
  );

  group('MockLsaApiClient', () {
    test('valid scenario returns verified result with approved compliance', () async {
      final client = MockLsaApiClient(scenario: MockApiScenario.valid);
      final result = await client.submit(request);
      expect(result, isNotNull);
      expect(result!.verified, isTrue);
      expect(result.compliance!.valid, isTrue);
    });

    test('complianceNull scenario returns null compliance (fail-closed trigger)', () async {
      final client = MockLsaApiClient(scenario: MockApiScenario.complianceNull);
      final result = await client.submit(request);
      expect(result, isNotNull);
      expect(result!.compliance, isNull);
    });

    test('complianceInvalid scenario returns denied compliance', () async {
      final client = MockLsaApiClient(scenario: MockApiScenario.complianceInvalid);
      final result = await client.submit(request);
      expect(result!.compliance!.valid, isFalse);
    });

    test('serverError scenario returns null result (fail-closed)', () async {
      final client = MockLsaApiClient(scenario: MockApiScenario.serverError);
      final result = await client.submit(request);
      expect(result, isNull);
    });

    test('records the submitted request and headers', () async {
      final client = MockLsaApiClient();
      await client.submit(request);
      expect(client.submitCount, 1);
      expect(client.requests.single.headers['trace_id'], 'id-123');
      expect(client.requests.single.headers['logic_hash'], 'abc');
    });
  });
}