import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../shared/utils/action_feedback.dart';
import '../../cart/bloc/cart_cubit.dart';
import '../../wishlist/bloc/wishlist_cubit.dart';
import '../bloc/detail_cubit.dart';
import '../model/detail_view.dart';
import 'detail_sections.dart';

/// Detail page for a deal or product. [T] is the loaded model type.
class DetailPage<T> extends StatelessWidget {
  final DetailView Function(T item) toView;

  const DetailPage({super.key, required this.toView});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DetailCubit<T>, DetailState<T>>(
      builder: (context, state) => switch (state) {
        DetailLoading<T>() => Scaffold(
          appBar: AppBar(),
          body: const Center(child: CircularProgressIndicator()),
        ),
        DetailError<T>(:final message) => Scaffold(
          appBar: AppBar(),
          body: AppErrorView(
            message: message,
            onRetry: () => context.read<DetailCubit<T>>().load(),
          ),
        ),
        DetailLoaded<T>(:final item) => _DetailBody(view: toView(item)),
      },
    );
  }
}

class _DetailBody extends StatefulWidget {
  final DetailView view;

  const _DetailBody({required this.view});

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  String? _optionId;
  int _quantity = 1;

  DetailView get _view => widget.view;

  DetailOption? get _option {
    for (final o in _view.options) {
      if (o.id == _optionId) return o;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _optionId = _view.options.isEmpty ? null : _view.options.first.id;
    context.read<WishlistCubit>().load(_view.ref());
  }

  Future<void> _addToCart() async {
    final outcome = await context.read<CartCubit>().add(
      _view.ref(optionId: _optionId),
      quantity: _quantity,
    );
    if (mounted) showOutcome(context, outcome);
  }

  Future<void> _toggleWishlist() async {
    final outcome = await context.read<WishlistCubit>().toggle(_view.ref());
    if (mounted) showOutcome(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final option = _option;
    final price = option?.price ?? _view.price;
    final originalPrice = option?.originalPrice ?? _view.originalPrice;
    final discount = _discount(price, originalPrice) ?? _view.discountPercent;
    final muted = textTheme.bodyLarge?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final ref = _view.ref();
    final tagline = _view.tagline;

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          _Gallery(images: _view.images, title: _view.title),
          if (_view.tags.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final t in _view.tags) _Pill(text: t)],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            _view.title,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          if (tagline != null && tagline.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(tagline, style: muted),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                Formatters.price(price),
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
              if (originalPrice != null && originalPrice != price)
                Text(
                  Formatters.price(originalPrice),
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.error,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (discount != null && discount > 0)
                _Pill(
                  text: AppStrings.percentOff(discount),
                  background: colorScheme.error,
                  foreground: colorScheme.onError,
                ),
            ],
          ),
          if (_view.options.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              AppStrings.selectYourPackage,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            for (final o in _view.options)
              _PackageTile(
                option: o,
                selected: o.id == _optionId,
                onTap: () => setState(() => _optionId = o.id),
              ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(AppStrings.quantity, style: textTheme.titleMedium),
              ),
              IconButton.outlined(
                tooltip: AppStrings.decreaseQuantity,
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 48,
                child: Text(
                  '$_quantity',
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
              ),
              IconButton.outlined(
                tooltip: AppStrings.increaseQuantity,
                onPressed: () => setState(() => _quantity++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(AppStrings.total, style: textTheme.titleMedium),
              ),
              Text(
                Formatters.price(price == null ? null : price * _quantity),
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: BlocBuilder<CartCubit, CartState>(
                  buildWhen: (a, b) =>
                      a.adding.contains(ref.key) != b.adding.contains(ref.key),
                  builder: (context, state) {
                    final adding = state.adding.contains(ref.key);
                    return FilledButton.icon(
                      onPressed: adding ? null : _addToCart,
                      icon: adding
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.shopping_bag_outlined),
                      label: const Text(AppStrings.addToCart),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              BlocBuilder<WishlistCubit, WishlistState>(
                buildWhen: (a, b) =>
                    a.isSaved(ref) != b.isSaved(ref) ||
                    a.busy.contains(ref.key) != b.busy.contains(ref.key),
                builder: (context, state) => IconButton.outlined(
                  tooltip: state.isSaved(ref)
                      ? AppStrings.favoriteRemove
                      : AppStrings.favoriteAdd,
                  onPressed: state.busy.contains(ref.key)
                      ? null
                      : _toggleWishlist,
                  icon: Icon(
                    state.isSaved(ref) ? Icons.favorite : Icons.favorite_border,
                    color: state.isSaved(ref) ? colorScheme.error : null,
                  ),
                ),
              ),
            ],
          ),
          if (_view.sections.isNotEmpty) ...[
            const SizedBox(height: 32),
            Text(
              AppStrings.details,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            for (final s in _view.sections)
              DetailAccordion(title: s.title, body: s.body),
          ],
          if (_view.location != null) ...[
            const SizedBox(height: 12),
            LocationCard(
              location: _view.location!,
              onError: () =>
                  AppSnackBar.show(context, AppStrings.couldNotOpenLink),
            ),
            if (_view.location!.hours.isNotEmpty) ...[
              const SizedBox(height: 12),
              HoursCard(hours: _view.location!.hours),
            ],
          ],
          if (_view.vendor != null) ...[
            const SizedBox(height: 32),
            VendorAbout(
              vendor: _view.vendor!,
              onSeeAll: () => AppSnackBar.show(context, AppStrings.comingSoon),
            ),
          ],
        ],
      ),
    );
  }

  /// Percent off for the chosen package (its own prices, not the deal's).
  static int? _discount(double? price, double? original) {
    if (price == null || original == null || original <= 0) return null;
    if (price >= original) return null;
    return ((original - price) / original * 100).round();
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color? background;
  final Color? foreground;

  const _Pill({required this.text, this.background, this.foreground});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background ?? colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: foreground ?? colorScheme.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PackageTile extends StatelessWidget {
  final DetailOption option;
  final bool selected;
  final VoidCallback onTap;

  const _PackageTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final showOriginal =
        option.originalPrice != null && option.originalPrice != option.price;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(child: Text(option.label)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.price(option.price),
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                      ),
                      if (showOriginal)
                        Text(
                          Formatters.price(option.originalPrice),
                          style: textTheme.labelSmall?.copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  final List<String> images;
  final String title;

  const _Gallery({required this.images, required this.title});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: images.isEmpty
            ? const AppNetworkImage(url: null, width: double.infinity)
            : Stack(
                children: [
                  PageView.builder(
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => AppNetworkImage(
                      url: images[i],
                      width: double.infinity,
                      semanticLabel: AppStrings.imageOf(
                        widget.title,
                        i + 1,
                        images.length,
                      ),
                    ),
                  ),
                  if (images.length > 1)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: _Pill(
                        text: AppStrings.imageCount(_page + 1, images.length),
                        background: Theme.of(
                          context,
                        ).colorScheme.surface.withAlpha(204),
                        foreground: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
