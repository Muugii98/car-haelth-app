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
  AppNotification({
    required this.id,
    required this.icon,
    required this.title,
    required this.body,
    this.createdAt,
    this.read = false,
  });

  factory AppNotification.fromJson(Map j) => AppNotification(
    id: toInt(j['id']),
    icon: _iconOf('${j['type'] ?? ''}'),
    title: '${j['title'] ?? ''}',
    body: '${j['body'] ?? ''}',
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
    read: toBool(j['read']),
  );

  static IconData _iconOf(String type) => switch (type) {
    'offer' => Iconsax.receipt_2,
    'order' => Iconsax.tick_circle,
    'payment' => Iconsax.wallet_2,
    _ => Iconsax.notification,
  };

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    icon: icon,
    title: title,
    body: body,
    createdAt: createdAt,
    read: read ?? this.read,
  );

  String get age => timeAgo(createdAt);
}
