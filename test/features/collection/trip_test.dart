import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/collection/trip.dart';

void main() {
  test('Trip JSON round trip and derived duration', () {
    final trip = Trip(
      id: '1',
      countryName: 'Japan',
      countryCode: 'JPN',
      startDate: DateTime(2026, 6, 1),
      endDate: DateTime(2026, 6, 4),
      budget: 1200,
      notes: 'Tokyo',
      rating: 5,
      status: 'Planned',
    );
    final parsed = Trip.fromJson({...trip.toJson(), 'id': '1'});
    expect(parsed.countryName, 'Japan');
    expect(parsed.durationDays, 4);
  });

  test('Trip rejects wrong JSON types', () {
    expect(
      () => Trip.fromJson({'id': 3}),
      throwsFormatException,
    );
  });
}
