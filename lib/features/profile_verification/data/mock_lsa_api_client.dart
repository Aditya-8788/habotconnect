import '../domain/models/api_request.dart';
import '../domain/models/compliance_check.dart';
import '../domain/models/verification_result.dart';
import 'lsa_api_client.dart';

enum MockApiScenario { valid, complianceNull, complianceInvalid, serverError }

class MockLsaApiClient implements LsaApiClient {
  MockLsaApiClient({this.scenario = MockApiScenario.valid, this.delay = Duration.zero});

  MockApiScenario scenario;
  final Duration delay;

  int submitCount = 0;
  final List<ApiRequest> requests = [];

  @override
  Future<VerificationResult?> submit(ApiRequest request) async {
    submitCount++;
    requests.add(request);
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    switch (scenario) {
      case MockApiScenario.valid:
        return const VerificationResult(verified: true, compliance: ComplianceCheck.approved);
      case MockApiScenario.complianceNull:
        return const VerificationResult(verified: false, compliance: null);
      case MockApiScenario.complianceInvalid:
        return const VerificationResult(
          verified: false,
          compliance: ComplianceCheck.denied('Policy 17: score below threshold'),
        );
      case MockApiScenario.serverError:
        return null;
    }
  }
}