import 'package:flutter/material.dart';
import '../models/language_model.dart';

class LanguagePickerSheet extends StatefulWidget {
  final Language selected;
  final ValueChanged<Language> onSelected;
  final String title;

  const LanguagePickerSheet({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.title,
  });

  static Future<void> show(
    BuildContext context, {
    required Language selected,
    required ValueChanged<Language> onSelected,
    required String title,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LanguagePickerSheet(
        selected: selected,
        onSelected: onSelected,
        title: title,
      ),
    );
  }

  @override
  State<LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<LanguagePickerSheet> {
  String _search = '';

  List<Language> get _filtered => Language.supported
      .where((l) =>
          l.name.toLowerCase().contains(_search.toLowerCase()) ||
          l.code.toLowerCase().contains(_search.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              widget.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // Search
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'ابحث عن لغة...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            // List
            Expanded(
              child: ListView.builder(
                controller: controller,
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final lang = _filtered[i];
                  final isSelected = lang.code == widget.selected.code;
                  return ListTile(
                    leading: Text(lang.flag,
                        style: const TextStyle(fontSize: 24)),
                    title: Text(lang.name),
                    subtitle: Text(
                      lang.code.toUpperCase(),
                      style: TextStyle(
                        color: colorScheme.primary.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_circle_rounded,
                            color: colorScheme.primary)
                        : null,
                    tileColor: isSelected
                        ? colorScheme.primary.withValues(alpha: 0.08)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () {
                      widget.onSelected(lang);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
