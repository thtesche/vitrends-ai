import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CardioDetailsPage extends StatelessWidget {
  const CardioDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cardiovascular Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: const Center(
        child: Text('Cardiovascular Details Page Placeholder'),
      ),
    );
  }
}
