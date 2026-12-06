/// Backend-ийн `roles` хүснэгтийн id-ууд. Эрхийн дугаарыг зөвхөн эндээс авна.
abstract final class Roles {
  static const user = 2;
  static const shop = 3;
  static const repair = 5;

  /// Дэлгүүр эсвэл засварын газар (`shops` хүснэгтэд бүртгэлтэй бизнес).
  static bool isBusiness(int? id) => id == shop || id == repair;
}
