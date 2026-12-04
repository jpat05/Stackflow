import 'package:flutter/foundation.dart';

@immutable
class Settings {
  const Settings({
    this.id = 1,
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

  Settings copyWith({
    int? loanPeriodDays,
    int? maxActiveLoans,
    int? maxRenewals,
    int? renewalPeriodDays,
    int? finePerDayCents,
    int? holdExpiryHours,
    String? currency,
    DateTime? updatedAt,
  }) => Settings(
    loanPeriodDays: loanPeriodDays ?? this.loanPeriodDays,
    maxActiveLoans: maxActiveLoans ?? this.maxActiveLoans,
    maxRenewals: maxRenewals ?? this.maxRenewals,
    renewalPeriodDays: renewalPeriodDays ?? this.renewalPeriodDays,
    finePerDayCents: finePerDayCents ?? this.finePerDayCents,
    holdExpiryHours: holdExpiryHours ?? this.holdExpiryHours,
    currency: currency ?? this.currency,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
