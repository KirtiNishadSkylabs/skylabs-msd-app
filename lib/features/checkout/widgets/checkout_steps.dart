import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';

/// "1 Your Details — 2 Payment" header; [current] is 1 or 2.
class CheckoutSteps extends StatelessWidget {
  final int current;

  const CheckoutSteps({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget step(int number, String label) {
      final active = number == current;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: active || number < current
                ? colorScheme.primary
                : colorScheme.surfaceContainerHighest,
            foregroundColor: active || number < current
                ? colorScheme.onPrimary
                : colorScheme.onSurfaceVariant,
            child: Text('$number', style: textTheme.labelLarge),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active
                  ? colorScheme.onSurface
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        step(1, AppStrings.stepYourDetails),
        const Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Divider(),
          ),
        ),
        step(2, AppStrings.stepPayment),
      ],
    );
  }
}
