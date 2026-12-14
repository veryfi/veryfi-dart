//Veryfi imports
import 'package:veryfi_dart/src/exception/veryfi_exception.dart';
import 'package:veryfi_dart/src/constants/constants.dart';
import 'package:veryfi_dart/src/model/veryfi_credentials.dart';
import 'package:veryfi_dart/src/network/bearer_route_guard.dart';

//Dart imports
import 'dart:convert';

//Third party imports
import 'package:http/http.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

enum HTTPMethod { get, post, put, delete }

class NetworkRequestManager {
  final VeryfiCredentials credentials;
  final String apiVersion;
  final baseUrl = 'api.veryfi.com';
  var httpClient = http.Client();

  /// Throws an [ArgumentError] if [credentials] use a client-scoped (`vrfk_`)
  /// key with an [apiVersion] other than `v8`.
  NetworkRequestManager(this.credentials, this.apiVersion) {
    if (credentials.isClientScopedKey && apiVersion != 'v8') {
      throw ArgumentError.value(apiVersion, 'apiVersion',
          'Client-scoped (vrfk_) API keys only work with API v8');
    }
  }

  /// API request.
  ///
  /// Returns a [Map] with the response of the http request to the API
  /// using the [method] [path] [queryItems] and [body].
  /// to build and perform the request.
  ///
  /// Throws an [ArgumentError] without sending anything if the credentials
  /// use a client-scoped (`vrfk_`) key and the route doesn't accept them.
  Future<Map<String, dynamic>> request(HTTPMethod method, String path,
      {Map<String, dynamic>? queryItems, Map<String, dynamic>? body}) async {
    var encodedPath = "api/$apiVersion/partner/$path";
    if (credentials.isClientScopedKey) {
      final refused =
          bearerRefusedRoute(method.name.toUpperCase(), '/$encodedPath');
      if (refused != null) {
        throw ArgumentError.value(path, 'path',
            'Client-scoped (vrfk_) API keys can\'t call $refused');
      }
    }
    final headers = getHeaders(body ?? {});
    final url = Uri.https(baseUrl, encodedPath, queryItems);
    switch (method) {
      case HTTPMethod.get:
        final getResponse = await httpClient.get(url, headers: headers);
        return processResponse(getResponse);
      case HTTPMethod.post:
        final postResponse = await httpClient.post(url,
            headers: headers, body: jsonEncode(body));
        return processResponse(postResponse);
      case HTTPMethod.put:
        final putResponse =
            await httpClient.put(url, headers: headers, body: jsonEncode(body));
        return processResponse(putResponse);
      case HTTPMethod.delete:
        final deleteResponse = await httpClient.delete(url, headers: headers);
        return processResponse(deleteResponse);
    }
  }

  /// Process response.
  ///
  /// Returns a [Map] if the response has a valid status code.
  /// available API paths.
  /// Throws a [VeryfiException] if there is an error.
  Map<String, dynamic> processResponse(Response response) {
    // The API sends JSON without a charset in the Content-Type header, and
    // `response.body` would then decode it as Latin-1. JSON is always UTF-8.
    final Map<String, dynamic> json =
        jsonDecode(utf8.decode(response.bodyBytes, allowMalformed: true));
    if (response.statusCode == 200 || response.statusCode == 201) {
      return json;
    } else {
      throw VeryfiException(
          APIError.serverError, response.statusCode, json.toString());
    }
  }

  /// Get headers.
  ///
  /// Returns a [Map] containing the headers needed to authenticate the http
  /// requests to the Veryfi API using the credentials and the [params].
  Map<String, String> getHeaders(Map<String, dynamic> params) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final signature = generateSignature(params);
    final headers = {
      'User-Agent': 'Veryfi-Dart/${Constants.packageVersion}',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Client-Id': credentials.clientId,
      'Authorization': credentials.authorizationHeader,
      'X-Veryfi-Request-Timestamp': timestamp.toString(),
      'X-Veryfi-Request-Signature': signature
    };
    return headers;
  }

  /// Generate signature.
  ///
  /// Returns a [String] containing the signature from the [params]
  /// used to sign the http requests to the Veryfi API.
  String generateSignature(Map<String, dynamic> params) {
    Map<String, dynamic> rawParams = Map<String, dynamic>.from(params);
    List<int> messageBytes = utf8.encode(jsonEncode(rawParams));
    List<int> key = utf8.encode(credentials.clientSecret);
    Hmac hmac = Hmac(sha256, key);
    Digest digest = hmac.convert(messageBytes);
    return base64.encode(digest.bytes);
  }

  void injectMockHttpClient(http.Client client) {
    if (Constants.mockHttpForTesting) {
      httpClient = client;
    }
  }
}
