import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Image.asset(
                'assets/images/logo.png',
                height: 160,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.storefront,
                  size: 120,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text('Welcome to Shop', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(
                'Browse products, save your favorites, and shop easily.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const Spacer(),
              FilledButton(
                onPressed: () =>
                    ref.read(authProvider.notifier).completeOnboarding(),
                child: const Text('Get Started'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
