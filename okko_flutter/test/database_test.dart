import 'package:flutter_test/flutter_test.dart';
import 'package:okko_flutter/services/database_service.dart';

void main() {
  test('DatabaseService singleton instance is not null', () {
    expect(DatabaseService.instance, isNotNull);
  });
}
