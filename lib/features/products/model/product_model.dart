import '../../../core/utils/json_utils.dart';
import '../../../shared/models/catalog_refs.dart';

class ProductModel {
  final String id;
  final String name;
  final String slug;
  final String? brand;
  final String? summary;
  final String? description;
  final String? returnPolicy;
  final String? image;
  final String? imageAlt;
  final double? price;
  final double? originalPrice;
  final int? discount;
  final NamedRef? category;
  final NamedRef? subcategory;
  final VendorModel? vendor;
  final String? tag;

  const ProductModel({
    required this.id,
    required this.name,
    required this.slug,
    this.brand,
    this.summary,
    this.description,
    this.returnPolicy,
    this.image,
    this.imageAlt,
    this.price,
    this.originalPrice,
    this.discount,
    this.category,
    this.subcategory,
    this.vendor,
    this.tag,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    slug: json['slug'] as String? ?? '',
    brand: json['brand'] as String?,
    summary: json['summary'] as String?,
    description: json['description'] as String?,
    returnPolicy: json['returnPolicy'] as String?,
    image: json['image'] as String?,
    imageAlt: json['imageAlt'] as String?,
    price: toDouble(json['price']),
    originalPrice: toDouble(json['originalPrice']),
    discount: (json['discount'] as num?)?.toInt(),
    category: NamedRef.tryFrom(json['category']),
    subcategory: NamedRef.tryFrom(json['subcategory']),
    vendor: VendorModel.tryFrom(json['vendor']),
    tag: json['tag'] as String?,
  );
}
