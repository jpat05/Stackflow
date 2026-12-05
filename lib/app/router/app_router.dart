import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/error_view.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/auth/presentation/screens/sign_up_screen.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/books/presentation/screens/book_details_screen.dart';
import '../../features/books/presentation/screens/books_screen.dart';
import '../../features/books/domain/repositories/books_repository.dart';
import '../../features/books/presentation/viewmodels/book_details_viewmodel.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/loans/presentation/screens/loan_registration_screen.dart';
import '../../features/loans/presentation/screens/loan_details_screen.dart';
import '../../features/loans/presentation/screens/loans_screen.dart';
import '../../features/loans/domain/repositories/loans_repository.dart';
import '../../features/loans/presentation/viewmodels/loan_details_viewmodel.dart';
import '../../features/loans/presentation/viewmodels/loan_registration_viewmodel.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import 'app_shell.dart';

/// Tabla de rutas de Stackflow.
///
/// La autenticación vive fuera del shell. Cada uno de los demás destinos es una
/// rama de un único [StatefulShellRoute], de modo que cada pestaña conserva su
/// propia pila de navegación.
abstract final class AppRouter {
  static const _publicLocations = {'/sign-in', '/sign-up'};

  static GoRouter create(AuthViewModel auth) {
    return GoRouter(
      initialLocation: '/home',
      refreshListenable: auth,
      redirect: (context, state) {
        final isAuthenticated = auth.isAuthenticated;
        final location = state.matchedLocation;
        final isPublic = _publicLocations.contains(location);

        if (!isAuthenticated) {
          return isPublic ? null : '/sign-in';
        }

        if (isPublic) return '/home';

        return null;
      },
      errorBuilder: (context, state) =>
          _RouteErrorScreen(message: state.error?.toString()),
      routes: [
        GoRoute(
          path: '/sign-in',
          builder: (context, state) => const SignInScreen(),
        ),
        GoRoute(
          path: '/sign-up',
          builder: (context, state) => const SignUpScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => const HomeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/books',
                  builder: (context, state) => const BooksScreen(),
                  routes: [
                    GoRoute(
                      path: ':bookId',
                      builder: (context, state) {
                        final bookId = int.tryParse(
                          state.pathParameters['bookId'] ?? '',
                        );
                        if (bookId == null || bookId < 1) {
                          return const _RouteErrorScreen(
                            message: 'El identificador del libro no es válido.',
                          );
                        }
                        return ChangeNotifierProvider<BookDetailsViewModel>(
                          create: (context) => BookDetailsViewModel(
                            context.read<BooksRepository>(),
                            bookId,
                          )..load(),
                          child: BookDetailsScreen(bookId: bookId),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/loans',
                  builder: (context, state) => const LoansScreen(),
                  routes: [
                    GoRoute(
                      path: 'new',
                      builder: (context, state) {
                        final user = context.read<AuthViewModel>().user;
                        if (user == null) {
                          return const _RouteErrorScreen(
                            message:
                                'Inicia sesión para registrar un préstamo.',
                          );
                        }
                        return ChangeNotifierProvider<
                          LoanRegistrationViewModel
                        >(
                          create: (context) => LoanRegistrationViewModel(
                            context.read<LoansRepository>(),
                            context.read<BooksRepository>(),
                            user,
                          )..loadOptions(),
                          child: const LoanRegistrationScreen(),
                        );
                      },
                    ),
                    GoRoute(
                      path: ':loanId',
                      builder: (context, state) {
                        final loanId = int.tryParse(
                          state.pathParameters['loanId'] ?? '',
                        );
                        final user = context.read<AuthViewModel>().user;
                        if (loanId == null || loanId < 1) {
                          return const _RouteErrorScreen(
                            message:
                                'El identificador del préstamo no es válido.',
                          );
                        }
                        if (user == null) {
                          return const _RouteErrorScreen(
                            message: 'Inicia sesión para ver el detalle del préstamo.',
                          );
                        }
                        return ChangeNotifierProvider<LoanDetailsViewModel>(
                          create: (context) => LoanDetailsViewModel(
                            context.read<LoansRepository>(),
                            context.read<BooksRepository>(),
                            loanId,
                            user,
                          )..load(),
                          child: const LoanDetailsScreen(),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (context, state) => const ProfileScreen(),
                  routes: [
                    GoRoute(
                      path: 'settings',
                      builder: (context, state) => const SettingsScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: ErrorView(
        title: 'Página no encontrada',
        message: message ?? 'No se pudo abrir la página que buscabas.',
        icon: Icons.explore_off_rounded,
        retryLabel: 'Volver al inicio',
        onRetry: () => context.go('/home'),
      ),
    );
  }
}
