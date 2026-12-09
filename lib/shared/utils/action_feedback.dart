import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/routing/routes_name.dart';
import '../models/action_outcome.dart';

/// Shows [outcome] as a snackbar; when sign-in is needed it offers a
/// "Sign in" button that opens the login screen.
void showOutcome(BuildContext context, ActionOutcome outcome) {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(outcome.message),
        action: outcome.needsLogin
            ? SnackBarAction(
                label: AppStrings.signIn,
                onPressed: () => router.push(RoutesName.logInScreen),
              )
            : null,
      ),
    );
}
