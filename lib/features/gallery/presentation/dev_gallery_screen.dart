import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/widgets.dart';
import '../../../domain/enums.dart';

class DevGalleryScreen extends StatelessWidget {
  const DevGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) => PaperScaffold(
        appBar: AppBar(title: const Text('Design gallery')),
        child: ListView(
          children: [
            const SectionHeader(kicker: 'PALETTE', title: 'Kraft Ledger'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in {
                  'ink': AppColors.ink,
                  'paper': AppColors.paper,
                  'kraft': AppColors.kraft,
                  'rust': AppColors.rust,
                  'moss': AppColors.moss,
                  'slate': AppColors.slate,
                }.entries)
                  Container(
                    width: 88,
                    height: 56,
                    alignment: Alignment.center,
                    color: entry.value,
                    child: Text(entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionHeader(
                kicker: 'CONTROLS', title: 'Buttons and fields'),
            const SizedBox(height: 12),
            PrimaryButton(label: 'Primary action', onPressed: () {}),
            const SizedBox(height: 8),
            const PrimaryButton(
                label: 'Loading', onPressed: null, loading: true),
            const SizedBox(height: 8),
            SecondaryButton(label: 'Secondary action', onPressed: () {}),
            const SizedBox(height: 12),
            const AppTextField(label: 'Full name', helper: 'Visible label'),
            const SizedBox(height: 24),
            const SectionHeader(kicker: 'STATUS', title: 'Stamps'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final status in BookingStatus.values)
                  StampChip(status: status),
              ],
            ),
            const SizedBox(height: 24),
            const SectionHeader(kicker: 'STATES', title: 'Empty and error'),
            const SizedBox(height: 12),
            const EmptyState(
              title: 'Nothing here yet',
              message: 'New pickups will appear in this list.',
            ),
            const SizedBox(height: 12),
            const InfoNote(text: 'Final amount is calculated after weighing.'),
          ],
        ),
      );
}
