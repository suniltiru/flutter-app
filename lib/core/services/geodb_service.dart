import 'dart:convert';
import 'package:http/http.dart' as http;

class GeoDBService {
  static const String _baseUrl =
      'http://geodb-free-service.wirefreethought.com/v1/geo';

  static Future<List<City>> searchCities(String query, {int limit = 10}) async {
    try {
      if (query.length < 2) return [];

      final url = Uri.parse('$_baseUrl/cities').replace(queryParameters: {
        'namePrefix': query,
        'limit': limit.toString(),
        'orderBy': 'population',
        'sort': '-population',
        'countryIds': 'NL', // Focus on Netherlands
      });

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final cities = data['data'] as List;

        return cities.map((city) => City.fromJson(city)).toList();
      } else {
        print('GeoDB API error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('GeoDB search error: $e');
      return [];
    }
  }
}

class City {
  final int id;
  final String name;
  final String country;
  final String region;
  final double latitude;
  final double longitude;
  final int population;

  City({
    required this.id,
    required this.name,
    required this.country,
    required this.region,
    required this.latitude,
    required this.longitude,
    required this.population,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      country: json['country'] ?? '',
      region: json['region'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      population: json['population'] ?? 0,
    );
  }

  String get displayName => '$name, $region';
}

