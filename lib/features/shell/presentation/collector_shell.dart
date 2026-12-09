import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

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
              LedgerTabItem(
                  label: 'Jobs', icon: PhosphorIconsRegular.briefcase),
              LedgerTabItem(label: 'Active', icon: PhosphorIconsRegular.truck),
              LedgerTabItem(
                  label: 'Earnings', icon: PhosphorIconsRegular.wallet),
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
