/// `{id, name, slug}` reference used for category / subcategory.
class NamedRef {
  final String id;
  final String name;
  final String slug;

  const NamedRef({required this.id, required this.name, required this.slug});

  factory NamedRef.fromJson(Map<String, dynamic> json) => NamedRef(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    slug: json['slug'] as String? ?? '',
  );

  static NamedRef? tryFrom(Object? json) =>
      json == null ? null : NamedRef.fromJson(json as Map<String, dynamic>);
}

/// Vendor summary embedded in deals and products.
class VendorModel {
  final String id;
  final String slug;
  final String businessName;
  final String? city;
  final String? logoUrl;
  final String? description;

  const VendorModel({
    required this.id,
    required this.slug,
    required this.businessName,
    this.city,
    this.logoUrl,
    this.description,
  });

  factory VendorModel.fromJson(Map<String, dynamic> json) => VendorModel(
    id: json['id'] as String,
    slug: json['slug'] as String? ?? '',
    businessName: json['businessName'] as String? ?? '',
    city: json['city'] as String?,
    logoUrl: json['logoUrl'] as String?,
    description: json['businessDescription'] as String?,
  );

  static VendorModel? tryFrom(Object? json) =>
      json == null ? null : VendorModel.fromJson(json as Map<String, dynamic>);
}
