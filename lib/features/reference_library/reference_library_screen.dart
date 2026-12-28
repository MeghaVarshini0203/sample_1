import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'reference_model.dart';
import 'reference_repository.dart';

/// Offline Reference Library for ATM safety, customer rights, RBI links, and contacts.
class ReferenceLibraryScreen extends StatefulWidget {
  const ReferenceLibraryScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<ReferenceLibraryScreen> createState() => _ReferenceLibraryScreenState();
}

class _ReferenceLibraryScreenState extends State<ReferenceLibraryScreen> {
  final List<ReferenceEntry> _entries =
      const ReferenceRepository().getEntries();
  ReferenceCategory? _selectedCategory;

  Future<void> _copyResource(ReferenceEntry entry) async {
    final value = entry.resourceValue;
    if (value == null) return;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Copied ${entry.title}: $value'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
    try {
      await Clipboard.setData(ClipboardData(text: value));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _selectedCategory == null
        ? _entries
        : _entries.where((e) => e.category == _selectedCategory).toList();

    final body = ResponsiveContainer(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.navyPrimary, AppColors.tealSecondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(AppIcons.library, color: AppColors.pureWhite),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reference Library',
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Verified RBI guidance, official portals, emergency links, and helplines.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                CashoraBadge(
                  label: '${_entries.length} Resources',
                  backgroundColor: Colors.white24,
                  foregroundColor: AppColors.pureWhite,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
                ...ReferenceCategory.values.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.label),
                      selected: _selectedCategory == cat,
                      onSelected: (_) => setState(() {
                        _selectedCategory =
                            _selectedCategory == cat ? null : cat;
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...filtered.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CashoraCard(
                onTap: entry.route == null
                    ? null
                    : () => Navigator.pushNamed(context, entry.route!),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: theme.colorScheme.secondaryContainer,
                          child: Icon(
                            entry.icon,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CashoraBadge(label: entry.category.label),
                              const SizedBox(height: 4),
                              Text(
                                entry.title,
                                style: theme.textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(entry.description, style: theme.textTheme.bodyMedium),
                    if (entry.resourceValue != null || entry.route != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (entry.resourceValue != null)
                            Expanded(
                              child: Text(
                                entry.resourceValue!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.tealSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          if (entry.resourceValue != null)
                            IconButton(
                              tooltip: 'Copy ${entry.title}',
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              onPressed: () => _copyResource(entry),
                            ),
                          if (entry.route != null)
                            TextButton(
                              onPressed: () =>
                                  Navigator.pushNamed(context, entry.route!),
                              child: const Text('Open Guide'),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (!widget.showAppBar) return body;

    return Scaffold(
      appBar: AppBar(title: const Text('Reference Library')),
      body: body,
    );
  }
}
