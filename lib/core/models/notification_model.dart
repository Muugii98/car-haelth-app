import 'package:car_health/core/utils/time_ago.dart';
import 'package:flutter/widgets.dart';
import 'package:iconsax/iconsax.dart';

class AppNotification {
  final int id;
  final IconData icon;
  final String title, body;
  final DateTime? createdAt;
  bool read;
  AppNotification({
    required this.id,
    required this.icon,
    required this.title,
    required this.body,
    this.createdAt,
    this.read = false,
  });

  factory AppNotification.fromJson(Map j) => AppNotification(
    id: j['id'] as int,
    icon: _iconOf('${j['type'] ?? ''}'),
    title: '${j['title'] ?? ''}',
    body: '${j['body'] ?? ''}',
    createdAt: DateTime.tryParse('${j['created_at'] ?? ''}')?.toLocal(),
    read: j['read'] == true,
  );

  static IconData _iconOf(String type) => switch (type) {
    'offer' => Iconsax.receipt_2,
    'order' => Iconsax.tick_circle,
    'payment' => Iconsax.wallet_2,
    _ => Iconsax.notification,
  };

  String get age => timeAgo(createdAt);
}
