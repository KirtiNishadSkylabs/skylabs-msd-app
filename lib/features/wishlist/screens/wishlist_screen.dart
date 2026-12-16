import 'package:flutter/material.dart';

import 'wishlist_tab.dart';

/// The wishlist as its own page, for screens outside the home tabs (e.g. search).
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(), body: const WishlistTab());
  }
}
