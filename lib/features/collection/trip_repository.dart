// ignore_for_file: curly_braces_in_flow_control_structures

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> getAll();
  Future<Trip> getById(String id);
  Future<Trip> create(Trip trip);
  Future<Trip> update(Trip trip);
  Future<void> delete(String id);
}

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this.client, {required this.path});
  final ApiClient client;
  final String path;

  Map<String, dynamic> _map(dynamic value) {
    if (value is! Map<String, dynamic>) {
      throw const BadResponseException('Trip response is not an object');
    }
    try {
      return value;
    } on FormatException catch (error) {
      throw BadResponseException('Trip field error: $error');
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    final result = await client.get(path);
    if (result is! List)
      throw const BadResponseException('Trips response is not a list');
    return result.map((e) => Trip.fromJson(_map(e))).toList();
  }

  @override
  Future<Trip> getById(String id) =>
      client.get('$path/$id').then((value) => Trip.fromJson(_map(value)));

  @override
  Future<Trip> create(Trip trip) => client
      .post(path, trip.toJson())
      .then((value) => Trip.fromJson(_map(value)));

  @override
  Future<Trip> update(Trip trip) => client
      .put('$path/${trip.id}', trip.toJson())
      .then((value) => Trip.fromJson(_map(value)));

  @override
  Future<void> delete(String id) async {
    await client.delete('$path/$id');
  }
}

class FakeTripRepository implements TripRepository {
  FakeTripRepository({this.shouldFail = false});
  final bool shouldFail;
  final List<Trip> _items = [];

  void _check() {
    if (shouldFail) throw const NoConnectionException();
  }

  @override
  Future<List<Trip>> getAll() async {
    _check();
    return List.unmodifiable(_items);
  }

  @override
  Future<Trip> getById(String id) async {
    _check();
    return _items.firstWhere((item) => item.id == id);
  }

  @override
  Future<Trip> create(Trip trip) async {
    _check();
    final created =
        trip.copyWith(id: DateTime.now().microsecondsSinceEpoch.toString());
    _items.add(created);
    return created;
  }

  @override
  Future<Trip> update(Trip trip) async {
    _check();
    final index = _items.indexWhere((item) => item.id == trip.id);
    if (index < 0) throw const NotFoundException();
    _items[index] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    _items.removeWhere((item) => item.id == id);
  }
}
