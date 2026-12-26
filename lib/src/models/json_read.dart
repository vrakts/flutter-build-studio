/// Forgiving JSON access: a value of the wrong type counts as missing, so one
/// bad field never costs the user the whole settings file.
library;

T read<T>(Map<String, dynamic> j, String key, T fallback) {
  final v = j[key];
  return v is T ? v : fallback;
}

List<String> readStrings(Object? v) => [
  if (v is List)
    for (final x in v) x.toString(),
];

/// Reads each map of a list with [parse], leaving out what is not a map.
List<T> readObjects<T>(Object? v, T Function(Map<String, dynamic>) parse) => [
  if (v is List)
    for (final x in v)
      if (x is Map) parse(x.cast<String, dynamic>()),
];

Map<String, dynamic> readMap(Object? v) => v is Map ? v.cast<String, dynamic>() : const {};
