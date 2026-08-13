import 'package:flutter_test/flutter_test.dart';
import 'package:okko_flutter/services/sync_service.dart';

void main() {
  test('SyncService class compiles and syncUrl is configurable', () {
    expect(SyncService.syncUrl, isNotEmpty);
    
    // Verify syncUrl can be customized
    final originalUrl = SyncService.syncUrl;
    SyncService.syncUrl = 'https://api.myproject.com/stays.json';
    expect(SyncService.syncUrl, equals('https://api.myproject.com/stays.json'));
    
    // Restore
    SyncService.syncUrl = originalUrl;
  });
}
