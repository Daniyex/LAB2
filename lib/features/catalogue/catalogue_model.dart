import 'package:flutter/foundation.dart';
import 'country.dart';
import 'catalogue_repository.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this.repository);
  final CatalogueRepository repository;
  bool loading = false;
  String? error;
  bool stale = false;
  List<Country> countries = [];
  String search = '';

  Future<void> load({String? query}) async {
    search = query ?? search;
    loading = true;
    error = null;
    notifyListeners();
    try {
      countries = await repository.getCountries(search: search);
      stale = false;
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
