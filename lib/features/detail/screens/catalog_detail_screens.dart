import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../deals/model/deal_model.dart';
import '../../deals/model/repositories/deals_repository.dart';
import '../../products/model/product_model.dart';
import '../../products/model/repositories/products_repository.dart';
import '../bloc/detail_cubit.dart';
import '../model/detail_view.dart';
import '../widgets/detail_page.dart';

/// `/deals/:slug` — loads `/catalog/deals/{slug}`.
class DealDetailScreen extends StatelessWidget {
  final String slug;

  const DealDetailScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DetailCubit<DealModel>(
        () => context.read<DealsRepository>().getDeal(slug),
      ),
      child: DetailPage<DealModel>(toView: DetailView.fromDeal),
    );
  }
}

/// `/products/:slug` — loads `/catalog/products/{slug}`.
class ProductDetailScreen extends StatelessWidget {
  final String slug;

  const ProductDetailScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DetailCubit<ProductModel>(
        () => context.read<ProductsRepository>().getProduct(slug),
      ),
      child: DetailPage<ProductModel>(toView: DetailView.fromProduct),
    );
  }
}
