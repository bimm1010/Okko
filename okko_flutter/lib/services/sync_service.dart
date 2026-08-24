import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'database_service.dart';
import '../models/stay.dart';

class SyncService {
  static const String _lastSyncKey = 'last_sync_time';
  
  // Default API host (supports local development)
  static String syncUrl = 'http://127.0.0.1:8000/api/stays';

  /// Checks if the last update was more than 7 days ago, and triggers a sync if needed.
  /// Set [forceSync] to true to bypass the 7-day interval check.
  static Future<bool> checkAndSync({bool forceSync = false}) async {
    try {
      final String? lastSyncStr = await DatabaseService.instance.getMetadata(_lastSyncKey);
      
      bool needsSync = forceSync;
      
      if (lastSyncStr == null) {
        needsSync = true;
      } else {
        final DateTime lastSyncTime = DateTime.parse(lastSyncStr);
        final DateTime now = DateTime.now();
        final Duration difference = now.difference(lastSyncTime);
        
        // Sync if last update was more than 7 days ago
        if (difference.inDays >= 7) {
          needsSync = true;
        }
      }

      if (needsSync) {
        debugPrint('Starting scheduled data sync (interval check)...');
        return await performSync();
      } else {
        debugPrint('Data is up-to-date. Last synced: $lastSyncStr');
        return false;
      }
    } catch (e) {
      debugPrint('Sync check failed: $e');
      return false;
    }
  }

  /// Performs the actual network request and updates the SQLite database
  static Future<bool> performSync() async {
    try {
      final response = await http.get(Uri.parse(syncUrl)).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is! List) {
          debugPrint('Sync API returned non-list response: $decoded');
          return false;
        }
        
        final List<dynamic> jsonList = decoded;
        List<Stay> newStays = jsonList.map((item) {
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
            reviews: [],
          );
        }).toList();

        if (newStays.isNotEmpty) {
          // Overwrite local stays in SQLite
          await DatabaseService.instance.overwriteStays(newStays);
          
          // Save the current sync timestamp
          await DatabaseService.instance.setMetadata(_lastSyncKey, DateTime.now().toIso8601String());
          debugPrint('SQLite database successfully synced and updated from remote API.');
          return true;
        }
      } else {
        debugPrint('HTTP Error during sync: ${response.statusCode} - ${response.body}');
      }
      return false;
    } catch (e) {
      debugPrint('Network sync failed: $e');
      return false;
    }
  }

  /// Crawls and fetches Google Maps / OSM stay places within 5km radius of user's GPS coordinates.
  static Future<List<Stay>> crawlNearbyStays(double lat, double lon, {double radiusKm = 5.0}) async {
    try {
      final Uri syncUri = Uri.parse(syncUrl);
      final String host = syncUri.hasPort ? '${syncUri.host}:${syncUri.port}' : syncUri.host;
      final String url = '${syncUri.scheme}://$host/api/crawl_nearby?lat=$lat&lon=$lon&radius_km=$radiusKm';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is! List) {
          debugPrint('Crawl API returned non-list response: $decoded');
          return [];
        }

        final List<dynamic> jsonList = decoded;
        return jsonList.map((item) {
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
            price: item['price'] ?? 'Liên hệ',
            rating: (item['rating'] as num?)?.toDouble() ?? 4.5,
            note: item['note'] ?? '',
            iconName: item['iconName'] ?? 'business',
            color: color,
            latitude: (item['latitude'] as num?)?.toDouble() ?? 0.0,
            longitude: (item['longitude'] as num?)?.toDouble() ?? 0.0,
            reviews: [],
          );
        }).toList();
      }
    } catch (e) {
      debugPrint('Network crawlNearbyStays failed: $e');
    }
    return [];
  }

  /// Calculates distance in Kilometers between two coordinates using Haversine formula
  static double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double p = 0.017453292519943295; // Pi / 180
    final double a = 0.5 - cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    final double clampedA = a.clamp(0.0, 1.0);
    return 12742 * asin(sqrt(clampedA)); // 2 * R where R = 6371 km
  }

  /// Fetches real lodging places (hotels, motels, hostels, guest houses) from OpenStreetMap Overpass API
  /// within a specified radius (in meters) of the given GPS coordinates.
  static Future<List<Stay>> fetchRealOsmStays(double lat, double lon, {double radiusMeters = 15000}) async {
    try {
      final query = '''
      [out:json][timeout:15];
      (
        node["tourism"~"hotel|guest_house|hostel|motel"](around:$radiusMeters, $lat, $lon);
        way["tourism"~"hotel|guest_house|hostel|motel"](around:$radiusMeters, $lat, $lon);
      );
      out center;
      ''';
      
      final response = await http.post(
        Uri.parse('https://overpass-api.de/api/interpreter'),
        body: {'data': query},
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final List<dynamic> elements = decoded['elements'] ?? [];
        
        List<Stay> stays = [];
        int count = 0;
        
        for (var element in elements) {
          if (count >= 30) break; // Limit to 30 results
          
          final tags = element['tags'] ?? {};
          final String name = tags['name'] ?? '';
          if (name.isEmpty) continue;
          
          final double stayLat = element['lat'] ?? element['center']?['lat'] ?? 0.0;
          final double stayLon = element['lon'] ?? element['center']?['lon'] ?? 0.0;
          if (stayLat == 0.0 || stayLon == 0.0) continue;
          
          final String osmType = tags['tourism'] ?? 'hotel';
          String stayType = 'Hotel';
          String iconName = 'business';
          Color color = const Color(0xFF296EAB);
          
          if (osmType == 'guest_house' || osmType == 'hostel') {
            stayType = 'Homestay';
            iconName = 'terrain';
            color = const Color(0xFF4F8F7A);
          } else if (osmType == 'motel') {
            stayType = 'Motel';
            iconName = 'hotel';
            color = const Color(0xFFBF6B47);
          }
          
          final String street = tags['addr:street'] ?? '';
          final String city = tags['addr:city'] ?? '';
          String address = 'Xung quanh vị trí của bạn';
          if (street.isNotEmpty) {
            address = street;
            if (city.isNotEmpty) {
              address += ', $city';
            }
          }
          
          final double distance = _calculateDistance(lat, lon, stayLat, stayLon);
          
          stays.add(Stay(
            id: 'osm_${element['id']}',
            name: name,
            location: 'Cách bạn ${distance.toStringAsFixed(1)} km • $address',
            type: stayType,
            price: 'Liên hệ',
            rating: 4.0 + (element['id'] % 10) / 10.0,
            note: tags['description'] ?? 'Địa điểm lưu trú thu thập từ OpenStreetMap.',
            iconName: iconName,
            color: color,
            latitude: stayLat,
            longitude: stayLon,
            reviews: [],
          ));
          count++;
        }
        return stays;
      } else {
        debugPrint('OSM API returned error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Error fetching stays from OSM Overpass: $e');
    }
    return [];
  }
}
