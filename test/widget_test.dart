import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:stackflow/features/auth/data/datasources/fake_auth_datasource.dart';
import 'package:stackflow/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:stackflow/features/auth/domain/usecases/restore_session.dart';
import 'package:stackflow/features/auth/domain/usecases/sign_in.dart';
import 'package:stackflow/features/auth/domain/usecases/sign_out.dart';
import 'package:stackflow/features/auth/domain/usecases/sign_up.dart';
import 'package:stackflow/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:stackflow/features/auth/presentation/viewmodels/auth_viewmodel.dart';

void main() {
  testWidgets('Sign in screen renders the authentication form', (tester) async {
    final repository = const FakeAuthRepository(FakeAuthDataSource());
    final viewModel = AuthViewModel(
      restoreSession: RestoreSession(repository),
      signIn: SignIn(repository),
      signOut: SignOut(repository),
      signUp: SignUp(repository),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthViewModel>.value(
        value: viewModel,
        child: const MaterialApp(home: SignInScreen()),
      ),
    );

    expect(find.text('Sign in to Stackflow'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });
}
