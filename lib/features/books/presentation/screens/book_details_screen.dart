import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/book_copy.dart';
import '../viewmodels/book_details_viewmodel.dart';
import '../widgets/book_cover.dart';

class BookDetailsScreen extends StatelessWidget {
  const BookDetailsScreen({super.key, required this.bookId});

  final int bookId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BookDetailsViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Detalles del libro')),
      body: SafeArea(
        child: switch (viewModel.state) {
          BookDetailsLoadState.initial || BookDetailsLoadState.loading =>
            const Center(child: CircularProgressIndicator()),
          BookDetailsLoadState.error => ErrorView(
            message: viewModel.errorMessage ?? 'No se pudo cargar este libro.',
            onRetry: viewModel.load,
          ),
          BookDetailsLoadState.data =>
            viewModel.book == null
                ? EmptyState(
                    title: 'Libro no encontrado',
                    message: 'Este título ya no está disponible.',
                  )
                : _BookDetailsContent(
                    book: viewModel.book!,
                    copies: viewModel.copies,
                    availableCopies: viewModel.availableCopies,
                  ),
        },
      ),
    );
  }
}

class _BookDetailsContent extends StatelessWidget {
  const _BookDetailsContent({
    required this.book,
    required this.copies,
    required this.availableCopies,
  });

  final Book book;
  final List<BookCopy> copies;
  final int availableCopies;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canBorrow = availableCopies > 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final intro = _BookIntroduction(book: book, wide: wide);
        final copySection = _CopiesSection(copies: copies);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: intro),
                      const SizedBox(width: 28),
                      Expanded(flex: 5, child: copySection),
                    ],
                  )
                else ...[
                  intro,
                  const SizedBox(height: 28),
                  copySection,
                ],
                const SizedBox(height: 24),
                AppCard(
                  color: canBorrow ? AppColors.forest : AppColors.ivoryDeep,
                  child: Row(
                    children: [
                      Icon(
                        canBorrow
                            ? Icons.bookmark_added_outlined
                            : Icons.event_busy_outlined,
                        color: canBorrow ? AppColors.ivory : AppColors.charcoal,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          canBorrow
                              ? 'Hay $availableCopies ${availableCopies == 1 ? 'ejemplar disponible' : 'ejemplares disponibles'} para préstamo.'
                              : 'No hay ejemplares disponibles en este momento.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: canBorrow
                                ? AppColors.ivory
                                : AppColors.charcoal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => context.go('/books'),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Volver al catálogo'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BookIntroduction extends StatelessWidget {
  const _BookIntroduction({required this.book, required this.wide});

  final Book book;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metadata = [
      if (book.publishedYear != null) '${book.publishedYear}',
      if (book.pageCount != null) '${book.pageCount} páginas',
      if (book.languageCode != null) book.languageCode!.toUpperCase(),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 300 : 230),
            child: BookCover(book: book, expanded: true),
          ),
        ),
        const SizedBox(height: 22),
        Text(book.title, style: theme.textTheme.headlineMedium),
        if (book.subtitle != null) ...[
          const SizedBox(height: 6),
          Text(book.subtitle!, style: theme.textTheme.bodyLarge),
        ],
        if (metadata.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in metadata)
                StatusChip(label: item, color: AppColors.forest),
            ],
          ),
        ],
        if (book.description != null) ...[
          const SizedBox(height: 22),
          const SectionHeader(title: 'Acerca de este libro'),
          const SizedBox(height: 8),
          Text(
            book.description!,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ],
        if (book.isbn13 != null) ...[
          const SizedBox(height: 18),
          Text(
            'ISBN-13  ${book.isbn13}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.charcoalSoft,
            ),
          ),
        ],
      ],
    );
  }
}

class _CopiesSection extends StatelessWidget {
  const _CopiesSection({required this.copies});

  final List<BookCopy> copies;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Ejemplares',
          subtitle:
              '${copies.length} ${copies.length == 1 ? 'ejemplar' : 'ejemplares'} en la colección',
        ),
        const SizedBox(height: 12),
        if (copies.isEmpty)
          const EmptyState(
            title: 'No hay ejemplares registrados',
            message: 'Aún no hay ejemplares asociados a este título.',
            icon: Icons.inventory_2_outlined,
          )
        else
          for (final copy in copies) ...[
            _CopyCard(copy: copy),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _CopyCard extends StatelessWidget {
  const _CopyCard({required this.copy});

  final BookCopy copy;

  @override
  Widget build(BuildContext context) {
    final color = switch (copy.status) {
      CopyStatus.available => AppColors.success,
      CopyStatus.onLoan => AppColors.info,
      CopyStatus.onHold => AppColors.warning,
      CopyStatus.maintenance ||
      CopyStatus.lost ||
      CopyStatus.withdrawn => AppColors.charcoalSoft,
    };

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.qr_code_2_rounded, color: AppColors.forest),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.barcode,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    if (copy.shelfLocation != null) copy.shelfLocation!,
                    'Estado: ${copy.condition.label}',
                  ].join(' · '),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusChip(label: copy.status.label, color: color),
        ],
      ),
    );
  }
}
