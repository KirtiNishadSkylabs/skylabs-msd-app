import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/location/bloc/location_bloc.dart';
import '../constants/app_strings.dart';

/// Display text for the current location state ("City, Region", or a
/// "detecting" / "unavailable" message).
String describeLocation(LocationState state) => switch (state) {
  LocationLoaded(:final location) =>
    location.label.isEmpty ? location.country ?? '' : location.label,
  LocationError() => AppStrings.locationUnavailableShort,
  _ => AppStrings.locationDetecting,
};

/// Shows the user's location ("City, Region") from [LocationBloc].
/// Reusable on any screen that needs to display the current location.
class LocationLabel extends StatelessWidget {
  /// When set, the whole row is tappable (e.g. to change the location).
  final VoidCallback? onTap;

  const LocationLabel({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, state) {
        final row = Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 18,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                describeLocation(state),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: colorScheme.onSurfaceVariant,
              ),
          ],
        );
        if (onTap == null) return row;
        return Semantics(
          button: true,
          label: AppStrings.changeLocationTitle,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: row,
            ),
          ),
        );
      },
    );
  }
}
