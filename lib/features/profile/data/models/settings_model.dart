import '../../domain/entities/settings.dart';

class SettingsModel {
  const SettingsModel({
    required this.id,
    required this.loanPeriodDays,
    required this.maxActiveLoans,
    required this.maxRenewals,
    required this.renewalPeriodDays,
    required this.finePerDayCents,
    required this.holdExpiryHours,
    required this.currency,
    required this.updatedAt,
  });

  final int id;
  final int loanPeriodDays;
  final int maxActiveLoans;
  final int maxRenewals;
  final int renewalPeriodDays;
  final int finePerDayCents;
  final int holdExpiryHours;
  final String currency;
  final DateTime updatedAt;

  factory SettingsModel.fromJson(Map<String, dynamic> json) => SettingsModel(
    id: json['id'] as int,
    loanPeriodDays: json['loan_period_days'] as int,
    maxActiveLoans: json['max_active_loans'] as int,
    maxRenewals: json['max_renewals'] as int,
    renewalPeriodDays: json['renewal_period_days'] as int,
    finePerDayCents: json['fine_per_day_cents'] as int,
    holdExpiryHours: json['hold_expiry_hours'] as int,
    currency: json['currency'] as String,
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );

  Settings toEntity() => Settings(
    id: id,
    loanPeriodDays: loanPeriodDays,
    maxActiveLoans: maxActiveLoans,
    maxRenewals: maxRenewals,
    renewalPeriodDays: renewalPeriodDays,
    finePerDayCents: finePerDayCents,
    holdExpiryHours: holdExpiryHours,
    currency: currency,
    updatedAt: updatedAt,
  );
}
