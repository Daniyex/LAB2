import 'package:flutter/foundation.dart';
import 'trip.dart';
import 'trip_repository.dart';

class TripsModel extends ChangeNotifier {
  TripsModel(this.repository);
  final TripRepository repository;
  bool loading = false;
  String? error;
  List<Trip> items = [];
  String filter = 'All';

  List<Trip> get filteredItems => filter == 'All'
      ? List.unmodifiable(items)
      : items.where((item) => item.status == filter).toList();

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await repository.getAll();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> save(Trip trip) async {
    loading = true;
    notifyListeners();
    try {
      final saved = trip.id.isEmpty
          ? await repository.create(trip)
          : await repository.update(trip);
      final index = items.indexWhere((item) => item.id == saved.id);
      if (index < 0) {
        items = [...items, saved];
      } else {
        final copy = [...items];
        copy[index] = saved;
        items = copy;
      }
      error = null;
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    loading = true;
    notifyListeners();
    try {
      await repository.delete(id);
      items = items.where((item) => item.id != id).toList();
      error = null;
    } catch (e) {
      error = e.toString();
      rethrow;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void setFilter(String value) {
    filter = value;
    notifyListeners();
  }
}
