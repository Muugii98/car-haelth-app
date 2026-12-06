import 'package:car_health/core/models/id_equality.dart';
import 'package:car_health/core/constants/roles.dart';
import 'package:car_health/core/utils/json.dart';

/// Бүртгүүлэхэд сонгох эрх (backend: GET /api/auth/role, `roles` хүснэгт).
class AppRole with IdEquality {
  @override
  final int id;
  final String name, displayName, description;
  const AppRole(this.id, this.name, this.displayName, this.description);

  factory AppRole.fromJson(Map j) => AppRole(
    toInt(j['id']),
    '${j['name'] ?? ''}',
    '${j['display_name'] ?? j['name'] ?? ''}',
    '${j['description'] ?? ''}',
  );

  /// Дэлгүүр эсвэл засварын газар (нэр, хаяг бүхий бизнес).
  bool get isBusiness => Roles.isBusiness(id);
}
