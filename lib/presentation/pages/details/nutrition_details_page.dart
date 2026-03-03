import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NutritionDetailsPage extends StatelessWidget {
  const NutritionDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nutrition Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: const Center(child: Text('Nutrition Details Page Placeholder')),
    );
  }
}
