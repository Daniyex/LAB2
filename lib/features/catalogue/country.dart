class Country {
  const Country({
    required this.code,
    required this.name,
    required this.flag,
    required this.region,
    required this.capital,
    required this.population,
    required this.mapsUrl,
  });

  final String code;
  final String name;
  final String flag;
  final String region;
  final String capital;
  final int population;
  final String mapsUrl;

  factory Country.fromJson(Map<String, dynamic> json) {
    // Reading our own saved JSON (from toJson)
    if (json.containsKey('code')) {
      if (json['code'] is! String ||
          json['name'] is! String ||
          json['flag'] is! String ||
          json['region'] is! String ||
          json['capital'] is! String ||
          json['population'] is! int ||
          json['mapsUrl'] is! String) {
        throw FormatException('Invalid country data');
      }

      return Country(
        code: json['code'],
        name: json['name'],
        flag: json['flag'],
        region: json['region'],
        capital: json['capital'],
        population: json['population'],
        mapsUrl: json['mapsUrl'],
      );
    }

    // Reading country data from API
    final nameData = json['name'];
    final flags = json['flags'];
    final maps = json['maps'];
    final capitals = json['capital'];

    if (nameData != null && nameData is! Map) {
      throw FormatException('Invalid name field');
    }

    if (flags != null && flags is! Map) {
      throw FormatException('Invalid flags field');
    }

    if (maps != null && maps is! Map) {
      throw FormatException('Invalid maps field');
    }

    if (capitals != null && capitals is! List) {
      throw FormatException('Invalid capital field');
    }

    if (json['cca3'] != null && json['cca3'] is! String) {
      throw FormatException('Invalid country code');
    }

    if (json['region'] != null && json['region'] is! String) {
      throw FormatException('Invalid region');
    }

    if (json['population'] != null && json['population'] is! num) {
      throw FormatException('Invalid population');
    }

    if (nameData is Map &&
        nameData['common'] != null &&
        nameData['common'] is! String) {
      throw FormatException('Invalid country name');
    }

    if (flags is Map && flags['png'] != null && flags['png'] is! String) {
      throw FormatException('Invalid flag URL');
    }

    if (maps is Map &&
        maps['googleMaps'] != null &&
        maps['googleMaps'] is! String) {
      throw FormatException('Invalid maps URL');
    }

    return Country(
      code: json['cca3'] ?? '',
      name: nameData is Map ? nameData['common'] ?? 'Unknown' : 'Unknown',
      flag: flags is Map ? flags['png'] ?? '' : '',
      region: json['region'] ?? 'Unknown',
      capital: capitals is List && capitals.isNotEmpty
          ? capitals.first.toString()
          : 'No capital',
      population: (json['population'] as num?)?.toInt() ?? 0,
      mapsUrl: maps is Map ? maps['googleMaps'] ?? '' : '',
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'flag': flag,
        'region': region,
        'capital': capital,
        'population': population,
        'mapsUrl': mapsUrl,
      };
}
