import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/auth/data/datasources/fake_auth_datasource.dart';
import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/books/data/datasources/fake_books_data_source.dart';
import '../../features/books/data/repositories/fake_books_repository.dart';
import '../../features/books/domain/repositories/books_repository.dart';
import '../../features/books/presentation/viewmodels/books_viewmodel.dart';
import '../../features/loans/data/datasources/fake_loans_data_source.dart';
import '../../features/loans/data/repositories/fake_loans_repository.dart';
import '../../features/loans/domain/repositories/loans_repository.dart';
import '../../features/loans/presentation/viewmodels/loans_viewmodel.dart';

/// Composition root for application-wide dependencies.
abstract final class AppProviders {
  static final List<SingleChildWidget> providers = [
    Provider<FakeAuthDataSource>(create: (_) => const FakeAuthDataSource()),
    Provider<AuthRepository>(
      create: (context) =>
          FakeAuthRepository(context.read<FakeAuthDataSource>()),
    ),
    ChangeNotifierProvider<AuthViewModel>(
      create: (context) =>
          AuthViewModel(context.read<AuthRepository>())..restoreSession(),
    ),
    Provider<FakeBooksDataSource>(create: (_) => FakeBooksDataSource()),
    Provider<BooksRepository>(
      create: (context) =>
          FakeBooksRepository(context.read<FakeBooksDataSource>()),
    ),
    ChangeNotifierProvider<BooksViewModel>(
      create: (context) =>
          BooksViewModel(context.read<BooksRepository>())..loadBooks(),
    ),
    Provider<FakeLoansDataSource>(
      create: (context) =>
          FakeLoansDataSource(context.read<FakeBooksDataSource>()),
    ),
    Provider<LoansRepository>(
      create: (context) =>
          FakeLoansRepository(context.read<FakeLoansDataSource>()),
    ),
    ChangeNotifierProvider<LoansViewModel>(
      create: (context) => LoansViewModel(
        context.read<LoansRepository>(),
        context.read<BooksRepository>(),
      )..loadLoans(context.read<AuthViewModel>().user),
    ),
  ];
}
