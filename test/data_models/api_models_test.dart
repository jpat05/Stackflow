import 'package:flutter_test/flutter_test.dart';
import 'package:stackflow/features/auth/data/models/session_model.dart';
import 'package:stackflow/features/books/data/models/book_copy_model.dart';
import 'package:stackflow/features/books/data/models/book_model.dart';
import 'package:stackflow/features/loans/data/models/loan_model.dart';
import 'package:stackflow/features/profile/data/models/settings_model.dart';
import 'package:stackflow/features/auth/domain/entities/app_user.dart';
import 'package:stackflow/features/books/domain/entities/book_copy.dart';
import 'package:stackflow/features/loans/domain/entities/loan.dart';

void main() {
  group('Atrium response models', () {
    test('maps snake-case session fields to domain entities', () {
      final session = SessionModel.fromJson({
        'token': 'opaque-token',
        'token_type': 'Bearer',
        'expires_at': '2026-12-06T20:00:00Z',
        'user': {
          'id': 8,
          'email': 'reader@example.test',
          'full_name': 'Reader One',
          'role': 'member',
          'status': 'active',
          'created_at': '2026-12-01T10:00:00Z',
          'updated_at': '2026-12-01T10:00:00Z',
        },
      }).toEntity();

      expect(session.token, 'opaque-token');
      expect(session.user.role, UserRole.member);
      expect(session.user.fullName, 'Reader One');
    });

    test('maps book and copy contract enums to frontend entities', () {
      final book = BookModel.fromJson({
        'id': 2,
        'title': 'Example',
        'publisher_id': 3,
        'published_year': 2020,
        'page_count': 123,
        'created_at': '2026-12-01T10:00:00Z',
        'updated_at': '2026-12-01T10:00:00Z',
      }).toEntity();
      final copy = BookCopyModel.fromJson({
        'id': 4,
        'book_id': 2,
        'barcode': 'B-004',
        'status': 'on_loan',
        'condition': 'new',
        'created_at': '2026-12-01T10:00:00Z',
        'updated_at': '2026-12-01T10:00:00Z',
      }).toEntity();

      expect(book.title, 'Example');
      expect(book.publisherId, 3);
      expect(copy.status, CopyStatus.onLoan);
      expect(copy.condition, CopyCondition.newCondition);
    });

    test('maps loan dates and nullable return timestamp', () {
      final loan = LoanModel.fromJson({
        'id': 5,
        'copy_id': 4,
        'user_id': 8,
        'status': 'active',
        'borrowed_at': '2026-12-01T10:00:00Z',
        'due_at': '2026-12-15T10:00:00Z',
        'renewals_count': 0,
        'created_at': '2026-12-01T10:00:00Z',
        'updated_at': '2026-12-01T10:00:00Z',
      }).toEntity();

      expect(loan.status, LoanStatus.active);
      expect(loan.copyId, 4);
      expect(loan.returnedAt, isNull);
    });

    test('maps library settings contract fields', () {
      final settings = SettingsModel.fromJson({
        'id': 1,
        'loan_period_days': 14,
        'max_active_loans': 5,
        'max_renewals': 2,
        'renewal_period_days': 7,
        'fine_per_day_cents': 50,
        'hold_expiry_hours': 48,
        'currency': 'USD',
        'updated_at': '2026-12-01T10:00:00Z',
      }).toEntity();

      expect(settings.loanPeriodDays, 14);
      expect(settings.finePerDayCents, 50);
      expect(settings.currency, 'USD');
    });
  });
}
