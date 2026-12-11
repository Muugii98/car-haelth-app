import 'package:car_health/core/utils/json.dart';

/// Дэлгүүрийн данс солих хүсэлт (`/api/shop/bank-request`).
/// Админ батлахад л дэлгүүрийн данс солигдоно; тэр хүртэл хуучин данс хэрэглэгчдэд харагдана.
class BankRequest {
  final int id;
  final String bankName, bankAccount, bankAccountName;
  final String note;

  /// pending | approved | rejected | cancelled
  final String status;

  /// Админы тайлбар (татгалзсан шалтгаан).
  final String adminNote;
  final DateTime? createdAt, reviewedAt;

  const BankRequest({
    required this.id,
    required this.bankName,
    required this.bankAccount,
    required this.bankAccountName,
    this.note = '',
    required this.status,
    this.adminNote = '',
    this.createdAt,
    this.reviewedAt,
  });

  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';

  String get bankText => [
    bankName,
    bankAccount,
    bankAccountName,
  ].where((s) => s.isNotEmpty).join(' · ');

  static BankRequest? fromJson(Object? v) {
    final j = mapOrNull(v);
    if (j == null) return null;
    DateTime? date(Object? d) =>
        d == null ? null : DateTime.tryParse('$d')?.toLocal();
    return BankRequest(
      id: toInt(j['id']),
      bankName: '${j['bank_name'] ?? ''}',
      bankAccount: '${j['bank_account'] ?? ''}',
      bankAccountName: '${j['bank_account_name'] ?? ''}',
      note: '${j['note'] ?? ''}',
      status: '${j['status'] ?? ''}',
      adminNote: '${j['admin_note'] ?? ''}',
      createdAt: date(j['created_at']),
      reviewedAt: date(j['reviewed_at']),
    );
  }
}
