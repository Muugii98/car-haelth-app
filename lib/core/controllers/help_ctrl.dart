import 'package:car_health/core/utils/json.dart';
import 'package:car_health/core/utils/api_cache.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:car_health/core/utils/network_util.dart';

class FaqItem {
  final String question, answer;
  const FaqItem(this.question, this.answer);
}

class ContactItem {
  final String label, value;
  final IconData icon;
  const ContactItem(this.label, this.value, this.icon);
}

/// Тусламж хуудас: түгээмэл асуулт, холбоо барих мэдээллийг backend-ийн
/// `contents` хүснэгтээс (/api/content/help) авна.
class HelpController extends GetxController {
  final NetworkUtil _http = Get.find();

  var faq = <FaqItem>[];
  var contacts = <ContactItem>[];
  bool loading = true;
  bool failed = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading = true;
    failed = false;
    update();
    final res = await ApiCache.get(
      _http,
      '/api/content/help',
      params: {'audience': appController.isShop ? 'shop' : 'user'},
    );
    if (res is Map && res['status'] == true) {
      final d = jsonMap(res['data']);
      faq = [
        ...jsonList(
          d['faq'],
          (f) => FaqItem('${f['title'] ?? ''}', '${f['body'] ?? ''}'),
        ),
      ];
      contacts = [
        ...jsonList(
          d['contacts'],
          (c) => ContactItem(
            '${c['label']}',
            '${c['value'] ?? ''}',
            switch ('${c['icon']}') {
              'sms' => Iconsax.sms,
              'call' => Iconsax.call,
              _ => Iconsax.info_circle,
            },
          ),
        ),
      ];
    } else {
      failed = true;
    }
    loading = false;
    update();
  }
}
