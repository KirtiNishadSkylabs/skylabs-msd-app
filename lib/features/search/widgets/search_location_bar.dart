import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/location_label.dart';
import '../../location/bloc/location_bloc.dart';
import '../../location/model/user_location.dart';
import '../bloc/search_location_cubit.dart';

/// First row of the search panel: the location used for the search (the place
/// picked here, otherwise the current location) with Change, or a prompt to
/// set one.
class SearchLocationBar extends StatelessWidget {
  final VoidCallback onChange;

  const SearchLocationBar({super.key, required this.onChange});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchLocationCubit, UserLocation?>(
      builder: (context, picked) => BlocBuilder<LocationBloc, LocationState>(
        builder: (context, state) {
          final loaded = picked != null || state is LocationLoaded;
          final loading = picked == null && state is LocationLoading;
          final text = searchLocationText(picked, state);
          return ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: TextButton(
              onPressed: loading ? null : onChange,
              child: Text(loaded ? AppStrings.change : AppStrings.setLocation),
            ),
            onTap: loading ? null : onChange,
          );
        },
      ),
    );
  }
}

/// The text the location row shows: the place picked on this screen,
/// otherwise the current location, otherwise a prompt.
String searchLocationText(UserLocation? picked, LocationState state) {
  if (picked != null) {
    return picked.label.isEmpty ? picked.country ?? '' : picked.label;
  }
  return switch (state) {
    LocationLoaded() => describeLocation(state),
    LocationLoading() => AppStrings.locationDetecting,
    _ => AppStrings.setLocationPrompt,
  };
}
