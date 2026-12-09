import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/widgets.dart';

class CollectorShell extends StatelessWidget {
  const CollectorShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: navigationShell,
        bottomNavigationBar: SafeArea(
          top: false,
          child: LedgerTabBar(
            index: navigationShell.currentIndex,
            items: const [
              LedgerTabItem(label: 'Jobs', icon: Icons.work_outline),
              LedgerTabItem(
                  label: 'Active', icon: Icons.local_shipping_outlined),
              LedgerTabItem(
                  label: 'Earnings',
                  icon: Icons.account_balance_wallet_outlined),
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
