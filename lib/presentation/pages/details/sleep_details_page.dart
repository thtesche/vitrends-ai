import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SleepDetailsPage extends StatelessWidget {
  const SleepDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: const Center(child: Text('Sleep Details Page Placeholder')),
    );
  }
}
