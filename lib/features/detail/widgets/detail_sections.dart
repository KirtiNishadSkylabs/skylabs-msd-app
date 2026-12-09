import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_configs.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/app_network_image.dart';
import '../model/detail_view.dart';

/// Rounded outlined container shared by the detail cards.
class _CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _CardBox({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Expandable block ("What you get", "Cancellation", ...), open by default.
class DetailAccordion extends StatelessWidget {
  final String title;
  final String body;

  const DetailAccordion({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _CardBox(
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: true,
            shape: const Border(),
            collapsedShape: const Border(),
            title: Text(
              title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedAlignment: Alignment.centerLeft,
            children: [
              Divider(height: 1, color: colorScheme.outlineVariant),
              const SizedBox(height: 12),
              Text(body, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _open(Uri uri, VoidCallback onError) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {}
  onError();
}

/// Branch name and address, a map, "Get directions" and "Call".
class LocationCard extends StatelessWidget {
  final DetailLocation location;
  final VoidCallback onError;

  const LocationCard({
    super.key,
    required this.location,
    required this.onError,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final phone = location.phone;
    return _CardBox(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.location,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(location.name, style: textTheme.bodyMedium),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (location.hasPoint)
            _Map(point: LatLng(location.latitude!, location.longitude!)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (location.hasPoint)
                  OutlinedButton.icon(
                    onPressed: () => _open(
                      Uri.https('www.google.com', '/maps/dir/', {
                        'api': '1',
                        'destination':
                            '${location.latitude},${location.longitude}',
                      }),
                      onError,
                    ),
                    icon: const Icon(Icons.directions_outlined),
                    label: const Text(AppStrings.getDirections),
                  ),
                if (phone != null && phone.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () =>
                        _open(Uri(scheme: 'tel', path: phone), onError),
                    icon: const Icon(Icons.call_outlined),
                    label: Text(AppStrings.callNumber(phone)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Map extends StatelessWidget {
  final LatLng point;

  const _Map({required this.point});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 180,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: point,
          initialZoom: 15,
          // Display only: no panning or zooming inside the scrolling page.
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.none,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: AppConfigs.placeSearchAgent,
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: point,
                width: 40,
                height: 40,
                child: Icon(
                  Icons.location_on,
                  size: 40,
                  color: colorScheme.error,
                ),
              ),
            ],
          ),
          const SimpleAttributionWidget(
            source: Text(AppStrings.mapAttribution),
          ),
        ],
      ),
    );
  }
}

class HoursCard extends StatelessWidget {
  final List<HoursRow> hours;

  const HoursCard({super.key, required this.hours});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return _CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.hours,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < hours.length; i++) ...[
            if (i > 0) Divider(height: 1, color: colorScheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      hours[i].day,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(hours[i].text, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class VendorAbout extends StatelessWidget {
  final DetailVendor vendor;
  final VoidCallback onSeeAll;

  const VendorAbout({super.key, required this.vendor, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final about = vendor.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: AppNetworkImage(
                url: vendor.logoUrl,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                AppStrings.aboutVendor(vendor.name),
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        if (about != null && about.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(about, style: textTheme.bodyMedium),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onSeeAll,
          icon: const Icon(Icons.storefront_outlined),
          label: Text(
            AppStrings.seeAllDealsFrom(vendor.name),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
