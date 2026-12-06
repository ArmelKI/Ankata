import 'package:ankata/demo/demo_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('demo responds with different departure and arrival cities', () async {
    final gateway = createDemoApi();
    final result =
        await gateway.searchLines(demoDestination, demoOrigin, '2026-12-10');
    final lines = result['lines'] as List;
    expect(lines.length, 2);
    expect(lines.first['origin_city'], demoDestination);
    expect(lines.first['destination_city'], demoOrigin);
    expect(lines.last['base_price'], 8500);
  });

  test('demo returns no unsupported trips and rejects booking attempts',
      () async {
    final gateway = createDemoApi();
    final result =
        await gateway.searchLines(demoOrigin, 'Koudougou', '2026-12-10');
    expect(result['lines'], isEmpty);
    await expectLater(gateway.createBooking({}), throwsA(anything));
  });
}
