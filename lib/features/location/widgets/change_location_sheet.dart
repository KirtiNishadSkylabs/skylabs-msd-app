import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../bloc/location_bloc.dart';
import '../bloc/place_search_bloc.dart';
import '../model/repositories/location_repository.dart';
import '../model/user_location.dart';

/// Opens the "Choose location" sheet: type a city or area, pick a suggestion
/// (or use the current location) and the app-wide [LocationBloc] is updated.
Future<void> showChangeLocationSheet(BuildContext context) {
  final locationBloc = context.read<LocationBloc>();
  final repository = context.read<LocationRepository>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider.value(value: locationBloc),
        BlocProvider(
          create: (_) => PlaceSearchBloc(locationRepository: repository),
        ),
      ],
      child: const _ChangeLocationSheet(),
    ),
  );
}

class _ChangeLocationSheet extends StatelessWidget {
  const _ChangeLocationSheet();

  void _select(BuildContext context, UserLocation place) {
    context.read<LocationBloc>().add(OnSelectLocation(place));
    Navigator.of(context).pop();
  }

  void _useCurrent(BuildContext context) {
    context.read<LocationBloc>().add(OnFetchLocation(forceDetect: true));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppStrings.chooseLocation,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: AppStrings.changeLocationHint,
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) =>
                    context.read<PlaceSearchBloc>().add(OnSearchPlaces(v)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.my_location),
              title: const Text(AppStrings.useCurrentLocation),
              onTap: () => _useCurrent(context),
            ),
            const Divider(height: 1),
            Expanded(
              child: BlocBuilder<PlaceSearchBloc, PlaceSearchState>(
                builder: (context, state) => switch (state) {
                  PlaceSearchInitial() => const SizedBox.shrink(),
                  PlaceSearchLoading() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  PlaceSearchError(:final message) => Center(
                    child: Text(message),
                  ),
                  PlaceSearchLoaded(:final places) when places.isEmpty =>
                    const Center(child: Text(AppStrings.noPlacesFound)),
                  PlaceSearchLoaded(:final places) => ListView(
                    children: [
                      for (final place in places)
                        ListTile(
                          leading: const Icon(Icons.location_on_outlined),
                          title: Text(place.city ?? place.label),
                          subtitle: Text(
                            [place.region, place.country]
                                .whereType<String>()
                                .where((s) => s.isNotEmpty)
                                .join(', '),
                          ),
                          onTap: () => _select(context, place),
                        ),
                    ],
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
