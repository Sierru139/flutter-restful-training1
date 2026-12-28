import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restful_api_lab/services/api_service.dart';

void main() {
  group('Province ApiService GET', () {
    test('fetchProvinces requests province list and parses its data envelope',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/wilayah/provinsi');
        expect(request.url.queryParameters, {'page': '1', 'per_page': '100'});
        expect(request.headers['x-api-key'], 'test-api-key');
        expect(request.headers['accept'], 'application/json');
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': '32',
                'code': '32',
                'name': 'JAWA BARAT',
                'alt_name': 'Jawa Barat',
                'lat': -6.914744,
                'lng': 107.609811,
                'is_active': 1,
              },
              {
                'id': '31',
                'code': '31',
                'name': 'DKI JAKARTA',
                'alt_name': 'DKI Jakarta',
                'lat': -6.2,
                'lng': 106.8,
                'is_active': 1,
              },
            ],
            'meta': {
              'total': 38,
              'page': 1,
              'per_page': 100,
              'total_pages': 1,
            },
          }),
          200,
        );
      });
      final api = ApiService(
        client: mockClient,
        apiKey: 'test-api-key',
        useBackgroundIsolate: false,
      );

      final provinces = await api.fetchProvinces();

      expect(provinces, hasLength(2));
      expect(provinces.first.name, 'JAWA BARAT');
      expect(provinces.first.alternateName, 'Jawa Barat');
      expect(provinces.first.latitude, -6.914744);
      expect(provinces.first.longitude, 107.609811);
      expect(api.logs.single.method, 'GET');
      expect(api.logs.single.statusCode, 200);
    });

    test('fetchProvinces reports missing or invalid API key', () async {
      final mockClient = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'message': 'Unauthorized'},
          }),
          401,
        ),
      );
      final api = ApiService(
        client: mockClient,
        apiKey: 'invalid-key',
        useBackgroundIsolate: false,
      );

      await expectLater(
        api.fetchProvinces(),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 401)
              .having((error) => error.message, 'message', contains('API key')),
        ),
      );
      expect(api.logs.single.isError, isTrue);
    });

    test('fetchProvinces reports an invalid data envelope', () async {
      final api = ApiService(
        client: MockClient(
          (_) async => http.Response(jsonEncode({'items': []}), 200),
        ),
        apiKey: 'test-api-key',
        useBackgroundIsolate: false,
      );

      await expectLater(api.fetchProvinces(), throwsA(isA<ApiException>()));
    });
  });
}
