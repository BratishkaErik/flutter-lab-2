class DestinationName {
  const DestinationName({required this.common, required this.official});

  final String common;
  final String official;

  factory DestinationName.fromJson(Map<String, dynamic> json) {
    return DestinationName(
      common: json['common'] as String,
      official: json['official'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'common': common, 'official': official};
}

class DestinationFlags {
  const DestinationFlags({required this.png, this.alt});

  final String png;
  final String? alt;

  factory DestinationFlags.fromJson(Map<String, dynamic> json) {
    return DestinationFlags(
      png: json['png'] as String,
      alt: json['alt'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {'png': png, if (alt != null) 'alt': alt};
}

class DestinationMaps {
  const DestinationMaps({required this.googleMaps});

  final String googleMaps;

  factory DestinationMaps.fromJson(Map<String, dynamic> json) {
    return DestinationMaps(googleMaps: json['googleMaps'] as String);
  }

  Map<String, dynamic> toJson() => {'googleMaps': googleMaps};
}

class Destination {
  const Destination({
    required this.code,
    required this.name,
    required this.region,
    this.subregion,
    this.capital,
    this.currency,
    required this.population,
    required this.flags,
    required this.maps,
  });

  final String code;
  final DestinationName name;
  final String region;
  final String? subregion;
  final String? capital;
  final String? currency;
  final int population;
  final DestinationFlags flags;
  final DestinationMaps maps;

  String get formattedPopulation {
    if (population >= 1000000) {
      final millions = population / 1000000;
      return '${millions.toStringAsFixed(millions >= 10 ? 0 : 1)}M';
    }
    if (population >= 1000) {
      return '${(population / 1000).round()}K';
    }
    return '$population';
  }

  factory Destination.fromJson(Map<String, dynamic> json) {
    return Destination(
      code: json['cca2'] as String,
      name: DestinationName.fromJson(json['name'] as Map<String, dynamic>),
      region: json['region'] as String,
      subregion: json['subregion'] as String?,
      capital: _parseCapital(json['capital']),
      currency: _parseCurrency(json['currencies'], json['currency']),
      population: (json['population'] as num).toInt(),
      flags: DestinationFlags.fromJson(json['flags'] as Map<String, dynamic>),
      maps: DestinationMaps.fromJson(json['maps'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() => {
    'cca2': code,
    'name': name.toJson(),
    'region': region,
    if (subregion != null) 'subregion': subregion,
    if (capital != null) 'capital': [capital],
    if (currency != null) 'currency': currency,
    'population': population,
    'flags': flags.toJson(),
    'maps': maps.toJson(),
  };

  static String? _parseCapital(Object? raw) {
    if (raw == null) return null;
    if (raw is String) return raw.isEmpty ? null : raw;
    if (raw is List) {
      if (raw.isEmpty) return null;
      return raw.first as String;
    }
    throw TypeError();
  }

  static String? _parseCurrency(Object? currenciesRaw, Object? currencyRaw) {
    if (currencyRaw is String && currencyRaw.isNotEmpty) {
      return currencyRaw;
    }
    if (currenciesRaw == null) return null;
    final map = currenciesRaw as Map<String, dynamic>;
    if (map.isEmpty) return null;
    final entry = map.entries.first;
    final details = entry.value as Map<String, dynamic>;
    final symbol = details['symbol'] as String?;
    return symbol == null || symbol.isEmpty
        ? entry.key
        : '${entry.key} ($symbol)';
  }
}
