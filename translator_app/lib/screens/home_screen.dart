import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/translation_provider.dart';
import '../models/language_model.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/similar_words_widget.dart';
import '../widgets/error_banner.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final _inputController = TextEditingController();
  final _inputFocus = FocusNode();
  late AnimationController _swapController;

  String _lastTranslatedText = '';

  @override
  void initState() {
    super.initState();
    _swapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // Real-time similar words search as user types
    _inputController.addListener(() {
      final text = _inputController.text;
      if (text != _lastTranslatedText) {
        context.read<TranslationProvider>().searchSimilar(text);
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocus.dispose();
    _swapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: _buildAppBar(context, theme, colorScheme),
      body: SafeArea(
        child: Consumer<TranslationProvider>(
          builder: (_, provider, __) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Language selector row
                _LanguageSelectorRow(
                  fromLanguage: provider.fromLanguage,
                  toLanguage: provider.toLanguage,
                  swapController: _swapController,
                  onSwap: () {
                    _swapController.forward(from: 0);
                    provider.swapLanguages();
                    _lastTranslatedText = '';
                  },
                  onFromTap: () => LanguagePickerSheet.show(
                    context,
                    selected: provider.fromLanguage,
                    title: 'اختار لغة المصدر',
                    onSelected: provider.setFromLanguage,
                  ),
                  onToTap: () => LanguagePickerSheet.show(
                    context,
                    selected: provider.toLanguage,
                    title: 'اختار لغة الهدف',
                    onSelected: provider.setToLanguage,
                  ),
                ),
                const SizedBox(height: 16),

                // Input card
                _InputCard(
                  controller: _inputController,
                  focusNode: _inputFocus,
                  fromLanguage: provider.fromLanguage,
                  onTranslate: () => _doTranslate(provider),
                  onClear: () {
                    _inputController.clear();
                    provider.searchSimilar('');
                  },
                ),
                const SizedBox(height: 12),

                // Similar words from cache
                if (provider.similarEntries.isNotEmpty) ...[
                  SimilarWordsWidget(
                    entries: provider.similarEntries,
                    onTap: (entry) {
                      _inputController.text = entry.sourceText;
                      _doTranslate(provider);
                    },
                  ),
                  const SizedBox(height: 12),
                ],

                // Error banner
                if (provider.hasError) ...[
                  ErrorBanner(
                    message: provider.errorMessage,
                    details: provider.errorDetails,
                    onRetry: _inputController.text.trim().isNotEmpty
                        ? () => _doTranslate(provider)
                        : null,
                  ),
                  const SizedBox(height: 12),
                ],

                // Result card
                if (provider.isLoading || provider.translatedText.isNotEmpty)
                  _ResultCard(provider: provider),

                // Cache info footer
                if (provider.cacheSize > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Center(
                      child: Text(
                        '${provider.cacheSize} ترجمة محفوظة في الكاش',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(
      BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.translate_rounded,
                color: colorScheme.onPrimaryContainer, size: 20),
          ),
          const SizedBox(width: 10),
          const Text('مترجم ذكي'),
        ],
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.history_rounded),
          tooltip: 'السجل',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HistoryScreen()),
          ),
        ),
      ],
    );
  }

  Future<void> _doTranslate(TranslationProvider provider) async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputFocus.unfocus();
    _lastTranslatedText = text;
    await provider.translate(text);
  }
}

// ─── Language Selector Row ────────────────────────────────────────────────────

class _LanguageSelectorRow extends StatelessWidget {
  final Language fromLanguage;
  final Language toLanguage;
  final AnimationController swapController;
  final VoidCallback onSwap;
  final VoidCallback onFromTap;
  final VoidCallback onToTap;

  const _LanguageSelectorRow({
    required this.fromLanguage,
    required this.toLanguage,
    required this.swapController,
    required this.onSwap,
    required this.onFromTap,
    required this.onToTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _LangButton(
              language: fromLanguage,
              onTap: onFromTap,
              label: 'من',
            ),
          ),
          // Swap button
          RotationTransition(
            turns: Tween(begin: 0.0, end: 0.5).animate(
              CurvedAnimation(parent: swapController, curve: Curves.easeInOut),
            ),
            child: IconButton(
              onPressed: onSwap,
              icon: const Icon(Icons.swap_horiz_rounded),
              style: IconButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.all(8),
                minimumSize: const Size(36, 36),
              ),
            ),
          ),
          Expanded(
            child: _LangButton(
              language: toLanguage,
              onTap: onToTap,
              label: 'إلى',
            ),
          ),
        ],
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final Language language;
  final VoidCallback onTap;
  final String label;

  const _LangButton({
    required this.language,
    required this.onTap,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(language.flag, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  Text(
                    language.name,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more_rounded,
                size: 16, color: colorScheme.outline),
          ],
        ),
      ),
    );
  }
}

// ─── Input Card ───────────────────────────────────────────────────────────────

class _InputCard extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final Language fromLanguage;
  final VoidCallback onTranslate;
  final VoidCallback onClear;

  const _InputCard({
    required this.controller,
    required this.focusNode,
    required this.fromLanguage,
    required this.onTranslate,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          TextField(
            controller: controller,
            focusNode: focusNode,
            maxLines: 5,
            minLines: 3,
            maxLength: 5000,
            textDirection: _getTextDirection(fromLanguage.code),
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'اكتب النص هنا...',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              counterStyle: TextStyle(
                  color: colorScheme.outline.withValues(alpha: 0.5),
                  fontSize: 10),
            ),
            onSubmitted: (_) => onTranslate(),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                // Copy input button
                IconButton(
                  icon: const Icon(Icons.content_paste_rounded, size: 18),
                  tooltip: 'لصق',
                  onPressed: () async {
                    final data = await Clipboard.getData('text/plain');
                    if (data?.text != null) {
                      controller.text = data!.text!;
                    }
                  },
                ),
                // Clear button
                IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  tooltip: 'مسح',
                  onPressed: onClear,
                ),
                const Spacer(),
                // Translate button
                FilledButton.icon(
                  onPressed: onTranslate,
                  icon: const Icon(Icons.translate_rounded, size: 18),
                  label: const Text('ترجم'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextDirection _getTextDirection(String langCode) {
    const rtlLangs = {'ar', 'he', 'fa', 'ur'};
    return rtlLangs.contains(langCode) ? TextDirection.rtl : TextDirection.ltr;
  }
}

// ─── Result Card ──────────────────────────────────────────────────────────────

class _ResultCard extends StatelessWidget {
  final TranslationProvider provider;

  const _ResultCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (provider.isLoading) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Column(
            children: [
              CircularProgressIndicator(
                strokeWidth: 3,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'جاري الترجمة...',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                provider.isFromCache
                    ? Icons.storage_rounded
                    : Icons.cloud_done_rounded,
                size: 16,
                color: provider.isFromCache
                    ? colorScheme.tertiary
                    : colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                provider.isFromCache ? 'من الكاش المحلي' : 'من الإنترنت',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: provider.isFromCache
                      ? colorScheme.tertiary
                      : colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              // Copy result button
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 18),
                tooltip: 'نسخ',
                onPressed: () {
                  Clipboard.setData(
                      ClipboardData(text: provider.translatedText));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم النسخ'),
                      duration: Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          SelectableText(
            provider.translatedText,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurface,
              height: 1.6,
            ),
            textDirection: _getTextDirection(provider.toLanguage.code),
          ),
        ],
      ),
    );
  }

  TextDirection _getTextDirection(String langCode) {
    const rtlLangs = {'ar', 'he', 'fa', 'ur'};
    return rtlLangs.contains(langCode) ? TextDirection.rtl : TextDirection.ltr;
  }
}
