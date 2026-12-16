import '../../deals/model/deal_model.dart';
import '../../products/model/product_model.dart';

/// One slide of the `home-hero` API: either a deal or a product.
sealed class HomeHeroSlide {
  final String id;

  const HomeHeroSlide(this.id);

  /// Null for a slide whose `type` is unknown or whose payload is missing, so
  /// a new slide type on the server never breaks the home screen.
  static HomeHeroSlide? tryParse(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final deal = json['deal'];
    final product = json['product'];
    return switch (json['type']) {
      'deal' when deal is Map<String, dynamic> => HeroDealSlide(
        id,
        DealModel.fromJson(deal),
      ),
      'product' when product is Map<String, dynamic> => HeroProductSlide(
        id,
        ProductModel.fromJson(product),
      ),
      _ => null,
    };
  }

  /// Parses `data.slides` of the response body, dropping unknown slides.
  static List<HomeHeroSlide> parseAll(Object? slides) => [
    for (final s in slides as List<dynamic>? ?? const [])
      ?tryParse(s as Map<String, dynamic>),
  ];
}

class HeroDealSlide extends HomeHeroSlide {
  final DealModel deal;

  const HeroDealSlide(super.id, this.deal);
}

class HeroProductSlide extends HomeHeroSlide {
  final ProductModel product;

  const HeroProductSlide(super.id, this.product);
}
