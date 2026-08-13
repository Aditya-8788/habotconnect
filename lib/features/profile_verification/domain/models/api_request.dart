class ApiRequest {
  const ApiRequest({required this.payload, required this.headers});

  final Map<String, dynamic> payload;
  final Map<String, String> headers;
}