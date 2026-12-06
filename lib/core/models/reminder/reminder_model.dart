import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/models/id_equality.dart';

/// Машины хугацаат сануулга (тос солих, даатгал, татвар гэх мэт). Төхөөрөмжид хадгалагдана.
class Reminder with IdEquality {
  @override
  final int id;
  final String title;
  final DateTime due;

  /// Машины нэр (заавал биш).
  final String car;
  const Reminder({
    required this.id,
    required this.title,
    required this.due,
    this.car = '',
  });

  factory Reminder.fromJson(Map j) => Reminder(
    id: toInt(j['id']),
    title: '${j['title'] ?? ''}',
    due: DateTime.tryParse('${j['due'] ?? ''}') ?? DateTime.now(),
    car: '${j['car'] ?? ''}',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'due': due.toIso8601String(),
    'car': car,
  };

  /// Дуусах хүртэлх хоног (өнөөдөр = 0, хэтэрсэн = сөрөг).
  int get daysLeft {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(due.year, due.month, due.day).difference(today).inDays;
  }

  bool get overdue => daysLeft < 0;
  bool get soon => daysLeft >= 0 && daysLeft <= 30;
}
