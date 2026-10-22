/// Бүртгүүлэхэд сонгох эрх (backend: GET /api/auth/role, `roles` хүснэгт).
class AppRole {
  final int id;
  final String name, displayName, description;
  const AppRole(this.id, this.name, this.displayName, this.description);

  factory AppRole.fromJson(Map j) => AppRole(
    (j['id'] as num).toInt(),
    '${j['name'] ?? ''}',
    '${j['display_name'] ?? j['name'] ?? ''}',
    '${j['description'] ?? ''}',
  );

  /// Дэлгүүр эсвэл засварын газар (нэр, хаяг бүхий бизнес).
  bool get isBusiness => id == 3 || id == 5;
}
