import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/widgets.dart';

class StartupGate extends StatelessWidget {
  const StartupGate({super.key});

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<KraftColors>() ?? KraftColors.light;
    return PaperScaffold(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SmartKabari',
              style: AppTypography.display.copyWith(color: colors.ink),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Scrap pickup, weighed honestly.',
              style: AppTypography.body.copyWith(color: colors.inkSoft),
            ),
            const SizedBox(height: AppTokens.space24),
            SizedBox(
              width: 160,
              child: LinearProgressIndicator(
                minHeight: 2,
                color: colors.ochre,
                backgroundColor: colors.rule,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
