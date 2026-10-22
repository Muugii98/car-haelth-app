import 'package:car_health/core/controllers/category/category_ctrl.dart';
import 'package:car_health/core/controllers/garage/garage_ctrl.dart';
import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:get/get.dart';

class MainController extends GetxController {
  static const int homeIndex = 0;
  static const int categoryIndex = 1;
  static const int garageIndex = 2;
  static const int profileIndex = 3;

  int selectedIndex = homeIndex;

  void updateTabSelection(int index) {
    final changed = index != selectedIndex;
    selectedIndex = index;
    update();
    if (changed) _refresh(index);
  }

  /// Таб руу орох бүрд тухайн дэлгэцийн өгөгдлийг (машин, хүсэлт гэх мэт) шинэчилнэ.
  void _refresh(int index) {
    switch (index) {
      case homeIndex when Get.isRegistered<HomeController>():
        Get.find<HomeController>().load();
      case categoryIndex when Get.isRegistered<CategoryController>():
        Get.find<CategoryController>().load();
      case garageIndex when Get.isRegistered<GarageController>():
        Get.find<GarageController>().load();
    }
  }
}
