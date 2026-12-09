import 'package:flutter/material.dart';
import '../../../core/widgets/widgets.dart';

class StartupGate extends StatelessWidget {
  const StartupGate({super.key});
  @override
  Widget build(BuildContext c) => PaperScaffold(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('SmartKabari',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Scrap pickup, weighed honestly.',
                  style: Theme.of(c).textTheme.bodyMedium),
              const SizedBox(height: 24),
              const SizedBox(
                width: 160,
                child: LinearProgressIndicator(minHeight: 2),
              ),
            ],
          ),
        ),
      );
}
