import '../domain/models/api_request.dart';
import '../domain/models/verification_result.dart';

abstract interface class LsaApiClient {
  Future<VerificationResult?> submit(ApiRequest request);
}