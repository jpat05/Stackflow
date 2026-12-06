import '../../domain/entities/settings.dart';

class SettingsInputModel {
  const SettingsInputModel({
    required this.loanPeriodDays,
    required this.maxActiveLoans,
    required this.maxRenewals,
    required this.renewalPeriodDays,
    required this.finePerDayCents,
    required this.holdExpiryHours,
    required this.currency,
  });

  final int loanPeriodDays;
  final int maxActiveLoans;
  final int maxRenewals;
  final int renewalPeriodDays;
  final int finePerDayCents;
  final int holdExpiryHours;
  final String currency;

  factory SettingsInputModel.fromEntity(Settings settings) =>
      SettingsInputModel(
        loanPeriodDays: settings.loanPeriodDays,
        maxActiveLoans: settings.maxActiveLoans,
        maxRenewals: settings.maxRenewals,
        renewalPeriodDays: settings.renewalPeriodDays,
        finePerDayCents: settings.finePerDayCents,
        holdExpiryHours: settings.holdExpiryHours,
        currency: settings.currency,
      );

  Map<String, dynamic> toJson() => {
    'loan_period_days': loanPeriodDays,
    'max_active_loans': maxActiveLoans,
    'max_renewals': maxRenewals,
    'renewal_period_days': renewalPeriodDays,
    'fine_per_day_cents': finePerDayCents,
    'hold_expiry_hours': holdExpiryHours,
    'currency': currency,
  };
}
