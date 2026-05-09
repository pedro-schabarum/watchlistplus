import 'package:flutter/material.dart';

class AppErrorBanner extends StatelessWidget {
  final String? message;

  const AppErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    if (message == null) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message!, style: const TextStyle(color: Colors.redAccent)),
    );
  }
}
