import 'package:flutter/material.dart';
import '../../../core/theme/app_typography.dart';

class StatusFilterTab extends StatelessWidget {
  final String title;

  const StatusFilterTab({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Text(
        title,
        style: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
