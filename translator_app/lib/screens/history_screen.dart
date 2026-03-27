import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/translation_provider.dart';
import '../models/translation_model.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل الترجمات'),
        centerTitle: true,
        actions: [
          Consumer<TranslationProvider>(
            builder: (_, provider, __) => TextButton.icon(
              onPressed: provider.history.isEmpty
                  ? null
                  : () => _confirmClear(context, provider),
              icon: const Icon(Icons.delete_sweep_rounded),
              label: const Text('مسح الكل'),
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.error,
              ),
            ),
          ),
        ],
      ),
      body: Consumer<TranslationProvider>(
        builder: (_, provider, __) {
          if (provider.history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded,
                      size: 72, color: colorScheme.outline),
                  const SizedBox(height: 16),
                  Text(
                    'لا توجد ترجمات محفوظة',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ابدأ الترجمة وستظهر هنا',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.history.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _HistoryCard(
              entry: provider.history[i],
              onDelete: () => provider.deleteHistoryEntry(provider.history[i]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmClear(
      BuildContext context, TranslationProvider provider) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('مسح الكاش'),
        content: const Text('هتتمسح كل الترجمات المحفوظة. متقدرش ترجعها.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('امسح'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await provider.clearCache();
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _HistoryCard extends StatelessWidget {
  final TranslationEntry entry;
  final VoidCallback onDelete;

  const _HistoryCard({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dismissible(
      key: Key(entry.cacheKey),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_rounded, color: colorScheme.error),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _LangBadge(
                  code: entry.fromLang.toUpperCase(),
                  color: colorScheme.primaryContainer,
                  textColor: colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded,
                    size: 14, color: colorScheme.outline),
                const SizedBox(width: 6),
                _LangBadge(
                  code: entry.toLang.toUpperCase(),
                  color: colorScheme.secondaryContainer,
                  textColor: colorScheme.onSecondaryContainer,
                ),
                const Spacer(),
                Text(
                  _formatDate(entry.createdAt),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              entry.sourceText,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              entry.translatedText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inHours < 1) return '${diff.inMinutes}د';
    if (diff.inDays < 1) return '${diff.inHours}س';
    return '${dt.day}/${dt.month}';
  }
}

class _LangBadge extends StatelessWidget {
  final String code;
  final Color color;
  final Color textColor;

  const _LangBadge(
      {required this.code, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        code,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
