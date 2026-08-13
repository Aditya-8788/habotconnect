import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/models/api_request.dart';
import '../domain/models/compliance_check.dart';
import '../domain/models/verification_result.dart';
import 'lsa_api_client.dart';

class HttpLsaApiClient implements LsaApiClient {
  HttpLsaApiClient({http.Client? client, this.baseUrl = 'https://httpbin.org/post'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  @override
  Future<VerificationResult?> submit(ApiRequest request) async {
    try {
      final response = await _client.post(
        Uri.parse(baseUrl),
        headers: request.headers,
        body: jsonEncode(request.payload),
      );
      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final payload = (body['json'] ?? body) as Map<String, dynamic>;
      final compliance = payload['compliance'];
      return VerificationResult(
        verified: payload['verified'] as bool? ?? false,
        compliance: compliance is Map<String, dynamic>
            ? ComplianceCheck.fromJson(compliance)
            : (compliance == null ? null : ComplianceCheck.denied('Malformed compliance field')),
      );
    } catch (_) {
      return null;
    }
  }
}