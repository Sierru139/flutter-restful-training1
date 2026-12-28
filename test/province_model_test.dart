import 'package:flutter_test/flutter_test.dart';
import 'package:restful_api_lab/models/province.dart';

void main() {
  test('Province.fromJson reads region fields with numeric coordinates', () {
    final province = Province.fromJson({
      'id': '32',
      'code': '32',
      'name': 'JAWA BARAT',
      'alt_name': 'Jawa Barat',
      'lat': -6.914744,
      'lng': 107.609811,
      'is_active': 1,
    });

    expect(province.id, '32');
    expect(province.code, '32');
    expect(province.name, 'JAWA BARAT');
    expect(province.alternateName, 'Jawa Barat');
    expect(province.latitude, -6.914744);
    expect(province.longitude, 107.609811);
    expect(province.isActive, isTrue);
  });

  test('Province handles missing and string coordinate values', () {
    final province = Province.fromJson({'id': '33', 'lat': '-7.1'});

    expect(province.code, '33');
    expect(province.latitude, -7.1);
    expect(province.longitude, isNull);
    expect(province.name, isEmpty);
    expect(province.isActive, isFalse);
  });
}
