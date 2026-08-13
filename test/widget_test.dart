import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lsa/features/profile_verification/application/verification_bloc.dart';
import 'package:lsa/features/profile_verification/data/mock_lsa_api_client.dart';
import 'package:lsa/features/profile_verification/domain/services/compliance_processor.dart';
import 'package:lsa/features/profile_verification/domain/services/logic_hash_generator.dart';
import 'package:lsa/features/profile_verification/domain/services/payload_validator.dart';
import 'package:lsa/features/profile_verification/domain/services/predecessor_guard.dart';
import 'package:lsa/features/profile_verification/domain/services/quarantine_log.dart';
import 'package:lsa/features/profile_verification/domain/services/trace_id_generator.dart';
import 'package:lsa/main.dart';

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

void main() {
  Future<MockLsaApiClient> pumpApp(WidgetTester tester) async {
    final api = MockLsaApiClient();
    final quarantineLog = QuarantineLog();
    await tester.pumpWidget(
      LsaApp(bloc: buildBloc(api: api, quarantineLog: quarantineLog), api: api, quarantineLog: quarantineLog),
    );
    return api;
  }

  testWidgets('scaffold renders the verification form', (tester) async {
    await pumpApp(tester);
    expect(find.text('LSA Profile Verification'), findsOneWidget);
    expect(find.byKey(const Key('full_name_field')), findsOneWidget);
    expect(find.byKey(const Key('predecessor_field')), findsOneWidget);
  });

  testWidgets('A · valid submission succeeds and sends trace_id / logic_hash headers',
      (tester) async {
    final api = await pumpApp(tester);

    await tester.ensureVisible(find.byKey(const Key('submit_button')));
    await tester.tap(find.byKey(const Key('submit_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Profile verified'), findsOneWidget);
    expect(api.submitCount, 1);
    expect(api.requests.single.headers.keys, containsAll(['trace_id', 'logic_hash']));
    expect(api.requests.single.payload['predecessor_id'], 'PRED-001');
  });

  testWidgets('B · missing lineage is rejected and the API is never called', (tester) async {
    final api = await pumpApp(tester);

    await tester.enterText(find.byKey(const Key('predecessor_field')), '');
    await tester.ensureVisible(find.byKey(const Key('submit_button')));
    await tester.tap(find.byKey(const Key('submit_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('API NOT called'), findsOneWidget);
    expect(api.submitCount, 0);
  });

  testWidgets('C · fail-closed scenario quarantines data and stops execution', (tester) async {
    final api = await pumpApp(tester);

    await tester.ensureVisible(find.text('C · Fail-closed'));
    await tester.tap(find.text('C · Fail-closed'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('submit_button')));
    await tester.tap(find.byKey(const Key('submit_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('data quarantined'), findsWidgets);
    expect(api.submitCount, 1);
    expect(find.textContaining('Quarantine log (1)'), findsOneWidget);
  });
}