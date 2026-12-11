import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:get/get.dart';
import 'package:car_health/core/utils/network_util.dart';

/// Хүсэлтэд ирсэн саналууд (backend: /api/request/offers).
/// Arguments: {id: хүсэлтийн id, title, car}.
class OffersController extends GetxController {
  final NetworkUtil _http = Get.find();

  final Map args = Get.arguments is Map ? Get.arguments as Map : const {};
  late final int requestId = toInt(args['id']);
  late final String title = '${args['title'] ?? ''}';
  late final String car = '${args['car'] ?? ''}';

  var offers = <Offer>[];
  int sort = 0;
  bool loading = true;
  bool failed = false;

  String get subtitle => [title, car].where((e) => e.isNotEmpty).join(' · ');

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final res = await ApiCache.get(
      _http,
      '/api/request/offers',
      params: {'request_id': requestId},
    );
    if (res is Map && res['status'] == true) {
      final data = jsonMap(res['data']);
      offers = [...jsonList(data['offers'], Offer.fromJson)];
      failed = false;
    } else {
      failed = true;
    }
    loading = false;
    update();
  }

  void setSort(int i) {
    sort = i;
    update();
  }

  // ---- Нөхцлөөр шүүх ----
  static const conditionFilters = ['Бүгд', 'Шинэ', 'Хуучин'];
  int condition = 0;

  void setCondition(int i) {
    condition = i;
    update();
  }

  // ---- Харьцуулах (3 хүртэл санал) ----
  static const maxCompare = 3;

  /// Харьцуулах сонголт өөрчлөгдөхөд зөвхөн энэ id-тай хэсгүүд дахин зурагдана.
  static const compareId = 'compare';

  final compareIds = <int>{};

  bool isCompared(Offer o) => compareIds.contains(o.id);

  void toggleCompare(Offer o) {
    if (!compareIds.remove(o.id)) {
      if (compareIds.length >= maxCompare) {
        Get.snackbar('Харьцуулах', 'Хамгийн ихдээ $maxCompare санал сонгоно');
        return;
      }
      compareIds.add(o.id);
    }
    update([compareId]);
  }

  void clearCompare() {
    compareIds.clear();
    update([compareId]);
  }

  List<Offer> get compared => [
    for (final o in offers)
      if (compareIds.contains(o.id)) o,
  ];

  List<Offer> get list {
    final l = offers
        .where(
          (o) => condition == 0 || o.condition == conditionFilters[condition],
        )
        .toList();
    if (sort == 0) l.sort((a, b) => a.price.compareTo(b.price));
    if (sort == 1) l.sort((a, b) => b.rating.compareTo(a.rating));
    if (sort == 2) l.sort((a, b) => b.id.compareTo(a.id));
    return l;
  }

  void openDetail(Offer o) => Get.toNamed('/offer-detail', arguments: o);

  /// Сонгоогүй санал → баталгаажуулах хуудас. Аль хэдийн захиалга үүссэн бол
  /// дэлгүүрийн данс, гүйлгээний утга харагдах шилжүүлгийн хуудас.
  void choose(Offer o) => o.ordered
      ? Get.toNamed('/order-transfer', arguments: o.orderId)
      : Get.toNamed('/payment', arguments: o);
}
