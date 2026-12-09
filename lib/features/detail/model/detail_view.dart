import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/catalog_ref.dart';
import '../../deals/model/deal_model.dart';
import '../../products/model/product_model.dart';

/// A choosable deal package.
class DetailOption {
  final String id;
  final String label;
  final double? price;
  final double? originalPrice;

  const DetailOption({
    required this.id,
    required this.label,
    this.price,
    this.originalPrice,
  });
}

/// An accordion block under "Details".
typedef DetailSection = ({String title, String body});

/// One opening-hours row, e.g. Monday -> "09:00 AM – 08:00 PM" / "Closed".
typedef HoursRow = ({String day, String text});

class DetailLocation {
  final String name;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? phone;
  final List<HoursRow> hours;

  const DetailLocation({
    required this.name,
    this.address,
    this.latitude,
    this.longitude,
    this.phone,
    this.hours = const [],
  });

  bool get hasPoint => latitude != null && longitude != null;
}

class DetailVendor {
  final String name;
  final String? logoUrl;
  final String? description;

  const DetailVendor({required this.name, this.logoUrl, this.description});
}

/// What the detail page shows, for a deal or a product alike.
class DetailView {
  final CatalogKind kind;
  final String id;
  final String title;
  final String? tagline;
  final List<String> images;
  final List<String> tags;
  final double? price;
  final double? originalPrice;
  final int? discountPercent;
  final List<DetailOption> options;
  final List<DetailSection> sections;
  final DetailLocation? location;
  final DetailVendor? vendor;

  const DetailView({
    required this.kind,
    required this.id,
    required this.title,
    this.tagline,
    this.images = const [],
    this.tags = const [],
    this.price,
    this.originalPrice,
    this.discountPercent,
    this.options = const [],
    this.sections = const [],
    this.location,
    this.vendor,
  });

  /// The cart / wishlist reference, with the chosen package for deals.
  CatalogRef ref({String? optionId}) => switch (kind) {
    CatalogKind.deal => CatalogRef.deal(id, packageId: optionId),
    CatalogKind.product => CatalogRef.product(id),
  };

  factory DetailView.fromDeal(DealModel d) {
    final what = Formatters.stripHtml(d.description ?? d.shortDescription);
    final terms = Formatters.stripHtml(d.termsAndConditions);
    final branch = d.branch;
    return DetailView(
      kind: CatalogKind.deal,
      id: d.id,
      title: d.title,
      tagline: d.shortDescription,
      images: d.images,
      tags: _tags([
        d.subcategory?.name ?? d.category?.name,
        d.vendor?.businessName,
        branch?.city ?? d.vendor?.city,
      ]),
      price: d.salePrice,
      originalPrice: d.originalPrice,
      discountPercent: d.discountPercent,
      options: [
        for (final p in d.packages)
          DetailOption(
            id: p.id,
            label: p.durationMinutes == null
                ? AppStrings.packageDefault
                : AppStrings.packageMinutes(p.durationMinutes!),
            price: p.sellingPrice,
            originalPrice: p.originalPrice,
          ),
      ],
      sections: [
        if (what.isNotEmpty) (title: AppStrings.whatYouGet, body: what),
        (title: AppStrings.howToRedeem, body: AppStrings.howToRedeemBody),
        (title: AppStrings.cancellation, body: AppStrings.cancellationBody),
        (
          title: AppStrings.finePrint,
          body: terms.isEmpty ? AppStrings.finePrintBody : terms,
        ),
      ],
      location: branch == null
          ? null
          : DetailLocation(
              name: [
                branch.name,
                branch.address,
              ].whereType<String>().where((s) => s.isNotEmpty).join(' — '),
              address: branch.address,
              latitude: branch.latitude,
              longitude: branch.longitude,
              phone: branch.phone,
              hours: _hours(branch.openingHours),
            ),
      vendor: _vendor(
        d.vendor?.businessName,
        d.vendor?.logoUrl,
        d.vendor?.description,
      ),
    );
  }

  factory DetailView.fromProduct(ProductModel p) {
    final about = Formatters.stripHtml(p.description ?? p.summary);
    final policy = Formatters.stripHtml(p.returnPolicy);
    return DetailView(
      kind: CatalogKind.product,
      id: p.id,
      title: p.name,
      tagline: Formatters.stripHtml(p.summary),
      images: [if (p.image != null) p.image!],
      tags: _tags([
        p.subcategory?.name ?? p.category?.name,
        p.brand ?? p.vendor?.businessName,
        p.vendor?.city,
      ]),
      price: p.price,
      originalPrice: p.originalPrice,
      discountPercent: p.discount,
      sections: [
        if (about.isNotEmpty) (title: AppStrings.aboutThisItem, body: about),
        if (policy.isNotEmpty) (title: AppStrings.returnPolicy, body: policy),
      ],
      vendor: _vendor(
        p.vendor?.businessName,
        p.vendor?.logoUrl,
        p.vendor?.description,
      ),
    );
  }

  static DetailVendor? _vendor(String? name, String? logo, String? about) =>
      name == null || name.isEmpty
      ? null
      : DetailVendor(name: name, logoUrl: logo, description: about);

  static List<String> _tags(List<String?> values) =>
      values.whereType<String>().where((s) => s.isNotEmpty).toList();

  static const _days = [
    ('mon', 'Monday'),
    ('tue', 'Tuesday'),
    ('wed', 'Wednesday'),
    ('thu', 'Thursday'),
    ('fri', 'Friday'),
    ('sat', 'Saturday'),
    ('sun', 'Sunday'),
  ];

  static List<HoursRow> _hours(Map<String, dynamic> hours) => [
    for (final (key, label) in _days)
      if (hours[key] is Map<String, dynamic>)
        (day: label, text: _dayText(hours[key] as Map<String, dynamic>)),
  ];

  static String _dayText(Map<String, dynamic> day) {
    final start = day['start'] as String?;
    final end = day['end'] as String?;
    if (day['open'] != true || start == null || end == null) {
      return AppStrings.closed;
    }
    return '${Formatters.time12(start)} – ${Formatters.time12(end)}';
  }
}
