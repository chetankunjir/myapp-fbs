import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PropertyPostingChoiceScreen extends StatelessWidget {
  const PropertyPostingChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post Your Property')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'What type of property would you like to post?',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => context.go('/post_property/plot'),
              icon: const Icon(Icons.area_chart),
              label: const Text('Post a Plot Property'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(250, 60),
                textStyle: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => context.go('/post_property/jv'),
              icon: const Icon(Icons.handshake),
              label: const Text('Post a JV Property'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(250, 60),
                textStyle: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
