import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'country.dart';

abstract interface class CatalogueRepository {
  Future<List<Country>> getCountries({String search = ''});
}

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this.client);

  final ApiClient client;

  @override
  Future<List<Country>> getCountries({String search = ''}) async {
    try {
      final countries = <Country>[];
      var offset = 0;
      var hasMore = true;

      while (hasMore) {
        final result = await client.get(
          '/countries/v5',
          query: {
            'limit': '100',
            'offset': '$offset',
            'response_fields':
                'names.common,codes.alpha_3,flag.url_png,region,capitals,population,links.google_maps',
          },
        );

        if (result is! Map) {
          throw const BadResponseException(
            'Invalid countries response',
          );
        }

        final data = result['data'];

        if (data is! Map || data['objects'] is! List) {
          throw const BadResponseException(
            'Invalid countries data',
          );
        }

        final objects = data['objects'] as List;

        for (final item in objects) {
          if (item is! Map) {
            throw const BadResponseException(
              'Invalid country data',
            );
          }

          final names = item['names'];
          final codes = item['codes'];
          final flag = item['flag'];
          final links = item['links'];
          final capitals = item['capitals'];

          final countryJson = <String, dynamic>{
            'cca3': codes is Map ? codes['alpha_3'] ?? '' : '',
            'name': {
              'common': names is Map ? names['common'] ?? 'Unknown' : 'Unknown',
            },
            'flags': {
              'png': flag is Map ? flag['url_png'] ?? '' : '',
            },
            'region': item['region'] ?? 'Unknown',
            'capital': capitals is List
                ? capitals
                    .whereType<Map>()
                    .map((c) => c['name'])
                    .whereType<String>()
                    .toList()
                : [],
            'population': item['population'] ?? 0,
            'maps': {
              'googleMaps': links is Map ? links['google_maps'] ?? '' : '',
            },
          };

          countries.add(Country.fromJson(countryJson));
        }

        final meta = data['meta'];
        hasMore = meta is Map && meta['more'] == true;
        offset += objects.length;

        if (objects.isEmpty) {
          hasMore = false;
        }
      }

      final query = search.trim().toLowerCase();

      if (query.isEmpty) {
        return countries;
      }

      return countries.where((country) {
        return country.name.toLowerCase().contains(query) ||
            country.region.toLowerCase().contains(query) ||
            country.capital.toLowerCase().contains(query);
      }).toList();
    } on ApiException {
      rethrow;
    }
  }
}

class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({this.shouldFail = false});

  final bool shouldFail;

  @override
  Future<List<Country>> getCountries({String search = ''}) async {
    if (shouldFail) {
      throw const NoConnectionException();
    }

    const values = [
      Country(
        code: 'KAZ',
        name: 'Kazakhstan',
        flag: '',
        region: 'Asia',
        capital: 'Astana',
        population: 20000000,
        mapsUrl: 'https://maps.google.com',
      ),
      Country(
        code: 'JPN',
        name: 'Japan',
        flag: '',
        region: 'Asia',
        capital: 'Tokyo',
        population: 125000000,
        mapsUrl: 'https://maps.google.com',
      ),
      Country(
        code: 'ITA',
        name: 'Italy',
        flag: '',
        region: 'Europe',
        capital: 'Rome',
        population: 59000000,
        mapsUrl: 'https://maps.google.com',
      ),
    ];

    if (search.trim().isEmpty) return values;

    return values.where((country) {
      return country.name.toLowerCase().contains(
            search.toLowerCase().trim(),
          );
    }).toList();
  }
}
