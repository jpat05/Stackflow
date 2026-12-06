import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/book.dart';
import '../viewmodels/books_viewmodel.dart';
import '../widgets/book_cover.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _searchController = TextEditingController();
  bool _requestedLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requestedLoad) return;
    _requestedLoad = true;
    final viewModel = context.read<BooksViewModel>();
    if (viewModel.state == BooksLoadState.initial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) viewModel.loadBooks();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BooksViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Books')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    title: 'The catalog',
                    subtitle: 'Find a title, then check its copy availability.',
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _searchController,
                    onChanged: viewModel.setQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search titles, subtitles or ISBN',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                viewModel.setQuery('');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(child: _CatalogContent(viewModel: viewModel)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CatalogContent extends StatelessWidget {
  const _CatalogContent({required this.viewModel});

  final BooksViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    switch (viewModel.state) {
      case BooksLoadState.initial:
      case BooksLoadState.loading:
        return const Center(child: CircularProgressIndicator());
      case BooksLoadState.error:
        return ErrorView(
          message: viewModel.errorMessage ?? 'The catalog could not be loaded.',
          onRetry: viewModel.loadBooks,
        );
      case BooksLoadState.data:
        final books = viewModel.visibleBooks;
        if (books.isEmpty) {
          return EmptyState(
            title: viewModel.query.isEmpty
                ? 'The catalog is empty'
                : 'No matching titles',
            message: viewModel.query.isEmpty
                ? 'There are no books to show right now.'
                : 'Try another title or ISBN.',
            icon: viewModel.query.isEmpty
                ? Icons.menu_book_outlined
                : Icons.search_off_rounded,
          );
        }

        return RefreshIndicator(
          onRefresh: viewModel.loadBooks,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 600
                  ? 3
                  : 2;
              return GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(top: 6, bottom: 20),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.61,
                ),
                itemCount: books.length,
                itemBuilder: (context, index) => _BookCard(book: books[index]),
              );
            },
          ),
        );
    }
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/books/${book.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: BookCover(book: book)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      if (book.publishedYear != null)
                        Text(
                          '${book.publishedYear}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.charcoalSoft,
                          ),
                        ),
                      const Spacer(),
                      const StatusChip(
                        label: 'Details',
                        color: AppColors.forest,
                        icon: Icons.arrow_outward_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
