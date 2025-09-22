import 'package:flutter/material.dart';

class DeliveryLoadingWidget extends StatelessWidget {
  final String message;
  final Duration duration;

  const DeliveryLoadingWidget({
    super.key,
    required this.message,
    this.duration = const Duration(seconds: 2),
  });

  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 16),
            Text(message),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 16),
        Text(message),
      ],
    );
  }
}
