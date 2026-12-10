import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/catalogue/country.dart';

void main() {
  test('Country parses nested JSON and round trips', () {
    final country = Country.fromJson({
      'cca3': 'KAZ',
      'name': {'common': 'Kazakhstan'},
      'flags': {'png': 'https://flag.test/kaz.png'},
      'region': 'Asia',
      'capital': ['Astana'],
      'population': 20000000,
      'maps': {'googleMaps': 'https://maps.test'},
    });
    expect(country.name, 'Kazakhstan');
    expect(Country.fromJson(country.toJson()).code, 'KAZ');
  });

  test('Country rejects wrong nested field types', () {
    expect(
      () => Country.fromJson({'name': 'wrong', 'flags': {}, 'maps': {}}),
      throwsFormatException,
    );
  });
}
