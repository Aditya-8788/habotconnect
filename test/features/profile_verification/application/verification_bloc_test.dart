import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/application/verification_bloc.dart';
import 'package:lsa/features/profile_verification/data/mock_lsa_api_client.dart';
import 'package:lsa/features/profile_verification/domain/models/verification_payload.dart';
import 'package:lsa/features/profile_verification/domain/services/compliance_processor.dart';
import 'package:lsa/features/profile_verification/domain/services/logic_hash_generator.dart';
import 'package:lsa/features/profile_verification/domain/services/payload_validator.dart';
import 'package:lsa/features/profile_verification/domain/services/predecessor_guard.dart';
import 'package:lsa/features/profile_verification/domain/services/quarantine_log.dart';
import 'package:lsa/features/profile_verification/domain/services/trace_id_generator.dart';

VerificationBloc buildBloc({required MockLsaApiClient api, required QuarantineLog quarantineLog}) {
  return VerificationBloc(
    api: api,
    predecessorGuard: const PredecessorGuard(),
    payloadValidator: const PayloadValidator(),
    complianceProcessor: const ComplianceProcessor(),
    logicHashGenerator: const LogicHashGenerator(),
    traceIdGenerator: const TraceIdGenerator(),
    quarantineLog: quarantineLog,
  );
}

VerificationPayload payloadWithPredecessor(String predecessorId) {
  return VerificationPayload(
    fullName: 'Rhea Sharma',
    lsaId: 'LSA-2026-0112',
    email: 'rhea.sharma@example.com',
    gradeLevel: 'Grade 4',
    predecessorId: predecessorId,
  );
}

void main() {
  final validPayload = payloadWithPredecessor('PRED-001');

  group('VerificationBloc — fail-closed pipeline', () {
    late MockLsaApiClient api;
    late QuarantineLog quarantineLog;

    blocTest<VerificationBloc, VerificationState>(
      'A · valid submission reaches the API and succeeds',
      build: () {
        api = MockLsaApiClient(scenario: MockApiScenario.valid);
        return buildBloc(api: api, quarantineLog: QuarantineLog());
      },
      act: (bloc) => bloc.add(VerificationSubmitted(payload: validPayload)),
      expect: () => [isA<VerificationSubmitting>(), isA<VerificationSuccess>()],
      verify: (bloc) {
        expect(api.submitCount, 1);
        final headers = api.requests.single.headers;
        expect(headers['trace_id'], matches(RegExp(r'^[0-9a-f-]{36}$')));
        expect(headers['logic_hash'], matches(RegExp(r'^[0-9a-f]{64}$')));
        expect(headers['adapter'], 'byt/lsa@1');
      },
    );

    blocTest<VerificationBloc, VerificationState>(
      'B · missing predecessor_id is rejected and the API is NEVER called',
      build: () {
        api = MockLsaApiClient(scenario: MockApiScenario.valid);
        return buildBloc(api: api, quarantineLog: QuarantineLog());
      },
      act: (bloc) => bloc.add(VerificationSubmitted(payload: payloadWithPredecessor(''))),
      expect: () => [isA<VerificationSubmitting>(), isA<VerificationMissingLineage>()],
      verify: (bloc) {
        expect(api.submitCount, 0);
        expect(api.requests, isEmpty);
      },
    );

    blocTest<VerificationBloc, VerificationState>(
      'C · null compliance response quarantines the data and halts',
      build: () {
        api = MockLsaApiClient(scenario: MockApiScenario.complianceNull);
        quarantineLog = QuarantineLog();
        return buildBloc(api: api, quarantineLog: quarantineLog);
      },
      act: (bloc) => bloc.add(VerificationSubmitted(payload: validPayload)),
      expect: () => [isA<VerificationSubmitting>(), isA<VerificationQuarantined>()],
      verify: (bloc) {
        expect(api.submitCount, 1);
        expect(quarantineLog.records, hasLength(1));
        expect(quarantineLog.records.single.reason, contains('null'));
      },
    );

    blocTest<VerificationBloc, VerificationState>(
      'invalid compliance response quarantines and halts',
      build: () {
        api = MockLsaApiClient(scenario: MockApiScenario.complianceInvalid);
        quarantineLog = QuarantineLog();
        return buildBloc(api: api, quarantineLog: quarantineLog);
      },
      act: (bloc) => bloc.add(VerificationSubmitted(payload: validPayload)),
      expect: () => [isA<VerificationSubmitting>(), isA<VerificationQuarantined>()],
      verify: (bloc) => expect(quarantineLog.records.single.reason, contains('score below threshold')),
    );

    blocTest<VerificationBloc, VerificationState>(
      'null API response (server error) fails closed into quarantine',
      build: () {
        api = MockLsaApiClient(scenario: MockApiScenario.serverError);
        quarantineLog = QuarantineLog();
        return buildBloc(api: api, quarantineLog: quarantineLog);
      },
      act: (bloc) => bloc.add(VerificationSubmitted(payload: validPayload)),
      expect: () => [isA<VerificationSubmitting>(), isA<VerificationQuarantined>()],
      verify: (bloc) => expect(quarantineLog.records, hasLength(1)),
    );

    blocTest<VerificationBloc, VerificationState>(
      'invalid form fields are rejected before any API call',
      build: () {
        api = MockLsaApiClient(scenario: MockApiScenario.valid);
        return buildBloc(api: api, quarantineLog: QuarantineLog());
      },
      act: (bloc) {
        final badPayload = VerificationPayload(
          fullName: '',
          lsaId: '',
          email: 'not-an-email',
          gradeLevel: '',
          predecessorId: 'PRED-001',
        );
        bloc.add(VerificationSubmitted(payload: badPayload));
      },
      expect: () => [isA<VerificationSubmitting>(), isA<VerificationRejected>()],
      verify: (bloc) => expect(api.submitCount, 0),
    );
  });
}
