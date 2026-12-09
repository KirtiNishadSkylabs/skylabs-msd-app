import '../../../core/utils/json_utils.dart';
import '../../../shared/models/catalog_refs.dart';

class BranchModel {
  final String id;
  final String name;
  final String? city;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? phone;

  /// day (`mon`..`sun`) -> `{open, start, end}`.
  final Map<String, dynamic> openingHours;

  const BranchModel({
    required this.id,
    required this.name,
    this.city,
    this.address,
    this.latitude,
    this.longitude,
    this.phone,
    this.openingHours = const {},
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) => BranchModel(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    city: json['city'] as String?,
    address: json['address'] as String?,
    latitude: toDouble(json['latitude']),
    longitude: toDouble(json['longitude']),
    phone: json['phone'] as String?,
    openingHours: (json['openingHours'] as Map<String, dynamic>?) ?? const {},
  );
}

class DealPackageModel {
  final String id;
  final int? durationMinutes;
  final double? sellingPrice;
  final double? originalPrice;

  const DealPackageModel({
    required this.id,
    this.durationMinutes,
    this.sellingPrice,
    this.originalPrice,
  });

  factory DealPackageModel.fromJson(Map<String, dynamic> json) =>
      DealPackageModel(
        id: json['id'] as String,
        durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
        sellingPrice: toDouble(json['sellingPrice']),
        originalPrice: toDouble(json['originalPrice']),
      );
}

class DealModel {
  final String id;
  final String title;
  final String slug;
  final String? shortDescription;
  final String? description;
  final String? termsAndConditions;
  final double? originalPrice;
  final double? salePrice;
  final int? discountPercent;
  final int? durationMinutes;
  final List<String> images;
  final NamedRef? category;
  final NamedRef? subcategory;
  final VendorModel? vendor;
  final BranchModel? branch;
  final List<DealPackageModel> packages;

  /// Distance from the latitude/longitude sent in the request (null without it).
  final double? distanceKm;
  final String? tag;

  const DealModel({
    required this.id,
    required this.title,
    required this.slug,
    this.shortDescription,
    this.description,
    this.termsAndConditions,
    this.originalPrice,
    this.salePrice,
    this.discountPercent,
    this.durationMinutes,
    this.images = const [],
    this.category,
    this.subcategory,
    this.vendor,
    this.branch,
    this.packages = const [],
    this.distanceKm,
    this.tag,
  });

  String? get imageUrl => images.isEmpty ? null : images.first;

  factory DealModel.fromJson(Map<String, dynamic> json) => DealModel(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    slug: json['slug'] as String? ?? '',
    shortDescription: json['shortDescription'] as String?,
    description: json['description'] as String?,
    termsAndConditions: json['termsAndConditions'] as String?,
    originalPrice: toDouble(json['originalPrice']),
    salePrice: toDouble(json['salePrice']),
    discountPercent: (json['discountPercent'] as num?)?.toInt(),
    durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
    images: (json['images'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList(),
    category: NamedRef.tryFrom(json['category']),
    subcategory: NamedRef.tryFrom(json['subcategory']),
    vendor: VendorModel.tryFrom(json['vendor']),
    branch: json['branch'] == null
        ? null
        : BranchModel.fromJson(json['branch'] as Map<String, dynamic>),
    packages: parseList(json['packages'], DealPackageModel.fromJson),
    distanceKm: toDouble(json['distanceKm']),
    tag: json['tag'] as String?,
  );
}
