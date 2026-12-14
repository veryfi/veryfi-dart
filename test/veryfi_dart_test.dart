//Veryfi imports
import 'package:veryfi_dart/src/constants/constants.dart';
import 'package:veryfi_dart/src/exception/veryfi_exception.dart';
import 'package:veryfi_dart/src/model/add_line_item.dart';
import 'package:veryfi_dart/src/model/update_line_item.dart';
import 'package:veryfi_dart/src/network/bearer_route_guard.dart';
import 'package:veryfi_dart/src/network/network_request_manager.dart';
import 'package:veryfi_dart/veryfi_dart.dart';
import 'veryfi_dart_test.mocks.dart';

//Dart imports
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:math';

//Third party imports
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:http/http.dart' as http;

//Test imports
import 'package:test/test.dart';

@GenerateMocks([http.Client])
void main() {
  const int documentId = 125661908;
  const int lineItemId = 190399931;
  const String clientId = 'clientId';
  const String clientSecret = 'clientSecret';
  const String username = 'username';
  const String apiKey = 'apiKey';
  const mockResponses = Constants
      .mockHttpForTesting; //Disable in Constants.dart if you want to test with your credentials
  VeryfiDart veryfiDart = VeryfiDart(clientId, clientSecret, username, apiKey);

  group("Document -> ", () {
    test('Test GET Documents', () async {
      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/getDocuments.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.get(any, headers: anyNamed('headers')))
            .thenAnswer((_) => Future(() => response));
      }
      await veryfiDart.getDocuments().then(
        (response) {
          assert(response.length >= 2);
        },
      ).catchError((error) {
        assert(false);
      });
    });

    test('Test GET Document by id', () async {
      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/getDocument.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.get(any, headers: anyNamed('headers')))
            .thenAnswer((_) => Future(() => response));
      }
      await veryfiDart.getDocumentById(documentId.toString()).then(
        (response) {
          if (mockResponses) {
            assert(response.length >= 2);
          } else {
            expect(response['id'], documentId);
          }
        },
      ).catchError((error) {
        assert(false);
      });
    });

    test('Test DELETE Document', () async {
      var documentIdToDelete = '';
      if (mockResponses) {
        final String rawProcessResponse =
            await File('test/resources/processDocument.json').readAsString();
        final http.Response processResponse =
            http.Response(rawProcessResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.post(any,
                headers: anyNamed('headers'), body: anyNamed('body')))
            .thenAnswer((_) => Future(() => processResponse));
      }
      await veryfiDart
          .processDocumentFromURL(
              fileUrl:
                  'https://raw.githubusercontent.com/veryfi/veryfi-python/master/tests/assets/receipt_public.jpg')
          .then(
        (response) {
          assert(response['id'] != null);
          assert(response['id'] != '');
          documentIdToDelete = response['id'].toString();
        },
      ).catchError((error) {
        assert(false);
      });

      if (documentIdToDelete != '') {
        if (mockResponses) {
          final String rawDeleteResponse =
              await File('test/resources/deleteDocument.json').readAsString();
          final http.Response deleteResponse =
              http.Response(rawDeleteResponse, 200);
          final mockClient = MockClient();
          veryfiDart.injectMockHttpClient(mockClient);
          when(mockClient.delete(any, headers: anyNamed('headers')))
              .thenAnswer((_) => Future(() => deleteResponse));
        }
        await veryfiDart.deleteDocument(documentIdToDelete).then(
          (response) {
            assert(response.length >= 2);
          },
        ).catchError((error) {
          assert(false);
        });
      }
    });

    test('Test PUT Document', () async {
      Random random = Random();
      int randomNumber = random.nextInt(999);
      final Map<String, dynamic> body = {'notes': 'Test $randomNumber'};

      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/updateDocument.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.put(any,
                headers: anyNamed('headers'), body: anyNamed('body')))
            .thenAnswer((_) => Future(() => response));
      }

      await veryfiDart.updateDocument(documentId.toString(), body).then(
        (response) {
          if (mockResponses) {
            assert(response.length >= 2);
          } else {
            expect(response['notes'], 'Test $randomNumber');
          }
        },
      ).catchError((error) {
        assert(false);
      });
    });

    test('Test POST Document with URL', () async {
      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/processDocument.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.post(any,
                headers: anyNamed('headers'), body: anyNamed('body')))
            .thenAnswer((_) => Future(() => response));
      }

      await veryfiDart
          .processDocumentFromURL(
              fileUrl:
                  'https://raw.githubusercontent.com/veryfi/veryfi-python/master/tests/assets/receipt_public.jpg')
          .then(
        (response) {
          expect(response['vendor']['name'].toString().toLowerCase(),
              'walgreens');
        },
      ).catchError((error) {
        assert(false);
      });
    });

    test('Test POST Document with File', () async {
      final File file = File('test/resources/receipt.jpg');
      const fileName = 'receipt.jpg';
      final Uint8List imageData = file.readAsBytesSync();
      String fileData = base64Encode(imageData);

      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/processDocument.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.post(any,
                headers: anyNamed('headers'), body: anyNamed('body')))
            .thenAnswer((_) => Future(() => response));
      }

      await veryfiDart.processDocument(fileName, fileData).then(
        (response) {
          expect(response['vendor']['name'].toString().toLowerCase(),
              'walgreens');
        },
      ).catchError((error) {
        assert(false);
      });
    });
  });

  group("Thinking -> ", () {
    const receiptUrl =
        'https://raw.githubusercontent.com/veryfi/veryfi-python/master/tests/assets/receipt_public.jpg';

    /// Runs [call] against a mocked http client and returns the JSON body sent.
    Future<Map<String, dynamic>> sentBody(
        Future<Map<String, dynamic>> Function(VeryfiDart client) call) async {
      final String rawResponse =
          await File('test/resources/processDocument.json').readAsString();
      final mockClient = MockClient();
      final client = VeryfiDart(clientId, clientSecret, username, apiKey);
      client.injectMockHttpClient(mockClient);
      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) => Future(() => http.Response(rawResponse, 200)));
      await call(client);
      final captured = verify(mockClient.post(any,
              headers: anyNamed('headers'), body: captureAnyNamed('body')))
          .captured;
      return jsonDecode(captured.single as String) as Map<String, dynamic>;
    }

    for (final mode in ['light', 'deep']) {
      test('Test POST Document with File sends thinking $mode', () async {
        final body = await sentBody((client) =>
            client.processDocument('receipt.jpg', 'ZGF0YQ==', thinking: mode));
        expect(body['thinking'], mode);
      }, skip: !mockResponses);

      test('Test POST Document with URL sends thinking $mode', () async {
        final body = await sentBody((client) => client
            .processDocumentFromURL(fileUrl: receiptUrl, thinking: mode));
        expect(body['thinking'], mode);
      }, skip: !mockResponses);
    }

    test('Test POST Document with File without thinking', () async {
      final body = await sentBody(
          (client) => client.processDocument('receipt.jpg', 'ZGF0YQ=='));
      expect(body.containsKey('thinking'), isFalse);
    }, skip: !mockResponses);

    test('Test POST Document with URL without thinking', () async {
      final body = await sentBody(
          (client) => client.processDocumentFromURL(fileUrl: receiptUrl));
      expect(body.containsKey('thinking'), isFalse);
    }, skip: !mockResponses);
  });

  group("Authorization -> ", () {
    const bearerKey = 'vrfk_abc123';

    test('Test legacy key sends apikey header', () {
      final client = VeryfiDart(clientId, clientSecret, username, apiKey);
      final headers = client.getHeaders({});
      expect(headers['Authorization'], 'apikey $username:$apiKey');
      expect(headers['Client-Id'], clientId);
      expect(
          headers['X-Veryfi-Request-Signature'], client.generateSignature({}));
    });

    test('Test vrfk_ key sends Bearer header without username', () {
      final client = VeryfiDart(clientId, clientSecret, null, bearerKey);
      final headers = client.getHeaders({});
      expect(headers['Authorization'], 'Bearer $bearerKey');
      expect(headers['Client-Id'], clientId);
      expect(
          headers['X-Veryfi-Request-Signature'], client.generateSignature({}));
    });

    test('Test vrfk_ key ignores a username', () {
      final client = VeryfiDart(clientId, clientSecret, username, bearerKey);
      expect(client.getHeaders({})['Authorization'], 'Bearer $bearerKey');
    });

    test('Test withClientScopedKey sends Bearer header', () {
      final client =
          VeryfiDart.withClientScopedKey(clientId, clientSecret, bearerKey);
      final headers = client.getHeaders({});
      expect(headers['Authorization'], 'Bearer $bearerKey');
      expect(headers['Client-Id'], clientId);
    });

    test('Test vrfk_ not at the start is a legacy key', () {
      const key = 'xvrfk_abc123';
      final client = VeryfiDart(clientId, clientSecret, username, key);
      expect(client.getHeaders({})['Authorization'], 'apikey $username:$key');
    });

    test('Test vrfk_ key with API v7 throws', () {
      expect(
          () => VeryfiDart(clientId, clientSecret, null, bearerKey,
              apiVersion: 'v7'),
          throwsArgumentError);
      expect(
          () => VeryfiDart.withClientScopedKey(
              clientId, clientSecret, bearerKey,
              apiVersion: 'v7'),
          throwsArgumentError);
    });

    test('Test vrfk_ key with API v8 works', () {
      final client =
          VeryfiDart(clientId, clientSecret, null, bearerKey, apiVersion: 'v8');
      expect(client.apiVersion, 'v8');
      expect(client.getHeaders({})['Authorization'], 'Bearer $bearerKey');
    });

    test('Test legacy key with API v7 works', () {
      final client = VeryfiDart(clientId, clientSecret, username, apiKey,
          apiVersion: 'v7');
      expect(client.apiVersion, 'v7');
      expect(
          client.getHeaders({})['Authorization'], 'apikey $username:$apiKey');
    });

    test('Test legacy key without username throws', () {
      expect(() => VeryfiDart(clientId, clientSecret, null, apiKey),
          throwsArgumentError);
      expect(
          () => VeryfiDart.withClientScopedKey(clientId, clientSecret, apiKey),
          throwsArgumentError);
    });
  });

  group("Bearer route guard -> ", () {
    const bearerKey = 'vrfk_abc123';

    MockClient okClient() {
      final mockClient = MockClient();
      final ok = http.Response('{"ok": true}', 200);
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => ok);
      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => ok);
      when(mockClient.put(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async => ok);
      when(mockClient.delete(any, headers: anyNamed('headers')))
          .thenAnswer((_) async => ok);
      return mockClient;
    }

    test('Test refused routes are matched by method and template', () {
      expect(bearerRefusedRoute('GET', '/api/v8/partner/ocr-counts'),
          'GET /api/v8/partner/ocr-counts');
      expect(bearerRefusedRoute('DELETE', '/api/v8/partner/client-keys/42/'),
          'DELETE /api/v8/partner/client-keys/{id}');
      expect(bearerRefusedRoute('DELETE', '/api/v8/partner/tags/7'),
          'DELETE /api/v8/partner/tags/{tag_id}');
      expect(bearerRefusedRoute('GET', '/api/v8/partner/parse/mcp'),
          'GET /api/v8/partner/parse/mcp');
    });

    test('Test routes that accept Bearer keys are not refused', () {
      for (final route in [
        'GET /api/v8/partner/documents',
        'POST /api/v8/partner/documents',
        'GET /api/v8/partner/documents/1',
        'PUT /api/v8/partner/documents/1/line-items/2',
        'DELETE /api/v8/partner/documents/1/line-items',
        'GET /api/v8/partner/documents/1/tax-lines',
        'POST /api/v8/partner/parse/mcp',
        'GET /api/v8/partner/documents/schema',
        'POST /api/v8/partner/documents/1/tags',
        'GET /api/v1/partner/settings/api-keys',
      ]) {
        final parts = route.split(' ');
        expect(bearerRefusedRoute(parts[0], parts[1]), isNull, reason: route);
      }
    });

    test('Test vrfk_ key fails before sending to a refused route', () async {
      final mockClient = okClient();
      final client = VeryfiDart(clientId, clientSecret, null, bearerKey);
      client.injectMockHttpClient(mockClient);

      await expectLater(client.request(HTTPMethod.get, 'ocr-counts'),
          throwsA(isA<ArgumentError>()));
      await expectLater(client.request(HTTPMethod.delete, 'client-keys/42/'),
          throwsA(isA<ArgumentError>()));
      await expectLater(client.request(HTTPMethod.get, 'tags'),
          throwsA(isA<ArgumentError>()));
      verifyZeroInteractions(mockClient);
    }, skip: !mockResponses);

    test('Test vrfk_ key sends to routes that accept it', () async {
      final mockClient = okClient();
      final client = VeryfiDart(clientId, clientSecret, null, bearerKey);
      client.injectMockHttpClient(mockClient);

      await client.getDocuments();
      await client.request(HTTPMethod.get, 'documents/1/tax-lines');
      await client.request(HTTPMethod.post, 'parse/mcp', body: {});
      await client.request(HTTPMethod.get, 'documents/schema');
      verify(mockClient.get(any, headers: anyNamed('headers'))).called(3);
      verify(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .called(1);
    }, skip: !mockResponses);

    test('Test legacy key still sends to routes refused for vrfk_', () async {
      final mockClient = okClient();
      final client = VeryfiDart(clientId, clientSecret, username, apiKey);
      client.injectMockHttpClient(mockClient);

      await client.request(HTTPMethod.get, 'ocr-counts');
      verify(mockClient.get(any, headers: anyNamed('headers'))).called(1);
    }, skip: !mockResponses);
  });

  group("Line items -> ", () {
    test('Test GET Document lineitems', () async {
      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/getDocumentLineItems.json')
                .readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.get(any, headers: anyNamed('headers')))
            .thenAnswer((_) => Future(() => response));
      }
      await veryfiDart.getDocumentLineItems(documentId.toString()).then(
        (response) {
          assert(response['line_items'] != null);
        },
      ).catchError((error) {
        assert(false);
      });
    });

    test('Test GET Lineitem', () async {
      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/getLineItem.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.get(any, headers: anyNamed('headers')))
            .thenAnswer((_) => Future(() => response));
      }
      await veryfiDart
          .getLineItem(documentId.toString(), lineItemId.toString())
          .then(
        (response) {
          assert(response.length >= 2);
          assert(response['id'] == lineItemId);
        },
      ).catchError((error) {
        assert(false);
      });
    });

    test('Test POST Lineitem', () async {
      final body = AddLineItem(20, 'Test', 44.0);
      body.sku = 'testsku';
      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/addLineItem.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.post(any,
                headers: anyNamed('headers'), body: anyNamed('body')))
            .thenAnswer((_) => Future(() => response));
      }
      await veryfiDart.addLineItem(documentId.toString(), body).then(
        (response) {
          if (mockResponses) {
            assert(response.length >= 2);
          } else {
            expect(response['total'], body.total);
            expect(response['description'], body.description);
          }
        },
      ).catchError((error) {
        assert(false);
      });
    });
    test('Test PUT Lineitem', () async {
      Random random = Random();
      int randomNumber = random.nextInt(999);
      final body = UpdateLineItem();
      body.description = 'Test $randomNumber';

      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/updateLineItem.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.put(any,
                headers: anyNamed('headers'), body: anyNamed('body')))
            .thenAnswer((_) => Future(() => response));
      }
      await veryfiDart
          .updateLineItem(documentId.toString(), lineItemId.toString(), body)
          .then(
        (response) {
          if (mockResponses) {
            assert(response.length >= 2);
          } else {
            expect(response['id'], lineItemId);
            expect(response['description'], body.description);
          }
        },
      ).catchError((error) {
        assert(false);
      });
    });

    test('Test DELETE Document line items', () async {
      var documentIdToDelete = '';
      if (mockResponses) {
        final String rawProcessResponse =
            await File('test/resources/processDocument.json').readAsString();
        final http.Response processResponse =
            http.Response(rawProcessResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.post(any,
                headers: anyNamed('headers'), body: anyNamed('body')))
            .thenAnswer((_) => Future(() => processResponse));
      }
      await veryfiDart
          .processDocumentFromURL(
              fileUrl:
                  'https://raw.githubusercontent.com/veryfi/veryfi-python/master/tests/assets/receipt_public.jpg')
          .then(
        (response) {
          assert(response['id'] != null);
          assert(response['id'] != '');
          documentIdToDelete = response['id'].toString();
        },
      ).catchError((error) {
        assert(false);
      });

      if (documentIdToDelete != '') {
        if (mockResponses) {
          final String rawDeleteResponse =
              await File('test/resources/deleteDocumentLineItems.json')
                  .readAsString();
          final http.Response deleteResponse =
              http.Response(rawDeleteResponse, 200);
          final mockClient = MockClient();
          veryfiDart.injectMockHttpClient(mockClient);
          when(mockClient.delete(any, headers: anyNamed('headers')))
              .thenAnswer((_) => Future(() => deleteResponse));
        }
        await veryfiDart.deleteDocumentLineItems(documentIdToDelete).then(
          (response) {
            assert(response.length >= 2);
          },
        ).catchError((error) {
          assert(false);
        });
      }
    });

    test('Test DELETE LineItem', () async {
      var lineItemIdToDelete = 0;
      final body = AddLineItem(20, 'Test', 44.4);
      body.sku = 'testsku';
      if (mockResponses) {
        final String rawResponse =
            await File('test/resources/addLineItem.json').readAsString();
        final http.Response response = http.Response(rawResponse, 200);
        final mockClient = MockClient();
        veryfiDart.injectMockHttpClient(mockClient);
        when(mockClient.post(any,
                headers: anyNamed('headers'), body: anyNamed('body')))
            .thenAnswer((_) => Future(() => response));
      }
      await veryfiDart.addLineItem(documentId.toString(), body).then(
        (response) {
          lineItemIdToDelete = response['id'];
        },
      ).catchError((error) {
        assert(false);
      });

      if (lineItemIdToDelete != 0) {
        if (mockResponses) {
          final String rawDeleteResponse =
              await File('test/resources/deleteDocumentLineItems.json')
                  .readAsString();
          final http.Response deleteResponse =
              http.Response(rawDeleteResponse, 200);
          final mockClient = MockClient();
          veryfiDart.injectMockHttpClient(mockClient);
          when(mockClient.delete(any, headers: anyNamed('headers')))
              .thenAnswer((_) => Future(() => deleteResponse));
        }
        await veryfiDart
            .deleteLineitem(
                documentId.toString(), lineItemIdToDelete.toString())
            .then(
          (response) {
            assert(response.length >= 2);
          },
        ).catchError((error) {
          assert(false);
        });
      }
    });
  });

  group("Utils -> ", () {
    test('Test Exception', () async {
      const errorType = APIError.serverError;
      const statusCode = 500;
      const response = '{"error": "error"}';

      final exception = VeryfiException(errorType, statusCode, response);
      expect(exception.errorType, errorType);
      expect(exception.statusCode, statusCode);
      expect(exception.response, response);
    });

    test('Test Bad Credentials', () async {
      final veryfiDart =
          VeryfiDart('clientId', 'clientSecret', 'username', 'apiKey');
      await veryfiDart.getDocuments().then(
        (response) {
          assert(false);
        },
      ).catchError((error) {
        assert(true);
      });
    });

    test('Test Signature', () async {
      final veryfiDart =
          VeryfiDart('clientId', 'clientSecret', 'username', 'apiKey');
      final Map<String, dynamic> params = {};
      final signature = veryfiDart.generateSignature(params);
      assert(signature.isNotEmpty);
    });

    test('Test Add Line Item to Map', () async {
      final model = AddLineItem(20, 'desc', 44);
      final map = model.toMap();
      expect(model.order, map['order']);
      expect(model.description, map['description']);
      expect(model.total, map['total']);
    });

    test('Test Update Line Item to Map', () async {
      final model = UpdateLineItem();
      model.total = 20;
      final map = model.toMap();
      expect(model.total, map['total']);
      expect(null, map['order']);
      expect(null, map['description']);
    });

    test('Test non-ASCII response is decoded as UTF-8', () async {
      const name = 'Café مرحبا ١٢٣';
      final mockClient = MockClient();
      final client = VeryfiDart(clientId, clientSecret, username, apiKey);
      client.injectMockHttpClient(mockClient);
      // Like the API: JSON without a charset in the Content-Type header.
      final response = http.Response.bytes(
          utf8.encode(jsonEncode({
            'id': documentId,
            'vendor': {'name': name}
          })),
          200,
          headers: {'content-type': 'application/json'});
      when(mockClient.get(any, headers: anyNamed('headers')))
          .thenAnswer((_) => Future(() => response));

      final document = await client.getDocumentById('$documentId');

      expect(document['vendor']['name'], name);
    }, skip: !mockResponses);
  });
}
