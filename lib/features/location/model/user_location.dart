import 'dart:convert';

/// Where a [UserLocation] came from.
enum LocationSource {
  /// Device GPS / network location (user granted permission).
  device,

  /// Approximate location from the user's IP address (ISP).
  ip,

  /// A place the user typed in to override the detected location.
  manual,
}

class UserLocation {
  final double latitude;
  final double longitude;
  final String? city;
  final String? region;
  final String? country;
  final LocationSource source;

  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.source,
    this.city,
    this.region,
    this.country,
  });

  /// Parses one result of OpenStreetMap Nominatim (`format=jsonv2` with
  /// `addressdetails=1`); null when it has no usable coordinates.
  static UserLocation? tryFromNominatimJson(Map<String, dynamic> json) {
    final lat = double.tryParse('${json['lat']}');
    final lon = double.tryParse('${json['lon']}');
    if (lat == null || lon == null) return null;

    final address = json['address'] as Map<String, dynamic>? ?? const {};
    String? pick(List<String> keys) {
      for (final k in keys) {
        final v = address[k];
        if (v is String && v.isNotEmpty) return v;
      }
      return null;
    }

    final name = json['name'] as String?;
    return UserLocation(
      latitude: lat,
      longitude: lon,
      city:
          pick(['city', 'town', 'village', 'suburb', 'city_district']) ??
          (name?.isNotEmpty == true ? name : null),
      region: pick(['state', 'state_district', 'region']),
      country: pick(['country']),
      source: LocationSource.manual,
    );
  }

  /// Parses the response of https://ipwho.is/.
  factory UserLocation.fromIpJson(Map<String, dynamic> json) => UserLocation(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    city: json['city'] as String?,
    region: json['region'] as String?,
    country: json['country'] as String?,
    source: LocationSource.ip,
  );

  factory UserLocation.fromJson(Map<String, dynamic> json) => UserLocation(
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    city: json['city'] as String?,
    region: json['region'] as String?,
    country: json['country'] as String?,
    source: LocationSource.values.byName(json['source'] as String),
  );

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'city': city,
    'region': region,
    'country': country,
    'source': source.name,
  };

  String encode() => jsonEncode(toJson());

  static UserLocation? tryDecode(String? raw) {
    if (raw == null) return null;
    try {
      return UserLocation.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// "City, Region" style label for display (empty if nothing is known).
  String get label =>
      [city, region].whereType<String>().where((s) => s.isNotEmpty).join(', ');
}
