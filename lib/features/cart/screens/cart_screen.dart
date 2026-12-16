import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'cart_tab.dart';

/// The cart as its own page, for screens outside the home tabs (e.g. search).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: CartTab(onContinueBrowsing: () => context.pop()),
    );
  }
}
