import 'package:flutter_test/flutter_test.dart';

import 'package:stackflow/features/auth/domain/entities/app_user.dart';
import 'package:stackflow/features/profile/data/datasources/fake_profile_data_source.dart';
import 'package:stackflow/features/profile/data/repositories/fake_profile_repository.dart';
import 'package:stackflow/features/profile/domain/usecases/get_settings.dart';
import 'package:stackflow/features/profile/domain/usecases/update_settings.dart';
import 'package:stackflow/features/profile/presentation/viewmodels/settings_viewmodel.dart';

AppUser buildUser(UserRole role) => AppUser(
  id: 1,
  email: 'demo@stackflow.com',
  fullName: 'Demo',
  role: role,
  status: UserStatus.active,
);

SettingsViewModel buildViewModel() {
  final repository = FakeProfileRepository(FakeProfileDataSource());
  return SettingsViewModel(GetSettings(repository), UpdateSettings(repository));
}

void main() {
  group('SettingsViewModel', () {
    test('carga los ajustes de la biblioteca', () async {
      final viewModel = buildViewModel();

      await viewModel.load();

      expect(viewModel.state, SettingsLoadState.data);
      expect(viewModel.settings, isNotNull);
      expect(viewModel.settings?.currency, 'USD');
      expect(viewModel.settings?.loanPeriodDays, 14);
    });

    test('un miembro no puede guardar los ajustes', () async {
      final viewModel = buildViewModel();
      await viewModel.load();

      final saved = await viewModel.save(
        viewModel.settings!.copyWith(loanPeriodDays: 21),
        buildUser(UserRole.member),
      );

      expect(saved, isFalse);
      expect(
        viewModel.errorMessage,
        'Solo los administradores pueden actualizar los ajustes de la biblioteca.',
      );
      expect(viewModel.settings?.loanPeriodDays, 14);
    });

    test('un administrador puede guardar los ajustes', () async {
      final viewModel = buildViewModel();
      await viewModel.load();

      final saved = await viewModel.save(
        viewModel.settings!.copyWith(loanPeriodDays: 21, currency: 'eur'),
        buildUser(UserRole.admin),
      );

      expect(saved, isTrue);
      expect(viewModel.state, SettingsLoadState.data);
      expect(viewModel.settings?.loanPeriodDays, 21);
      expect(viewModel.settings?.currency, 'EUR');
    });
  });
}
