import 'package:flutter/material.dart';
import '../models/translation_model.dart';

class SimilarWordsWidget extends StatelessWidget {
  final List<TranslationEntry> entries;
  final ValueChanged<TranslationEntry> onTap;

  const SimilarWordsWidget({
    super.key,
    required this.entries,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Icon(Icons.history_rounded,
                  size: 16, color: colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                'كلمات مشابهة من الكاش',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) => _SimilarWordCard(
              entry: entries[i],
              onTap: () => onTap(entries[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _SimilarWordCard extends StatelessWidget {
  final TranslationEntry entry;
  final VoidCallback onTap;

  const _SimilarWordCard({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              entry.sourceText.length > 15
                  ? '${entry.sourceText.substring(0, 15)}...'
                  : entry.sourceText,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              entry.translatedText.length > 15
                  ? '${entry.translatedText.substring(0, 15)}...'
                  : entry.translatedText,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onPrimaryContainer.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
