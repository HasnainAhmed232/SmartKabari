import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/widgets/widgets.dart';

class PendingApprovalScreen extends ConsumerWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final email = ref.watch(authSessionProvider).valueOrNull?.email;
    return PaperScaffold(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EmptyState(
              icon: Icons.hourglass_empty,
              title: 'Your collector account is being verified.',
              message:
                  'You can sign out while you wait. We will keep your account safe.',
            ),
            if (email != null) ...[
              const SizedBox(height: 8),
              Text(email),
            ],
            const SizedBox(height: 24),
            SecondaryButton(
              label: 'Sign out',
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
