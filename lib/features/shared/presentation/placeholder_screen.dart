import 'package:flutter/material.dart';
import '../../../core/widgets/widgets.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => PaperScaffold(
      child: Center(
          child: EmptyState(
              icon: Icons.widgets_outlined,
              title: title,
              message: 'This workspace is ready for its owner to implement.')));
}
