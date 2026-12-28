import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:restful_api_lab/main.dart';
import 'package:restful_api_lab/services/api_service.dart';

void main() {
  testWidgets('app loads the Indonesian province list using GET',
      (WidgetTester tester) async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/v1/wilayah/provinsi');
      expect(request.url.queryParameters, {'page': '1', 'per_page': '100'});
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
          ],
          'meta': {'total': 38, 'page': 1, 'per_page': 100, 'total_pages': 1},
        }),
        200,
      );
    });
    final api = ApiService(
      client: mockClient,
      apiKey: 'test-api-key',
      useBackgroundIsolate: false,
    );

    await tester.pumpWidget(RestfulApiLabApp(apiService: api));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Provinsi Indonesia'), findsOneWidget);
    expect(find.text('JAWA BARAT'), findsOneWidget);
    expect(find.text('Jawa Barat • Kode 32'), findsOneWidget);
    expect(find.textContaining('GET only'), findsOneWidget);
    expect(find.byIcon(Icons.public), findsOneWidget);
  });
}
