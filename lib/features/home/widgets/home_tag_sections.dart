import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routing/routes_name.dart';
import '../../../core/widgets/cards/cards.dart';
import '../../../shared/models/catalog_ref.dart';
import '../../../shared/widgets/offer_card.dart';
import '../../detail/widgets/catalog_card_actions.dart';
import '../../location/bloc/location_bloc.dart';
import '../bloc/home_sections_bloc.dart';
import '../model/home_tag_section.dart';
import 'home_skeletons.dart';

class HomeTagSections extends StatefulWidget {
  const HomeTagSections({super.key});

  @override
  State<HomeTagSections> createState() => _HomeTagSectionsState();
}

class _HomeTagSectionsState extends State<HomeTagSections> {
  @override
  void initState() {
    super.initState();
    final location = context.read<LocationBloc>().state;
    if (location is LocationLoaded) _load(location.location.region);
  }

  void _load(String? region) =>
      context.read<HomeSectionsBloc>().add(OnLoadHomeSections(state: region));

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocationBloc, LocationState>(
      listener: (context, location) => switch (location) {
        LocationLoaded(:final location) => _load(location.region),
        LocationError() => _load(null),
        _ => null,
      },
      child: BlocBuilder<HomeSectionsBloc, HomeSectionsState>(
        builder: (context, state) {
          if (state is HomeSectionsInitial || state is HomeSectionsLoading) {
            return const HomeTagSectionSkeleton();
          }
          if (state is! HomeSectionsLoaded) return const SizedBox.shrink();
          return Column(
            children: [
              for (final section in state.sections)
                if (section.deals.isNotEmpty) _TagSection(section: section),
            ],
          );
        },
      ),
    );
  }
}

class _TagSection extends StatelessWidget {
  static const double _cardWidth = 280;
  static const double _gap = 12;

  static const double _sectionGap = 44;

  static const double _cardFixedHeight = 256;
  static const double _cardTextHeight = 220;

  final HomeTagSection section;

  const _TagSection({required this.section});

  static String _tagKey(String tag) =>
      tag == 'HOT_DEAL' ? 'hot' : tag.toLowerCase();

  @override
  Widget build(BuildContext context) {
    final tag = OfferTag.fromApi(_tagKey(section.tag));
    final listHeight =
        _cardFixedHeight +
        MediaQuery.textScalerOf(context).scale(_cardTextHeight);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, _sectionGap, 16, 12),
          child: Semantics(
            header: true,
            child: Text(
              section.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        SizedBox(
          height: listHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: section.deals.length,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
            itemBuilder: (context, index) {
              final deal = section.deals[index];
              return SizedBox(
                width: _cardWidth,
                child: CatalogCardActions(
                  ref: CatalogRef.deal(
                    deal.id,
                    packageId: deal.packages.isEmpty
                        ? null
                        : deal.packages.first.id,
                  ),
                  detailRoute: RoutesName.dealDetail(deal.slug),
                  builder:
                      (
                        context, {
                        required onTap,
                        required onAddToCart,
                        required onFavorite,
                        required isFavorite,
                      }) => OfferCard(
                        item: OfferItem.deal(deal),
                        // An explicit colour gives the image-less body the same fill as the card;
                        // the default look paints the body in a second tone.
                        color: AppCardColor.surface,
                        variant: AppProductCardVariant.outlined,
                        tag: tag,
                        onTap: onTap,
                        onAddToCart: onAddToCart,
                        isFavorite: isFavorite,
                        onFavoriteChanged: (_) => onFavorite(),
                      ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
