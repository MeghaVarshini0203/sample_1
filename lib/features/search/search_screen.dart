import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/cashora_badge.dart';
import '../../shared/widgets/cashora_card.dart';
import '../../shared/widgets/responsive_layout.dart';
import 'search_model.dart';
import 'search_repository.dart';

/// Global offline search screen with suggestions, category badges, and empty states.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final SearchRepository _repository = const SearchRepository();
  late final TextEditingController _controller;
  List<SearchEntry> _results = const [];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    if (widget.initialQuery.trim().isNotEmpty) {
      _results = _repository.search(widget.initialQuery);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runSearch(String query) {
    setState(() {
      _results = _repository.search(query);
    });
  }

  void _applySuggestion(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    _runSearch(term);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _controller.text.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Search Cashora')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _controller,
              autofocus: widget.initialQuery.isEmpty,
              textInputAction: TextInputAction.search,
              onChanged: _runSearch,
              decoration: InputDecoration(
                hintText: 'Search lessons, fraud types, RBI rights, solutions...',
                prefixIcon: const Icon(AppIcons.search),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _controller.clear();
                          _runSearch('');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Popular Suggestions',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SearchRepository.suggestions
                  .map(
                    (term) => ActionChip(
                      label: Text(term),
                      onPressed: () => _applySuggestion(term),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            if (query.isEmpty)
              CashoraCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      child: Icon(
                        AppIcons.search,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Type a keyword or tap a suggestion above to search across safety lessons, fraud types, customer rights, ATM solutions, and daily tips.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              )
            else if (_results.isEmpty)
              CashoraCard(
                child: Column(
                  children: [
                    const Icon(
                      Icons.search_off_rounded,
                      size: 44,
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No matching results for "$query"',
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Try keywords like "PIN", "Skimming", "T+5", or "Card Retained".',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else ...[
              Text(
                '${_results.length} matching ${_results.length == 1 ? 'result' : 'results'}',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 10),
              ..._results.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CashoraCard(
                    onTap: () => Navigator.pushNamed(context, entry.route),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                              const SizedBox(height: 6),
                              Text(
                                entry.title,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.snippet,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const Icon(AppIcons.chevronRight),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
