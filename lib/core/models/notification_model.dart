import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/time_ago.dart';
import 'package:flutter/widgets.dart';
import 'package:iconsax/iconsax.dart';

class AppNotification with IdEquality {
  @override
  final int id;
  final IconData icon;
  final String title, body;
  final DateTime? createdAt;
  final bool read;

  /// Мэдэгдлийн төрөл: offer | order | payment | request | system.
  final String type;

  /// Холбогдох объект (`order` + id). Дарахад тухайн захиалга руу шилжинэ.
  final String refType;
  final int refId;
  AppNotification({
    required this.id,
    required this.icon,
    required this.title,
    required this.body,
    this.createdAt,
    this.read = false,
    this.type = '',
    this.refType = '',
    this.refId = 0,
  });

  factory AppNotification.fromJson(Map j) => AppNotification(
    id: toInt(j['id']),
    icon: _iconOf('${j['type'] ?? ''}'),
    title: '${j['title'] ?? ''}',
    body: '${j['body'] ?? ''}',
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
    read: toBool(j['read']),
    type: '${j['type'] ?? ''}',
    refType: '${j['ref_type'] ?? ''}',
    refId: toInt(j['ref_id']),
  );

  static IconData _iconOf(String type) => switch (type) {
    'offer' => Iconsax.receipt_2,
    'order' => Iconsax.tick_circle,
    'payment' => Iconsax.wallet_2,
    'request' => Iconsax.document_text,
    _ => Iconsax.notification,
  };

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    icon: icon,
    title: title,
    body: body,
    createdAt: createdAt,
    read: read ?? this.read,
    type: type,
    refType: refType,
    refId: refId,
  );

  bool get isOrder => refType == 'order' && refId > 0;

  /// Дэлгүүрт шинэ хүсэлт ирсэн мэдэгдэл — дарахад самбарын "Ирсэн" таб руу шилжинэ.
  bool get isNewRequest =>
      type == 'request' && refType == 'request' && refId > 0;

  /// Данс солих хүсэлт батлагдсан / татгалзсан мэдэгдэл (дэлгүүрт).
  bool get isBankRequest => refType == 'bank_request';

  String get age => timeAgo(createdAt);
}
