import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/controllers/app_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Хуудсанд хэн орж болох.
enum RouteAccess {
  /// Нэвтрээгүй ч орно (splash, onboarding, login, register).
  public,

  /// Нэвтэрсэн бүх хэрэглэгч (мэдэгдэл, профайл засах, тусламж).
  any,

  /// Зөвхөн энгийн хэрэглэгч.
  user,

  /// Зөвхөн дэлгүүр / засварын газар.
  shop,
}

/// Нэвтрээгүй бол login руу, өөр эрхийн хуудас бол өөрийн нүүр рүү шилжүүлнэ.
class AuthGuard extends GetMiddleware {
  AuthGuard(this.access);
  final RouteAccess access;

  @override
  RouteSettings? redirect(String? route) {
    if (access == RouteAccess.public) return null;
    final app = appController;
    // Нэвтрээгүй, эсвэл апп-д эрхгүй (үл мэдэгдэх role) бол login руу.
    if (!app.loggedIn || app.homeRoute == null) {
      return const RouteSettings(name: '/login');
    }
    final allowed = switch (access) {
      // Туршилтын (role 6) данс хэрэглэгчийн хуудсуудыг ашиглана.
      RouteAccess.user => app.role == AppController.roleUser || app.isTester,
      RouteAccess.shop => app.isShop,
      _ => true,
    };
    if (allowed) return null;
    return RouteSettings(name: app.homeRoute ?? '/login');
  }
}
