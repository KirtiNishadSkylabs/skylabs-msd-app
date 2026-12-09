import 'package:flutter/material.dart';

import '../../../core/constants/app_configs.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/search_filters.dart';

/// Bottom sheet with every search filter: location, distance, price range.
/// Returns the new filters on "Apply filters" (null when dismissed).
///
/// To add a filter, add a control to [_SearchFilterSheetState] and write it
/// into the [SearchFilters] built in [_apply].
Future<SearchFilters?> showSearchFilterSheet(
  BuildContext context, {
  required SearchFilters filters,
  required String locationText,
  required VoidCallback onChangeLocation,
}) {
  return showModalBottomSheet<SearchFilters>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SearchFilterSheet(
      filters: filters,
      locationText: locationText,
      onChangeLocation: onChangeLocation,
    ),
  );
}

class _SearchFilterSheet extends StatefulWidget {
  final SearchFilters filters;
  final String locationText;
  final VoidCallback onChangeLocation;

  const _SearchFilterSheet({
    required this.filters,
    required this.locationText,
    required this.onChangeLocation,
  });

  @override
  State<_SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<_SearchFilterSheet> {
  late double _radius =
      (widget.filters.radiusKm ?? AppConfigs.filterMaxRadiusKm).toDouble();
  late RangeValues _price = RangeValues(
    widget.filters.minPrice ?? 0,
    widget.filters.maxPrice ?? AppConfigs.filterMaxPrice,
  );

  void _reset() {
    setState(() {
      _radius = SearchFilters.initial.radiusKm!.toDouble();
      _price = const RangeValues(0, AppConfigs.filterMaxPrice);
    });
  }

  void _apply() {
    // The ends of the price slider mean "no limit".
    Navigator.pop(
      context,
      widget.filters
          .withRadius(_radius.round())
          .withPrice(
            min: _price.start <= 0 ? null : _price.start,
            max: _price.end >= AppConfigs.filterMaxPrice ? null : _price.end,
          ),
    );
  }

  String get _priceLabel {
    final top = _price.end >= AppConfigs.filterMaxPrice;
    return '${Formatters.price(_price.start)} – '
        '${Formatters.price(_price.end)}${top ? '+' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final steps =
        (AppConfigs.filterMaxRadiusKm - AppConfigs.filterMinRadiusKm) ~/
        AppConfigs.filterRadiusStepKm;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.filters, style: textTheme.titleLarge),
            const SizedBox(height: 16),

            // Location
            Text(AppStrings.filterLocation, style: textTheme.titleSmall),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on_outlined),
              title: Text(
                widget.locationText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.onChangeLocation();
                },
                child: const Text(AppStrings.change),
              ),
            ),
            const Divider(),

            // Distance
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.filterDistance, style: textTheme.titleSmall),
                Text(AppStrings.withinKm(_radius.round())),
              ],
            ),
            Slider(
              value: _radius,
              min: AppConfigs.filterMinRadiusKm.toDouble(),
              max: AppConfigs.filterMaxRadiusKm.toDouble(),
              divisions: steps,
              label: AppStrings.withinKm(_radius.round()),
              onChanged: (v) => setState(() => _radius = v),
            ),
            const Divider(),

            // Price range
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.filterPrice, style: textTheme.titleSmall),
                Text(_priceLabel),
              ],
            ),
            RangeSlider(
              values: _price,
              min: 0,
              max: AppConfigs.filterMaxPrice,
              divisions:
                  (AppConfigs.filterMaxPrice / AppConfigs.filterPriceStep)
                      .round(),
              labels: RangeLabels(
                Formatters.price(_price.start),
                Formatters.price(_price.end),
              ),
              onChanged: (v) => setState(() => _price = v),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                OutlinedButton(
                  onPressed: _reset,
                  child: const Text(AppStrings.reset),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: const Text(AppStrings.applyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
