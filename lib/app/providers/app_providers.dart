import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../features/auth/data/datasources/fake_auth_datasource.dart';
import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';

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
  ];
}
