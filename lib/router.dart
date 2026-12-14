import 'package:car_health/core/utils/json.dart';
import 'package:car_health/ui/views/profile/address_map_page.dart';
import 'package:car_health/core/controllers/authentication/login_ctrl.dart';
import 'package:car_health/core/controllers/authentication/register_ctrl.dart';
import 'package:car_health/core/controllers/authentication/splash_ctrl.dart';
import 'package:car_health/core/controllers/category/category_ctrl.dart';
import 'package:car_health/core/controllers/category/category_detail_ctrl.dart';
import 'package:car_health/core/controllers/garage/add_car_ctrl.dart';
import 'package:car_health/core/controllers/garage/add_custom_car_ctrl.dart';
import 'package:car_health/core/controllers/garage/garage_ctrl.dart';
import 'package:car_health/core/controllers/home/home_ctrl.dart';
import 'package:car_health/core/controllers/main_controller.dart';
import 'package:car_health/core/controllers/help_ctrl.dart';
import 'package:car_health/core/controllers/legal_ctrl.dart';
import 'package:car_health/core/controllers/notifications_ctrl.dart';
import 'package:car_health/core/controllers/offer/offers_ctrl.dart';
import 'package:car_health/core/controllers/order/order_transfer_ctrl.dart';
import 'package:car_health/core/controllers/order/orders_ctrl.dart';
import 'package:car_health/core/controllers/payment/payment_ctrl.dart';
import 'package:car_health/core/controllers/profile/addresses_ctrl.dart';
import 'package:car_health/core/controllers/profile/edit_profile_ctrl.dart';
import 'package:car_health/core/controllers/profile/profile_ctrl.dart';
import 'package:car_health/core/controllers/reminder/reminders_ctrl.dart';
import 'package:car_health/core/controllers/request/request_ctrl.dart';
import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/core/controllers/shop/shop_info_ctrl.dart';
import 'package:car_health/core/controllers/shop/shop_products_ctrl.dart';
import 'package:car_health/ui/views/authentication/login_page.dart';
import 'package:car_health/ui/views/authentication/register_page.dart';
import 'package:car_health/ui/views/init.dart';
import 'package:car_health/ui/views/category/category_detail_page.dart';
import 'package:car_health/ui/views/garage/add_car_page.dart';
import 'package:car_health/ui/views/garage/add_custom_car_page.dart';
import 'package:car_health/ui/views/help/help_page.dart';
import 'package:car_health/ui/views/legal/legal_page.dart';
import 'package:car_health/ui/views/main_page.dart';
import 'package:car_health/ui/views/onboarding_page.dart';
import 'package:car_health/ui/views/notification/notifications_page.dart';
import 'package:car_health/ui/views/offer/offer_detail_page.dart';
import 'package:car_health/ui/views/offer/offers_page.dart';
import 'package:car_health/ui/views/order/order_transfer_page.dart';
import 'package:car_health/ui/views/order/orders_page.dart';
import 'package:car_health/ui/views/payment/payment_page.dart';
import 'package:car_health/ui/views/profile/addresses_page.dart';
import 'package:car_health/ui/views/profile/edit_profile_page.dart';
import 'package:car_health/ui/views/profile/payment_methods_page.dart';
import 'package:car_health/ui/views/reminder/reminders_page.dart';
import 'package:car_health/ui/views/request/request_page.dart';
import 'package:car_health/ui/views/shop/shop_info_page.dart';
import 'package:car_health/ui/views/shop/shop_main_page.dart';
import 'package:car_health/ui/views/shop/shop_products_page.dart';
import 'package:car_health/ui/views/shop/shop_request_detail_page.dart';
import 'package:car_health/core/utils/route_guard.dart';
import 'package:car_health/ui/views/component/missing_args_view.dart';
import 'package:get/get.dart';

class AppRouter {
  AppRouter._();

  /// Хуудас бүрийн хандалт. Энд байхгүй бол [RouteAccess.user].
  static const _access = <String, RouteAccess>{
    '/': RouteAccess.public,
    '/onboarding': RouteAccess.public,
    '/login': RouteAccess.public,
    '/register': RouteAccess.public,
    '/notifications': RouteAccess.any,
    '/edit-profile': RouteAccess.any,
    '/help': RouteAccess.any,
    '/legal': RouteAccess.public,
    '/address-map': RouteAccess.any,
    '/shop-dashboard': RouteAccess.shop,
    '/shop-info': RouteAccess.shop,
    '/shop-products': RouteAccess.shop,
    '/shop-request': RouteAccess.shop,
  };

  /// Бүх хуудсанд [AuthGuard] залгана.
  static final routes = [
    for (final p in _routes)
      p.copy(
        middlewares: [
          ...?p.middlewares,
          AuthGuard(_access[p.name] ?? RouteAccess.user),
        ],
      ),
  ];

  /// Бүртгэлгүй замаар орвол харуулах хуудас.
  static final unknown = GetPage(
    name: '/not-found',
    page: () => const MissingArgsView(),
  );

  static final _routes = <GetPage>[
    GetPage(
      name: '/',
      page: () => const SplashPage(),
      binding: BindingsBuilder(() {
        Get.put(SplashController());
      }),
    ),
    GetPage(name: '/onboarding', page: () => const OnboardingPage()),
    GetPage(
      name: '/login',
      page: () => const LoginPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => LoginController())),
    ),
    GetPage(
      name: '/register',
      page: () => const RegisterPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => RegisterController())),
    ),
    GetPage(
      name: '/main',
      page: () => const MainPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut(() => MainController());
        Get.lazyPut(() => HomeController());
        Get.lazyPut(() => CategoryController());
        Get.lazyPut(() => GarageController());
        Get.lazyPut(() => ProfileController());
      }),
    ),
    GetPage(
      name: '/add-car',
      page: () => const AddCarPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => AddCarController())),
    ),
    GetPage(
      name: '/add-car-custom',
      page: () => const AddCustomCarPage(),
      binding: BindingsBuilder(
        () => Get.lazyPut(() => AddCustomCarController()),
      ),
    ),
    GetPage(
      name: '/category-detail',
      page: () => const CategoryDetailPage(),
      binding: BindingsBuilder(
        () => Get.lazyPut(() => CategoryDetailController()),
      ),
    ),
    GetPage(
      name: '/orders',
      page: () => const OrdersPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => OrdersController())),
    ),
    GetPage(
      name: '/order-transfer',
      page: () => const OrderTransferPage(),
      binding: BindingsBuilder(
        () => Get.lazyPut(() => OrderTransferController()),
      ),
    ),
    GetPage(
      name: '/request',
      page: () => const RequestPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => RequestController())),
    ),
    GetPage(
      name: '/offers',
      page: () => const OffersPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => OffersController())),
    ),
    GetPage(name: '/offer-detail', page: () => const OfferDetailPage()),
    GetPage(
      name: '/payment',
      page: () => const PaymentPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => PaymentController())),
    ),
    GetPage(
      name: '/shop-dashboard',
      page: () => const ShopMainPage(),
      binding: BindingsBuilder(
        () => Get.lazyPut(() => ShopDashboardController()),
      ),
    ),
    GetPage(
      name: '/shop-info',
      page: () => const ShopInfoPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => ShopInfoController())),
    ),
    GetPage(
      name: '/shop-products',
      page: () => const ShopProductsPage(),
      binding: BindingsBuilder(
        () => Get.lazyPut(() => ShopProductsController()),
      ),
    ),
    GetPage(
      name: '/notifications',
      page: () => const NotificationsPage(),
      binding: BindingsBuilder(
        () => Get.lazyPut(() => NotificationsController()),
      ),
    ),
    GetPage(
      name: '/edit-profile',
      page: () => const EditProfilePage(),
      binding: BindingsBuilder(
        () => Get.lazyPut(() => EditProfileController()),
      ),
    ),
    GetPage(
      name: '/addresses',
      page: () => const AddressesPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => AddressesController())),
    ),
    GetPage(name: '/payment-methods', page: () => const PaymentMethodsPage()),
    GetPage(
      name: '/address-map',
      fullscreenDialog: true,
      page: () {
        final a = jsonMap(Get.arguments);
        return AddressMapPage(
          lat: (a['lat'] as num?)?.toDouble(),
          lng: (a['lng'] as num?)?.toDouble(),
          initialAddress: '${a['address'] ?? ''}',
          title: '${a['title'] ?? 'Хүргэлтийн байршил'}',
        );
      },
    ),
    GetPage(
      name: '/help',
      page: () => const HelpPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => HelpController())),
    ),
    GetPage(
      name: '/legal',
      page: () => const LegalPage(),
      binding: BindingsBuilder(() {
        final type = (Get.arguments as num?)?.toInt() ?? 3;
        Get.lazyPut(() => LegalController(type));
      }),
    ),
    GetPage(
      name: '/reminders',
      page: () => const RemindersPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => RemindersController())),
    ),
    GetPage(name: '/shop-request', page: () => const ShopRequestDetailPage()),
  ];
}
