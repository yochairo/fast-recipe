import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/presentation/state/auth_providers.dart';

class FeedView extends ConsumerWidget {
  const FeedView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final l10n = ref.watch(l10nProvider);
    final currentUserAsync = ref.watch(authNotifierProvider);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: Text(l10n.navHome),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            currentUserAsync.maybeWhen(
              data: (user) => Text(
                l10n.greeting(user?.displayName ?? 'Chef'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colors.text,
                ),
              ),
              orElse: () => Text(
                l10n.greeting('Chef'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colors.text,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.homeSubtitle,
              style: TextStyle(
                fontSize: 14,
                color: colors.secondary,
              ),
            ),
            const SizedBox(height: 20),
            // Buscador simulado
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: colors.secondary),
                  const SizedBox(width: 12),
                  Text(
                    l10n.searchRecipesHint,
                    style: TextStyle(color: colors.secondary, fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Tarjeta destacada
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: colors.accent, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          l10n.aiSuggestionTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: colors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.aiSuggestionDesc,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.secondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

