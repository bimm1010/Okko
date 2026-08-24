import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../models/stay.dart';

class LocalStaysService {
  static const String _assetPath = 'assets/data/stays.json';

  /// Helper method to calculate distance in Kilometers between two coordinates using Haversine formula
  static double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double p = 0.017453292519943295; // Pi / 180
    final double a = 0.5 - cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    final double clampedA = a.clamp(0.0, 1.0);
    return 12742 * asin(sqrt(clampedA)); // 2 * R where R = 6371 km (Earth's radius)
  }

  /// Loads all stays from the local JSON asset
  static Future<List<Stay>> loadAllStays() async {
    try {
      final String jsonString = await rootBundle.loadString(_assetPath);
      final List<dynamic> jsonList = jsonDecode(jsonString);

      return jsonList.map((item) {
        // Parse Color from hex string
        Color color = const Color(0xFF296EAB);
        if (item['color'] != null) {
          final String hexStr = item['color'].toString().replaceAll('#', '');
          final int? colorVal = int.tryParse(hexStr);
          if (colorVal != null) {
            color = Color(colorVal);
          }
        }

        return Stay(
          id: item['id'] ?? UniqueKey().toString(),
          name: item['name'] ?? '',
          location: item['location'] ?? '',
          type: item['type'] ?? 'Hotel',
          price: item['price'] ?? 'Contact',
          rating: (item['rating'] as num?)?.toDouble() ?? 5.0,
          note: item['note'] ?? '',
          iconName: item['iconName'] ?? 'business',
          color: color,
          latitude: (item['latitude'] as num?)?.toDouble() ?? 0.0,
          longitude: (item['longitude'] as num?)?.toDouble() ?? 0.0,
          reviews: [], // Local data holds basic info; review list can be empty or mocked
        );
      }).toList();
    } catch (e) {
      debugPrint('Error loading stays from local JSON: $e');
      return [];
    }
  }

  /// Filters and returns stays that are within [maxDistanceKm] from the given [latitude] and [longitude]
  static Future<List<Stay>> getNearbyStays({
    required double latitude,
    required double longitude,
    double maxDistanceKm = 10.0,
  }) async {
    final List<Stay> allStays = await loadAllStays();
    
    // Filter by distance
    final List<Stay> nearby = allStays.where((stay) {
      final double distance = _calculateDistance(
        latitude,
        longitude,
        stay.latitude,
        stay.longitude,
      );
      return distance <= maxDistanceKm;
    }).toList();

    // Sort by distance (closest first)
    nearby.sort((a, b) {
      final double distA = _calculateDistance(latitude, longitude, a.latitude, a.longitude);
      final double distB = _calculateDistance(latitude, longitude, b.latitude, b.longitude);
      return distA.compareTo(distB);
    });

    return nearby;
  }
}
