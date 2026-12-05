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
      appBar: AppBar(title: const Text('Detalle del libro')),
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
                ? const EmptyState(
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final intro = _BookIntroduction(
          book: book,
          wide: wide,
          availableCopies: availableCopies,
        );
        final copySection = _CopiesSection(copies: copies);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: intro),
                      const SizedBox(width: 32),
                      Expanded(flex: 5, child: copySection),
                    ],
                  )
                else ...[
                  intro,
                  const SizedBox(height: 28),
                  copySection,
                ],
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
  const _BookIntroduction({
    required this.book,
    required this.wide,
    required this.availableCopies,
  });

  final Book book;
  final bool wide;
  final int availableCopies;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metadata = [
      if (book.publishedYear != null) '${book.publishedYear}',
      if (book.pageCount != null) '${book.pageCount} páginas',
      if (book.languageCode != null) book.languageCode!.toUpperCase(),
    ];
    final canBorrow = availableCopies > 0;
    final availabilityColor = canBorrow ? AppColors.success : AppColors.slateSoft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 300 : 230),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.inkDeep.withValues(alpha: 0.28),
                    blurRadius: 36,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BookCover(book: book, expanded: true),
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text(book.title, style: theme.textTheme.headlineMedium),
        if (book.subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            book.subtitle!,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.slateSoft,
            ),
          ),
        ],
        if (metadata.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in metadata)
                StatusChip(label: item, color: AppColors.ink),
            ],
          ),
        ],
        const SizedBox(height: 20),
        AppCard(
          shadow: false,
          color: availabilityColor.withValues(alpha: 0.09),
          borderColor: Colors.transparent,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                canBorrow
                    ? Icons.bookmark_added_outlined
                    : Icons.event_busy_outlined,
                color: availabilityColor,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  canBorrow
                      ? '$availableCopies ${availableCopies == 1 ? 'ejemplar disponible' : 'ejemplares disponibles'} para préstamo.'
                      : 'No hay ejemplares disponibles por el momento.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (book.description != null) ...[
          const SizedBox(height: 24),
          const SectionHeader(title: 'Sobre este libro'),
          const SizedBox(height: 8),
          Text(
            book.description!,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.65),
          ),
        ],
        if (book.isbn13 != null) ...[
          const SizedBox(height: 18),
          Text(
            'ISBN-13  ${book.isbn13}',
            style: theme.textTheme.labelMedium,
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
        const SizedBox(height: 14),
        if (copies.isEmpty)
          const EmptyState(
            title: 'Sin ejemplares registrados',
            message: 'Este título aún no tiene ejemplares asociados.',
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
      CopyStatus.withdrawn => AppColors.slateSoft,
    };

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.paperDeep,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              color: AppColors.ink,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.barcode,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(
                  [
                    if (copy.shelfLocation != null) copy.shelfLocation!,
                    'Estado ${copy.condition.label.toLowerCase()}',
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
