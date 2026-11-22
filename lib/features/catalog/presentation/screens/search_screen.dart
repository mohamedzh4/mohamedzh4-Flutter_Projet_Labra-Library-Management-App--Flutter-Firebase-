import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/shimmer_widgets.dart';
import '../../../../data/models/book_model.dart';
import '../../../../data/repositories/book_repository.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  String _query = '';
  List<BookModel> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      setState(() {
        _query = value.trim();
        _hasSearched = true;
      });
      if (_query.isNotEmpty) {
        _performSearch();
      } else {
        setState(() => _results = []);
      }
    });
  }

  Future<void> _performSearch() async {
    setState(() => _isLoading = true);
    try {
      final books = await ref.read(bookRepositoryProvider).getBooks(
        searchQuery: _query,
      );
      setState(() => _results = books);
    } catch (e) {
      if (mounted) context.showSnackBar('Search failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: SearchTextField(
                      controller: _searchController,
                      focusNode: _focusNode,
                      onChanged: _onSearchChanged,
                      onSubmitted: (_) => _performSearch(),
                      onClear: () => setState(() {
                        _query = '';
                        _results = [];
                        _hasSearched = false;
                      }),
                    ),
                  ),
                ],
              ),
            ),

            // Results
            Expanded(
              child: _isLoading
                  ? ListView.builder(
                      itemCount: 6,
                      itemBuilder: (context, index) => ShimmerWidgets.bookListItem(context),
                    )
                  : !_hasSearched
                      ? const EmptyState(
                          title: 'Start Searching',
                          subtitle: 'Type a book title or author name to find what you\'re looking for.',
                          icon: Icons.search,
                        )
                      : _query.isEmpty
                          ? const SizedBox.shrink()
                          : _results.isEmpty
                              ? const EmptyState(
                                  title: 'No results found',
                                  subtitle: 'Try a different search term',
                                  icon: Icons.search_off,
                                )
                              : ListView.builder(
                                  itemCount: _results.length,
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  itemBuilder: (context, index) {
                                    final book = _results[index];
                                    return _SearchResultTile(
                                      book: book,
                                      query: _query,
                                      onTap: () => context.push('/book/${book.id}'),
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

class _SearchResultTile extends StatelessWidget {
  final BookModel book;
  final String query;
  final VoidCallback onTap;

  const _SearchResultTile({
    required this.book,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: book.coverUrl != null
                    ? Image.network(
                        book.coverUrl!,
                        width: 56,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(theme),
                      )
                    : _placeholder(theme),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.categoryName,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.textTheme.bodySmall?.color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder(ThemeData theme) {
    return Container(
      width: 56,
      height: 80,
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      child: Icon(
        Icons.book_outlined,
        color: theme.colorScheme.primary.withValues(alpha: 0.4),
      ),
    );
  }
}