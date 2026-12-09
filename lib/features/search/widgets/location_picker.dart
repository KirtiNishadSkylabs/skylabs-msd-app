import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../location/bloc/location_bloc.dart';
import '../../location/bloc/place_search_bloc.dart';
import '../bloc/search_location_cubit.dart';
import '../../location/model/user_location.dart';

/// The "location step" of the search panel: type any city or area, pick one of
/// the suggestions (or use the current location) and [onDone] returns to the
/// results.
class LocationPicker extends StatefulWidget {
  final VoidCallback onDone;

  const LocationPicker({super.key, required this.onDone});

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(UserLocation place) {
    context.read<SearchLocationCubit>().select(place);
    widget.onDone();
  }

  void _useCurrent() {
    context.read<SearchLocationCubit>().useCurrent();
    context.read<LocationBloc>().add(OnFetchLocation(forceDetect: true));
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: AppStrings.back,
            onPressed: widget.onDone,
          ),
          title: Text(
            AppStrings.chooseLocation,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            controller: _controller,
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
          onTap: _useCurrent,
        ),
        const Divider(height: 1),
        Expanded(
          child: BlocBuilder<PlaceSearchBloc, PlaceSearchState>(
            builder: (context, state) => switch (state) {
              PlaceSearchInitial() => const SizedBox.shrink(),
              PlaceSearchLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              PlaceSearchError(:final message) => Center(child: Text(message)),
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
                      onTap: () => _select(place),
                    ),
                ],
              ),
            },
          ),
        ),
      ],
    );
  }
}
