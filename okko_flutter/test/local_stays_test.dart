import 'package:flutter_test/flutter_test.dart';
import 'package:okko_flutter/services/local_stays_service.dart';

void main() {
  // Required for loading assets in flutter test environment
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocalStaysService loads all stays from JSON', () async {
    final stays = await LocalStaysService.loadAllStays();
    expect(stays, isNotEmpty);
    expect(stays.length, greaterThanOrEqualTo(4));
    expect(stays.first.name, isNotEmpty);
  });

  test('LocalStaysService filters nearby stays correctly', () async {
    final stays = await LocalStaysService.loadAllStays();
    expect(stays, isNotEmpty);

    // Query dynamically at the coordinates of the first stay to guarantee a match
    final double firstStayLat = stays.first.latitude;
    final double firstStayLon = stays.first.longitude;

    final nearby = await LocalStaysService.getNearbyStays(
      latitude: firstStayLat,
      longitude: firstStayLon,
      maxDistanceKm: 10.0,
    );
    expect(nearby, isNotEmpty);
    expect(nearby.map((s) => s.id), contains(stays.first.id));
    
    // Query at a location far away from the first stay (approx 500km away) to guarantee empty results
    final farAway = await LocalStaysService.getNearbyStays(
      latitude: firstStayLat + 5.0,
      longitude: firstStayLon + 5.0,
      maxDistanceKm: 10.0,
    );
    expect(farAway, isEmpty);
  });
}
