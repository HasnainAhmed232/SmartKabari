import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/widgets.dart';

class CustomerShell extends StatelessWidget {
  const CustomerShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: navigationShell,
        bottomNavigationBar: SafeArea(
          top: false,
          child: LedgerTabBar(
            index: navigationShell.currentIndex,
            items: const [
              LedgerTabItem(label: 'Home', icon: Icons.home_outlined),
              LedgerTabItem(label: 'Rates', icon: Icons.sell_outlined),
              LedgerTabItem(
                  label: 'Pickups', icon: Icons.receipt_long_outlined),
              LedgerTabItem(label: 'Profile', icon: Icons.person_outline),
            ],
            onTap: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
          ),
        ),
      );
}
