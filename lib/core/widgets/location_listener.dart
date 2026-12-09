import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/location/bloc/location_bloc.dart';
import '../constants/app_strings.dart';
import 'app_dialog.dart';
import 'app_snackbar.dart';

/// Wrap any screen that can trigger location detection. It shows the in-app
/// "Allow location access?" dialog (then the system prompt) and reports
/// location errors, so every screen behaves the same way.
class LocationListener extends StatelessWidget {
  final Widget child;

  const LocationListener({super.key, required this.child});

  Future<void> _onState(BuildContext context, LocationState state) async {
    switch (state) {
      case LocationPermissionNeeded():
        final allow = await AppDialog.confirm(
          context,
          title: AppStrings.locationPermissionTitle,
          message: AppStrings.locationPermissionMessage,
          confirmLabel: AppStrings.locationAllow,
          cancelLabel: AppStrings.locationNotNow,
          icon: Icons.location_on_outlined,
          barrierDismissible: false,
        );
        if (!context.mounted) return;
        context.read<LocationBloc>().add(
          OnLocationPermissionAnswered(allow: allow),
        );
      case LocationError(:final message) ||
          LocationChangeFailed(:final message):
        AppSnackBar.show(context, message);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocationBloc, LocationState>(
      listener: _onState,
      child: child,
    );
  }
}
