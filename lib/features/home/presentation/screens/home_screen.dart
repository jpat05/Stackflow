import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../../books/presentation/viewmodels/books_viewmodel.dart';
import '../../../loans/domain/entities/loan.dart';
import '../../../loans/presentation/viewmodels/loans_viewmodel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    final user = context.watch<AuthViewModel>().user;
    final books = context.watch<BooksViewModel>();
    final loans = context.watch<LoansViewModel>();
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Buenos días'
        : hour < 18
        ? 'Buenas tardes'
        : 'Buenas noches';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _HomeHeader(greeting: greeting, user: user),
                  const SizedBox(height: 24),
                  _HeroPanel(
                    firstName: user?.firstName ?? 'Lector',
                    isStaff: user?.role.isLibrarianOrAdmin ?? false,
                  ),
                  const SizedBox(height: 28),
                  _LibraryOverview(
                    books: books,
                    loans: loans,
                    isStaff: user?.role.isLibrarianOrAdmin ?? false,
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(
                    title: 'Accesos rápidos',
                    subtitle: 'Tus destinos más usados de la biblioteca',
                  ),
                  const SizedBox(height: 12),
                  _QuickAccess(isStaff: user?.role.isLibrarianOrAdmin ?? false),
                  const SizedBox(height: 28),
                  const _QuotePanel(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.greeting, required this.user});

  final String greeting;
  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.ochre,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${user?.firstName ?? 'Lector'}, bienvenido de nuevo.',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Así está tu biblioteca hoy.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Tooltip(
          message: user?.fullName ?? 'Lector de Stackflow',
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.forest,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ochre, width: 2),
            ),
            child: Text(
              user?.initials ?? 'S',
              style: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.ivory,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.firstName, required this.isStaff});

  final String firstName;
  final bool isStaff;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: AppColors.forest,
        child: Stack(
          children: [
            Positioned(
              top: -70,
              right: -50,
              child: Container(
                width: 230,
                height: 230,
                decoration: BoxDecoration(
                  color: AppColors.ochre.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isStaff ? 'RESUMEN DE LA BIBLIOTECA' : 'ESTA SEMANA EN LA BIBLIOTECA',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.ochre,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isStaff
                        ? 'Bienvenido de nuevo, $firstName.'
                        : 'Encuentra tu próxima lectura, $firstName.',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: AppColors.ivory,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Text(
                      isStaff
                          ? 'Revisa la actividad de circulación o registra un préstamo para un miembro.'
                          : 'Explora las novedades, revisa la disponibilidad y pide prestado en pocos toques.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.ivory.withValues(alpha: 0.76),
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () => context.go(isStaff ? '/loans/new' : '/books'),
                    icon: Icon(
                      isStaff ? Icons.add_rounded : Icons.menu_book_rounded,
                      size: 18,
                    ),
                    label: Text(isStaff ? 'Registrar un préstamo' : 'Explorar el catálogo'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ochre,
                      foregroundColor: AppColors.charcoal,
                      minimumSize: const Size(0, 50),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: theme.textTheme.labelLarge,
                    ),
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

class _QuickAccess extends StatelessWidget {
  const _QuickAccess({required this.isStaff});

  final bool isStaff;

  @override
  Widget build(BuildContext context) {
    final items = [
      const _QuickItem(
        title: 'Catálogo',
        subtitle: 'Explorar libros',
        icon: Icons.menu_book_rounded,
        route: '/books',
      ),
      _QuickItem(
        title: 'Préstamos',
        subtitle: isStaff ? 'Circulación de la biblioteca' : 'Tus préstamos y devoluciones',
        icon: Icons.swap_horiz_rounded,
        route: '/loans',
      ),
      const _QuickItem(
        title: 'Perfil',
        subtitle: 'Tu cuenta',
        icon: Icons.person_outline_rounded,
        route: '/profile',
      ),
      const _QuickItem(
        title: 'Ajustes',
        subtitle: 'Política de la biblioteca',
        icon: Icons.tune_rounded,
        route: '/profile/settings',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final columns = constraints.maxWidth >= 900 ? 4 : 2;
        final itemWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: itemWidth,
                height: 140,
                child: _QuickCard(item: item),
              ),
          ],
        );
      },
    );
  }
}

  class _LibraryOverview extends StatelessWidget {
    const _LibraryOverview({
      required this.books,
      required this.loans,
      required this.isStaff,
    });

    final BooksViewModel books;
    final LoansViewModel loans;
    final bool isStaff;

    @override
    Widget build(BuildContext context) {
      if (loans.state == LoansLoadState.error) {
        return SizedBox(
          height: 280,
          child: ErrorView(
            title: 'Resumen de préstamos no disponible',
            message: loans.errorMessage ?? 'No se pudo cargar el resumen.',
            onRetry: () => loans.loadLoans(
              context.read<AuthViewModel>().user,
              force: true,
            ),
          ),
        );
      }

      final activeLoans = loans.allItems
          .where((item) => item.loan.status == LoanStatus.active)
          .toList(growable: false);
      final overdueCount = activeLoans.where((item) => item.loan.isOverdue).length;
      final dueSoonCount = activeLoans.where((item) {
        final remaining = item.loan.dueAt.difference(DateTime.now());
        return !item.loan.isOverdue && remaining <= const Duration(days: 3);
      }).length;
      final isLoading =
          loans.state == LoansLoadState.initial ||
          loans.state == LoansLoadState.loading ||
          books.state == BooksLoadState.initial ||
          books.state == BooksLoadState.loading;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: isStaff ? 'La biblioteca en resumen' : 'Tu biblioteca hoy',
            subtitle: isStaff
                ? 'Una vista rápida del catálogo y la circulación.'
                : 'Una vista rápida de tu catálogo y circulación.',
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const LinearProgressIndicator(minHeight: 3)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 10.0;
                final columns = constraints.maxWidth >= 720 ? 4 : 2;
                final width =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    _SummaryCard(
                      width: width,
                      label: 'Títulos del catálogo',
                      value: '${books.books.length}',
                      icon: Icons.menu_book_rounded,
                    ),
                    _SummaryCard(
                      width: width,
                      label: 'Préstamos activos',
                      value: '${activeLoans.length}',
                      icon: Icons.bookmark_added_outlined,
                    ),
                    _SummaryCard(
                      width: width,
                      label: 'Vencen en 3 días',
                      value: '$dueSoonCount',
                      icon: Icons.event_outlined,
                      accent: AppColors.warning,
                    ),
                    _SummaryCard(
                      width: width,
                      label: 'Vencidos',
                      value: '$overdueCount',
                      icon: Icons.notification_important_outlined,
                      accent: overdueCount == 0
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ],
                );
              },
            ),
          const SizedBox(height: 20),
          SectionHeader(
            title: isStaff ? 'Circulación activa' : 'Préstamos recientes',
            subtitle: isStaff
                ? 'Préstamos actuales y próximas fechas de devolución.'
                : 'Tu lectura actual y fechas de devolución.',
            actionLabel: 'Todos los préstamos',
            onAction: () => context.go('/loans'),
          ),
          const SizedBox(height: 10),
          if (loans.state == LoansLoadState.loading ||
              loans.state == LoansLoadState.initial)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: CircularProgressIndicator(),
              ),
            )
          else if (activeLoans.isEmpty)
            const SizedBox(
              height: 180,
              child: EmptyState(
                title: 'No hay préstamos activos',
                message: 'Tu próximo libro favorito te espera en el catálogo.',
                icon: Icons.auto_stories_outlined,
              ),
            )
          else
            for (final item in activeLoans.take(3)) ...[
              _RecentLoanCard(
                title: item.book.title,
                copyLabel: item.copy.barcode,
                dueAt: item.loan.dueAt,
                isOverdue: item.loan.isOverdue,
                onTap: () => context.push('/loans/${item.loan.id}'),
              ),
              const SizedBox(height: 8),
            ],
        ],
      );
    }
  }

  class _SummaryCard extends StatelessWidget {
    const _SummaryCard({
      required this.width,
      required this.label,
      required this.value,
      required this.icon,
      this.accent = AppColors.forest,
    });

    final double width;
    final String label;
    final String value;
    final IconData icon;
    final Color accent;

    @override
    Widget build(BuildContext context) {
      final theme = Theme.of(context);
      return SizedBox(
        width: width,
        child: AppCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, size: 22, color: accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: theme.textTheme.headlineSmall),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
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

  class _RecentLoanCard extends StatelessWidget {
    const _RecentLoanCard({
      required this.title,
      required this.copyLabel,
      required this.dueAt,
      required this.isOverdue,
      required this.onTap,
    });

    final String title;
    final String copyLabel;
    final DateTime dueAt;
    final bool isOverdue;
    final VoidCallback onTap;

    @override
    Widget build(BuildContext context) {
      return AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            const Icon(Icons.menu_book_rounded, color: AppColors.forest),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    '$copyLabel · Vence el ${_formatDate(dueAt)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isOverdue ? AppColors.danger : AppColors.charcoalSoft,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isOverdue ? AppColors.danger : AppColors.charcoalSoft,
            ),
          ],
        ),
      );
    }
  }

  String _formatDate(DateTime date) =>
      '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';

class _QuickCard extends StatelessWidget {
  const _QuickCard({required this.item});

  final _QuickItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(18),
      onTap: () => context.go(item.route),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.ochre.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, size: 20, color: AppColors.forest),
          ),
          const Spacer(),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            item.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _QuotePanel extends StatelessWidget {
  const _QuotePanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      color: AppColors.ivoryDeep,
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '“',
            style: theme.textTheme.displayMedium?.copyWith(
              color: AppColors.ochre,
              height: 0.8,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Una biblioteca no es un lujo, sino una de las necesidades de la vida.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '— HENRY WARD BEECHER',
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickItem {
  const _QuickItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
}
