import 'package:flutter/material.dart';

import '../../../core/widgets/skeleton.dart';

/// Placeholder for the hero slider: one wide card and its page dots.
class HomeHeroSkeleton extends StatelessWidget {
  const HomeHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final height = 280 + MediaQuery.textScalerOf(context).scale(100) - 100;
    return Shimmer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            SkeletonBox(height: height, radius: 20),
            const SizedBox(height: 16),
            const Row(
              children: [
                SkeletonBox(width: 32, height: 8, radius: 4),
                SizedBox(width: 8),
                SkeletonBox(width: 8, height: 8, radius: 4),
                SizedBox(width: 8),
                SkeletonBox(width: 8, height: 8, radius: 4),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder for "Deals by category": a heading and a grid of tiles.
class HomeCategoriesSkeleton extends StatelessWidget {
  const HomeCategoriesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 180, height: 24),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 140, radius: 16)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 140, radius: 16)),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 140, radius: 16)),
                SizedBox(width: 12),
                Expanded(child: SkeletonBox(height: 140, radius: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder for a tagged deal section: a heading and a row of cards.
class HomeTagSectionSkeleton extends StatelessWidget {
  const HomeTagSectionSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 44, 0, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 140, height: 24),
            SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: NeverScrollableScrollPhysics(),
              child: Row(
                children: [
                  SkeletonBox(width: 280, height: 300, radius: 16),
                  SizedBox(width: 12),
                  SkeletonBox(width: 280, height: 300, radius: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
