/// Data provinsi Indonesia dari endpoint wilayah API Indonesia.
class Province {
  const Province({
    required this.id,
    required this.code,
    required this.name,
    required this.alternateName,
    required this.latitude,
    required this.longitude,
    required this.isActive,
    required this.rawData,
  });

  final String id;
  final String code;
  final String name;
  final String alternateName;
  final double? latitude;
  final double? longitude;
  final bool isActive;
  final Map<String, dynamic> rawData;

  factory Province.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '');
    }

    return Province(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      alternateName: (json['alt_name'] ?? '').toString(),
      latitude: parseDouble(json['lat']),
      longitude: parseDouble(json['lng']),
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      rawData: Map<String, dynamic>.unmodifiable(json),
    );
  }
}

/// Ringkasan request HTTP untuk inspector di aplikasi.
class HttpLogEntry {
  const HttpLogEntry({
    required this.method,
    required this.url,
    required this.statusCode,
    required this.durationMs,
    required this.timestamp,
    required this.previewBody,
    this.isError = false,
  });

  final String method;
  final String url;
  final int statusCode;
  final int durationMs;
  final DateTime timestamp;
  final String previewBody;
  final bool isError;
}
