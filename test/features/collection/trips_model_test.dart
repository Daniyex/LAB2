import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/collection/trip.dart';
import 'package:travel_planner/features/collection/trip_repository.dart';
import 'package:travel_planner/features/collection/trips_model.dart';

void main() {
  test('TripsModel loads fake data and creates item', () async {
    final model = TripsModel(FakeTripRepository());
    await model.load();
    expect(model.items, isEmpty);
    final trip = Trip(
      id: '',
      countryName: 'Japan',
      countryCode: 'JPN',
      startDate: DateTime(2026),
      endDate: DateTime(2026, 1, 3),
      budget: 500,
      notes: '',
      rating: 0,
      status: 'Planned',
    );
    await model.save(trip);
    expect(model.items.length, 1);
  });

  test('Fake repository can fail on demand', () async {
    final model = TripsModel(FakeTripRepository(shouldFail: true));
    await model.load();
    expect(model.error, isNotNull);
  });
}
