import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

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
              LedgerTabItem(label: 'Home', icon: PhosphorIconsRegular.house),
              LedgerTabItem(label: 'Rates', icon: PhosphorIconsRegular.tag),
              LedgerTabItem(
                  label: 'Pickups', icon: PhosphorIconsRegular.receipt),
              LedgerTabItem(label: 'Profile', icon: PhosphorIconsRegular.user),
            ],
            onTap: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
          ),
        ),
      );
}
