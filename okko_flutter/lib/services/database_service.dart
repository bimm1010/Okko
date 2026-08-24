import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/stay.dart';
import 'local_stays_service.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('okko.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
      onOpen: _seedDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Create stays table
    await db.execute('''
      CREATE TABLE stays (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        type TEXT NOT NULL,
        price TEXT NOT NULL,
        rating REAL NOT NULL,
        note TEXT NOT NULL,
        iconName TEXT NOT NULL,
        color TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL
      )
    ''');

    // Create metadata table
    await db.execute('''
      CREATE TABLE metadata (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Upgrade from v1 to v2: Create metadata table
      await db.execute('''
        CREATE TABLE metadata (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 5) {
      // Upgrade to v5: Clear old stale stays to force a fresh seed matching user location
      try {
        await db.delete('stays');
        await db.delete('metadata');
      } catch (_) {}
    }
  }

  Future _seedDB(Database db) async {
    // Check if database is already seeded
    final List<Map<String, dynamic>> maps = await db.query('stays');
    if (maps.isNotEmpty) {
      debugPrint('Database already seeded with ${maps.length} stays.');
      return;
    }

    debugPrint('Seeding database with static JSON stays...');
    try {
      final String jsonString = await rootBundle.loadString('assets/data/stays.json');
      final List<dynamic> jsonList = jsonDecode(jsonString);

      final Batch batch = db.batch();
      for (var item in jsonList) {
        batch.insert('stays', {
          'id': item['id'] ?? UniqueKey().toString(),
          'name': item['name'] ?? '',
          'location': item['location'] ?? '',
          'type': item['type'] ?? 'Hotel',
          'price': item['price'] ?? 'Contact',
          'rating': (item['rating'] as num?)?.toDouble() ?? 5.0,
          'note': item['note'] ?? '',
          'iconName': item['iconName'] ?? 'business',
          'color': item['color'] ?? '0xFF296EAB',
          'latitude': (item['latitude'] as num?)?.toDouble() ?? 0.0,
          'longitude': (item['longitude'] as num?)?.toDouble() ?? 0.0,
        });
      }
      await batch.commit(noResult: true);
      debugPrint('Database seeding completed successfully!');
    } catch (e) {
      debugPrint('Error seeding database: $e');
    }
  }

  Future<List<Stay>> getAllStays() async {
    if (kIsWeb) {
      return await LocalStaysService.loadAllStays();
    }
    try {
      final db = await instance.database;
      final List<Map<String, dynamic>> maps = await db.query('stays');

      return maps.map((map) {
        Color color = const Color(0xFF296EAB);
        if (map['color'] != null) {
          final String hexStr = map['color'].toString().replaceAll('#', '');
          final int? colorVal = int.tryParse(hexStr);
          if (colorVal != null) {
            color = Color(colorVal);
          }
        }

        return Stay(
          id: map['id'],
          name: map['name'],
          location: map['location'],
          type: map['type'],
          price: map['price'],
          rating: map['rating'],
          note: map['note'],
          iconName: map['iconName'],
          color: color,
          latitude: map['latitude'],
          longitude: map['longitude'],
          reviews: [],
        );
      }).toList();
    } catch (e) {
      return await LocalStaysService.loadAllStays();
    }
  }

  /// Calculates distance in Kilometers between two coordinates using Haversine formula
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double p = 0.017453292519943295; // Pi / 180
    final double a = 0.5 - cos((lat2 - lat1) * p) / 2 +
        cos(lat1 * p) * cos(lat2 * p) * (1 - cos((lon2 - lon1) * p)) / 2;
    final double clampedA = a.clamp(0.0, 1.0);
    return 12742 * asin(sqrt(clampedA)); // 2 * R where R = 6371 km
  }

  Future<List<Stay>> getNearbyStays({
    required double latitude,
    required double longitude,
    double maxDistanceKm = 10.0,
  }) async {
    final List<Stay> allStays = await getAllStays();
    final List<Stay> nearby = allStays.where((stay) {
      final double distance = _calculateDistance(
        latitude,
        longitude,
        stay.latitude,
        stay.longitude,
      );
      return distance <= maxDistanceKm;
    }).toList();

    nearby.sort((a, b) {
      final double distA = _calculateDistance(latitude, longitude, a.latitude, a.longitude);
      final double distB = _calculateDistance(latitude, longitude, b.latitude, b.longitude);
      return distA.compareTo(distB);
    });
    return nearby;
  }

  // Metadata Helpers
  Future<void> setMetadata(String key, String value) async {
    if (kIsWeb) return;
    try {
      final db = await instance.database;
      await db.insert(
        'metadata',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }

  Future<String?> getMetadata(String key) async {
    if (kIsWeb) return null;
    try {
      final db = await instance.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'metadata',
        where: 'key = ?',
        whereArgs: [key],
      );
      if (maps.isEmpty) return null;
      return maps.first['value'] as String?;
    } catch (_) {
      return null;
    }
  }

  // Bulk Overwrite Stays Table
  Future<void> overwriteStays(List<Stay> newStays) async {
    if (kIsWeb) return;
    try {
      final db = await instance.database;
      await db.transaction((txn) async {
        // Clear existing stays
        await txn.delete('stays');
        
        // Batch insert new stays
        final Batch batch = txn.batch();
        for (var stay in newStays) {
          batch.insert('stays', {
            'id': stay.id,
            'name': stay.name,
            'location': stay.location,
            'type': stay.type,
            'price': stay.price,
            'rating': stay.rating,
            'note': stay.note,
            'iconName': stay.iconName,
            'color': '0x${stay.color.toARGB32().toRadixString(16).toUpperCase()}',
            'latitude': stay.latitude,
            'longitude': stay.longitude,
          });
        }
        await batch.commit(noResult: true);
      });
    } catch (_) {}
  }
}
