import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../domain/entities/loan.dart';
import '../viewmodels/loans_viewmodel.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen> {
  String? _requestedScope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.watch<AuthViewModel>().user;
    final scope = user == null ? null : '${user.id}:${user.role.name}';
    if (_requestedScope == scope) return;
    _requestedScope = scope;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<LoansViewModel>().loadLoans(user, force: false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<LoansViewModel>();
    final auth = context.watch<AuthViewModel>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Loans')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1050),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: user?.role.isLibrarianOrAdmin == true
                        ? 'Library circulation'
                        : 'Your loans',
                    subtitle: user?.role.isLibrarianOrAdmin == true
                        ? 'Review member activity and manage returns.'
                        : 'Keep track of due dates and your reading history.',
                    actionLabel: 'Register loan',
                    onAction: () => context.push('/loans/new'),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<LoansFilter>(
                    segments: const [
                      ButtonSegment(
                        value: LoansFilter.active,
                        label: Text('Active'),
                        icon: Icon(Icons.bookmark_added_outlined),
                      ),
                      ButtonSegment(
                        value: LoansFilter.all,
                        label: Text('History'),
                        icon: Icon(Icons.history_rounded),
                      ),
                    ],
                    selected: {viewModel.filter},
                    onSelectionChanged: (selected) {
                      viewModel.setFilter(selected.first);
                    },
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: switch (viewModel.state) {
                      LoansLoadState.initial || LoansLoadState.loading =>
                        const Center(child: CircularProgressIndicator()),
                      LoansLoadState.error => ErrorView(
                        message:
                            viewModel.errorMessage ??
                            'Loans could not be loaded.',
                        onRetry: () => viewModel.loadLoans(user),
                      ),
                      LoansLoadState.data => _LoanList(
                        items: viewModel.items,
                        filter: viewModel.filter,
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoanList extends StatelessWidget {
  const _LoanList({required this.items, required this.filter});

  final List<LoanListItem> items;
  final LoansFilter filter;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyState(
        title: filter == LoansFilter.active
            ? 'All caught up'
            : 'No loan history',
        message: filter == LoansFilter.active
            ? 'There are no active loans to show.'
            : 'No past loans are available for this account.',
        icon: Icons.menu_book_outlined,
        action: TextButton.icon(
          onPressed: () => context.push('/loans/new'),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Register a loan'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<LoansViewModel>().loadLoans(
        context.read<AuthViewModel>().user,
      ),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 12),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) => _LoanCard(item: items[index]),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({required this.item});

  final LoanListItem item;

  @override
  Widget build(BuildContext context) {
    final loan = item.loan;
    final isOverdue = loan.isOverdue;
    final statusColor = loan.status == LoanStatus.returned
        ? AppColors.charcoalSoft
        : isOverdue
        ? AppColors.danger
        : AppColors.success;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push('/loans/${loan.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 66,
              decoration: BoxDecoration(
                color: AppColors.ivory,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: AppColors.forest,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.book.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.copy.barcode} · ${item.memberName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    loan.status == LoanStatus.returned
                        ? 'Returned ${_formatDate(loan.returnedAt!)}'
                        : 'Due ${_formatDate(loan.dueAt)}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: isOverdue
                          ? AppColors.danger
                          : AppColors.charcoalSoft,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(
              label: isOverdue ? 'Overdue' : loan.status.label,
              color: statusColor,
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.charcoalSoft,
            ),
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
