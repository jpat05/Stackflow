import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/network/api_client.dart';
import '../../core/network/auth_token_store.dart';
import '../../features/auth/data/datasources/remote_auth_data_source.dart';
import '../../features/auth/data/repositories/remote_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/books/data/datasources/remote_books_data_source.dart';
import '../../features/books/data/repositories/remote_books_repository.dart';
import '../../features/books/domain/repositories/books_repository.dart';
import '../../features/books/presentation/viewmodels/books_viewmodel.dart';
import '../../features/loans/data/datasources/remote_loans_data_source.dart';
import '../../features/loans/data/repositories/remote_loans_repository.dart';
import '../../features/loans/domain/repositories/loans_repository.dart';
import '../../features/loans/presentation/viewmodels/loans_viewmodel.dart';
import '../../features/profile/data/datasources/remote_profile_data_source.dart';
import '../../features/profile/data/repositories/remote_profile_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/presentation/viewmodels/profile_viewmodel.dart';
import '../../features/profile/presentation/viewmodels/settings_viewmodel.dart';

/// Composition root for application-wide dependencies.
abstract final class AppProviders {
  static final List<SingleChildWidget> providers = _buildProviders();

  static List<SingleChildWidget> _buildProviders() {
    final tokenStore = AuthTokenStore();
    final dio = createApiClient(tokenStore);

    return [
      Provider<AuthRepository>(
        create: (_) =>
            RemoteAuthRepository(RemoteAuthDataSource(dio, tokenStore)),
      ),
      ChangeNotifierProvider<AuthViewModel>(
        create: (context) =>
            AuthViewModel(context.read<AuthRepository>())..restoreSession(),
      ),
      Provider<BooksRepository>(
        create: (_) => RemoteBooksRepository(RemoteBooksDataSource(dio)),
      ),
      ChangeNotifierProvider<BooksViewModel>(
        create: (context) => BooksViewModel(context.read<BooksRepository>()),
      ),
      Provider<LoansRepository>(
        create: (_) => RemoteLoansRepository(RemoteLoansDataSource(dio)),
      ),
      ChangeNotifierProvider<LoansViewModel>(
        create: (context) => LoansViewModel(
          context.read<LoansRepository>(),
          context.read<BooksRepository>(),
        )..loadLoans(context.read<AuthViewModel>().user),
      ),
      Provider<ProfileRepository>(
        create: (_) => RemoteProfileRepository(RemoteProfileDataSource(dio)),
      ),
      ChangeNotifierProvider<ProfileViewModel>(
        create: (context) =>
            ProfileViewModel(context.read<ProfileRepository>()),
      ),
      ChangeNotifierProvider<SettingsViewModel>(
        create: (context) =>
            SettingsViewModel(context.read<ProfileRepository>()),
      ),
    ];
  }
}
