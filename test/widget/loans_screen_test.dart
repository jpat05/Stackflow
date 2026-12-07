import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:stackflow/features/auth/data/datasources/fake_auth_datasource.dart';
import 'package:stackflow/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:stackflow/features/auth/domain/usecases/restore_session.dart';
import 'package:stackflow/features/auth/domain/usecases/sign_in.dart';
import 'package:stackflow/features/auth/domain/usecases/sign_out.dart';
import 'package:stackflow/features/auth/domain/usecases/sign_up.dart';
import 'package:stackflow/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:stackflow/features/books/data/datasources/fake_books_data_source.dart';
import 'package:stackflow/features/books/data/repositories/fake_books_repository.dart';
import 'package:stackflow/features/books/domain/usecases/get_books.dart';
import 'package:stackflow/features/books/domain/usecases/get_copy.dart';
import 'package:stackflow/features/loans/data/datasources/fake_loans_data_source.dart';
import 'package:stackflow/features/loans/data/repositories/fake_loans_repository.dart';
import 'package:stackflow/features/loans/domain/usecases/get_loans.dart';
import 'package:stackflow/features/loans/domain/usecases/get_members.dart';
import 'package:stackflow/features/loans/domain/usecases/return_loan.dart';
import 'package:stackflow/features/loans/presentation/screens/loans_screen.dart';
import 'package:stackflow/features/loans/presentation/viewmodels/loans_viewmodel.dart';

Future<AuthViewModel> signIn(WidgetTester tester, String email) async {
  final repository = const FakeAuthRepository(FakeAuthDataSource());
  final viewModel = AuthViewModel(
    restoreSession: RestoreSession(repository),
    signIn: SignIn(repository),
    signOut: SignOut(repository),
    signUp: SignUp(repository),
  );
  final signedIn = await tester.runAsync(
    () => viewModel.signIn(email: email, password: 'correct horse'),
  );
  expect(signedIn, isTrue);
  return viewModel;
}

LoansViewModel buildLoansViewModel() {
  final booksDataSource = FakeBooksDataSource();
  final booksRepository = FakeBooksRepository(booksDataSource);
  final loansRepository = FakeLoansRepository(
    FakeLoansDataSource(booksDataSource),
  );
  return LoansViewModel(
    getLoans: GetLoans(loansRepository),
    getBooks: GetBooks(booksRepository),
    getCopy: GetCopy(booksRepository),
    getMembers: GetMembers(loansRepository),
    returnLoan: ReturnLoan(loansRepository),
  );
}

void main() {
  testWidgets('staff loans screen exposes member and overdue filters', (
    tester,
  ) async {
    final auth = await signIn(tester, 'librarian@stackflow.com');
    final loans = buildLoansViewModel();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthViewModel>.value(value: auth),
          ChangeNotifierProvider<LoansViewModel>.value(value: loans),
        ],
        child: const MaterialApp(home: LoansScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Circulación de la biblioteca'), findsOneWidget);
    expect(find.text('Miembro'), findsOneWidget);
    expect(find.text('Vencidos'), findsOneWidget);
    expect(find.text('Historial'), findsOneWidget);
  });

  testWidgets('member loans screen hides the staff member filter', (
    tester,
  ) async {
    final auth = await signIn(tester, 'reader@stackflow.com');
    final loans = buildLoansViewModel();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthViewModel>.value(value: auth),
          ChangeNotifierProvider<LoansViewModel>.value(value: loans),
        ],
        child: const MaterialApp(home: LoansScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tus préstamos'), findsOneWidget);
    expect(find.text('Miembro'), findsNothing);
    expect(find.text('Vencidos'), findsOneWidget);
  });
}
