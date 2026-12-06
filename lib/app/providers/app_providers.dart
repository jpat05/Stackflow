import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/network/api_client.dart';
import '../../core/storage/secure_storage_service.dart';
import '../../features/auth/data/datasources/fake_auth_datasource.dart';
import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/viewmodels/auth_viewmodel.dart';
import '../../features/auth/domain/usecases/restore_session.dart';
import '../../features/auth/domain/usecases/sign_in.dart';
import '../../features/auth/domain/usecases/sign_out.dart';
import '../../features/auth/domain/usecases/sign_up.dart';
import '../../features/books/data/datasources/fake_books_data_source.dart';
import '../../features/books/data/repositories/fake_books_repository.dart';
import '../../features/books/domain/repositories/books_repository.dart';
import '../../features/books/presentation/viewmodels/books_viewmodel.dart';
import '../../features/books/domain/usecases/get_book_copies.dart';
import '../../features/books/domain/usecases/get_book_details.dart';
import '../../features/books/domain/usecases/get_books.dart';
import '../../features/books/domain/usecases/get_copy.dart';
import '../../features/loans/data/datasources/fake_loans_data_source.dart';
import '../../features/loans/data/repositories/fake_loans_repository.dart';
import '../../features/loans/domain/repositories/loans_repository.dart';
import '../../features/loans/presentation/viewmodels/loans_viewmodel.dart';
import '../../features/loans/domain/usecases/get_loan_details.dart';
import '../../features/loans/domain/usecases/get_loans.dart';
import '../../features/loans/domain/usecases/get_members.dart';
import '../../features/loans/domain/usecases/register_loan.dart';
import '../../features/loans/domain/usecases/return_loan.dart';
import '../../features/profile/data/datasources/fake_profile_data_source.dart';
import '../../features/profile/data/repositories/fake_profile_repository.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/presentation/viewmodels/profile_viewmodel.dart';
import '../../features/profile/presentation/viewmodels/settings_viewmodel.dart';
import '../../features/profile/domain/usecases/get_profile.dart';
import '../../features/profile/domain/usecases/get_settings.dart';
import '../../features/profile/domain/usecases/update_settings.dart';

/// Composition root for application-wide dependencies.
abstract final class AppProviders {
  static final List<SingleChildWidget> providers = [
    Provider<SecureStorageService>(create: (_) => const SecureStorageService()),
    Provider<ApiClient>(
      create: (context) =>
          ApiClient(storage: context.read<SecureStorageService>()),
      dispose: (_, client) => client.dio.close(force: true),
    ),
    Provider<Dio>(create: (context) => context.read<ApiClient>().dio),
    Provider<FakeAuthDataSource>(create: (_) => const FakeAuthDataSource()),
    Provider<AuthRepository>(
      create: (context) =>
          FakeAuthRepository(context.read<FakeAuthDataSource>()),
    ),
    Provider<SignIn>(
      create: (context) => SignIn(context.read<AuthRepository>()),
    ),
    Provider<SignUp>(
      create: (context) => SignUp(context.read<AuthRepository>()),
    ),
    Provider<SignOut>(
      create: (context) => SignOut(context.read<AuthRepository>()),
    ),
    Provider<RestoreSession>(
      create: (context) => RestoreSession(context.read<AuthRepository>()),
    ),
    ChangeNotifierProvider<AuthViewModel>(
      create: (context) => AuthViewModel(
        restoreSession: context.read<RestoreSession>(),
        signIn: context.read<SignIn>(),
        signOut: context.read<SignOut>(),
        signUp: context.read<SignUp>(),
      )..restoreSession(),
    ),
    Provider<FakeBooksDataSource>(create: (_) => FakeBooksDataSource()),
    Provider<BooksRepository>(
      create: (context) =>
          FakeBooksRepository(context.read<FakeBooksDataSource>()),
    ),
    Provider<GetBooks>(
      create: (context) => GetBooks(context.read<BooksRepository>()),
    ),
    Provider<GetBookDetails>(
      create: (context) => GetBookDetails(context.read<BooksRepository>()),
    ),
    Provider<GetBookCopies>(
      create: (context) => GetBookCopies(context.read<BooksRepository>()),
    ),
    Provider<GetCopy>(
      create: (context) => GetCopy(context.read<BooksRepository>()),
    ),
    ChangeNotifierProvider<BooksViewModel>(
      create: (context) =>
          BooksViewModel(context.read<GetBooks>())..loadBooks(),
    ),
    Provider<FakeLoansDataSource>(
      create: (context) =>
          FakeLoansDataSource(context.read<FakeBooksDataSource>()),
    ),
    Provider<LoansRepository>(
      create: (context) =>
          FakeLoansRepository(context.read<FakeLoansDataSource>()),
    ),
    Provider<GetLoans>(
      create: (context) => GetLoans(context.read<LoansRepository>()),
    ),
    Provider<GetLoanDetails>(
      create: (context) => GetLoanDetails(context.read<LoansRepository>()),
    ),
    Provider<RegisterLoan>(
      create: (context) => RegisterLoan(context.read<LoansRepository>()),
    ),
    Provider<ReturnLoan>(
      create: (context) => ReturnLoan(context.read<LoansRepository>()),
    ),
    Provider<GetMembers>(
      create: (context) => GetMembers(context.read<LoansRepository>()),
    ),
    ChangeNotifierProvider<LoansViewModel>(
      create: (context) => LoansViewModel(
        getLoans: context.read<GetLoans>(),
        getBooks: context.read<GetBooks>(),
        getCopy: context.read<GetCopy>(),
        getMembers: context.read<GetMembers>(),
        returnLoan: context.read<ReturnLoan>(),
      )..loadLoans(context.read<AuthViewModel>().user),
    ),
    Provider<FakeProfileDataSource>(create: (_) => FakeProfileDataSource()),
    Provider<ProfileRepository>(
      create: (context) =>
          FakeProfileRepository(context.read<FakeProfileDataSource>()),
    ),
    Provider<GetProfile>(
      create: (context) => GetProfile(context.read<ProfileRepository>()),
    ),
    Provider<GetSettings>(
      create: (context) => GetSettings(context.read<ProfileRepository>()),
    ),
    Provider<UpdateSettings>(
      create: (context) => UpdateSettings(context.read<ProfileRepository>()),
    ),
    ChangeNotifierProvider<ProfileViewModel>(
      create: (context) => ProfileViewModel(context.read<GetProfile>()),
    ),
    ChangeNotifierProvider<SettingsViewModel>(
      create: (context) => SettingsViewModel(
        context.read<GetSettings>(),
        context.read<UpdateSettings>(),
      )..load(),
    ),
  ];
}
