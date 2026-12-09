/// API numbers such as prices arrive either as numbers or as strings ("2500").
double? toDouble(Object? v) =>
    v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);

/// Parses a JSON array of objects (null -> empty list).
List<T> parseList<T>(Object? v, T Function(Map<String, dynamic>) parse) =>
    (v as List<dynamic>? ?? const [])
        .map((e) => parse(e as Map<String, dynamic>))
        .toList();
