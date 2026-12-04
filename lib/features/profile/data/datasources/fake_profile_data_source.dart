import '../../domain/entities/settings.dart';
import '../../domain/entities/user.dart';

class FakeProfileDataSource {
  FakeProfileDataSource()
    : _settings = Settings(
        loanPeriodDays: 14,
        maxActiveLoans: 5,
        maxRenewals: 2,
        renewalPeriodDays: 7,
        finePerDayCents: 25,
        holdExpiryHours: 48,
        currency: 'USD',
        updatedAt: DateTime.now(),
      );

  Settings _settings;

  static const _delay = Duration(milliseconds: 220);

  Future<User> getProfile(User authenticatedUser) async {
    await Future<void>.delayed(_delay);
    return authenticatedUser;
  }

  Future<Settings> getSettings() async {
    await Future<void>.delayed(_delay);
    return _settings;
  }

  Future<Settings> updateSettings(Settings settings) async {
    await Future<void>.delayed(_delay);
    _settings = settings.copyWith(
      currency: settings.currency.toUpperCase(),
      updatedAt: DateTime.now(),
    );
    return _settings;
  }
}
