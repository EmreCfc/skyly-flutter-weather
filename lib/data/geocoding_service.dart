import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/retry.dart';
import 'dart:async';


class CityResult {
  final String name;
  final String country;
  final double lat;
  final double lon;

  Map<String, dynamic> toJson() => {
    'name': name,
    'country': country,
    'latitude': lat,
    'longitude': lon,
  };


  CityResult({
    required this.name,
    required this.country,
    required this.lat,
    required this.lon,
  });

  String get label => '$name, $country';

  factory CityResult.fromJson(Map<String, dynamic> j) {
    return CityResult(
      name: (j['name'] ?? '').toString(),
      country: (j['country'] ?? '').toString(),
      lat: (j['latitude'] as num).toDouble(),
      lon: (j['longitude'] as num).toDouble(),
    );
  }
}

class GeocodingService {
  GeocodingService({http.Client? client})
      : _client = RetryClient(
    client ?? http.Client(),
    retries: 3,
    when: (res) => res.statusCode >= 500,
    whenError: (e, st) =>
    e is SocketException || e is http.ClientException || e is TimeoutException,
  );

  final RetryClient _client;

  void dispose() => _client.close();

  Future<List<CityResult>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];

    final uri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': q,
        'count': '10',
        'language': 'en',
        'format': 'json',
      },
    );

    final res = await _client
        .get(
      uri,
      headers: const {
        'Accept': 'application/json',
        'User-Agent': 'Skyly/1.0 (Flutter)',
        'Connection': 'keep-alive',
      },
    )
        .timeout(const Duration(seconds: 10));

    if (res.statusCode != 200) {
      throw Exception('Geocoding failed (${res.statusCode}): ${res.body}');
    }

    final jsonMap = json.decode(res.body) as Map<String, dynamic>;
    final results = (jsonMap['results'] as List?) ?? const [];
    return results
        .map((e) => CityResult.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
