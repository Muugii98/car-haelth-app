import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/core/models/request/shop_request_model.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/ui/views/component/photo_viewer.dart';
import 'package:car_health/ui/views/component/tag_component.dart';
import 'package:car_health/ui/views/shop/offer_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Дэлгүүрт ирсэн хүсэлтийн дэлгэрэнгүй.
class ShopRequestDetailPage extends GetView<ShopDashboardController> {
  const ShopRequestDetailPage({super.key});

  Future<void> _offer(ShopRequest r) async {
    await OfferSheet.show(controller, r);
    // Санал илгээгдсэн бол хүсэлт жагсаалтаас хасагдсан тул хуудсыг хаана.
    if (!controller.list.contains(r)) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final r = Get.arguments as ShopRequest;
    return Scaffold(
      appBar: BackHeader(r.title, eyebrow: 'Хүсэлтийн дэлгэрэнгүй'),
      body: ListView(
        padding: EdgeInsets.all(20.r),
        children: [
          Row(
            children: [
              Tag(r.car, accent: true),
              const Spacer(),
              Text(r.age, style: const TextStyle(color: C.muted)),
            ],
          ),
          SizedBox(height: 18.h),
          Text(
            'Машины мэдээлэл',
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 10.h),
          AppCard(
            padding: EdgeInsets.all(18.r),
            child: Column(
              children: [
                _row(Iconsax.car, 'Машин', r.car.isEmpty ? '—' : r.car),
                _divider(),
                _row(Iconsax.calendar_1, 'Үйлдвэрлэсэн он', _v(r.carYear)),
                _divider(),
                _row(Iconsax.hashtag, 'Рамын дугаар', _v(r.carFrame)),
                _divider(),
                _row(Iconsax.setting_4, 'Хөдөлгүүр', _v(r.carEngine)),
                if (r.carVin.isNotEmpty && r.carVin != r.carFrame) ...[
                  _divider(),
                  _row(Iconsax.scan_barcode, 'VIN', r.carVin),
                ],
              ],
            ),
          ),
          SizedBox(height: 18.h),
          Text(
            'Хүсэлтийн мэдээлэл',
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 10.h),
          AppCard(
            padding: EdgeInsets.all(18.r),
            child: Column(
              children: [
                _row(Iconsax.box, 'Сэлбэг', r.title),
                _divider(),
                _row(Iconsax.setting_2, 'Нөхцөл / зураг', r.status),
                _divider(),
                _row(Iconsax.user, 'Хэрэглэгч', r.customer),
                _divider(),
                _row(
                  Iconsax.location,
                  'Байршил',
                  r.location.isEmpty ? 'Заагаагүй' : r.location,
                ),
              ],
            ),
          ),
          if (r.note.isNotEmpty) ...[
            SizedBox(height: 18.h),
            Text(
              'Тайлбар',
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 10.h),
            AppCard(
              padding: EdgeInsets.all(18.r),
              child: Text(
                r.note,
                style: TextStyle(fontSize: 13.sp, height: 1.4),
              ),
            ),
          ],
          SizedBox(height: 18.h),
          Text(
            'Зураг (${r.photos.length})',
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 10.h),
          if (r.photos.isEmpty)
            Text(
              'Хэрэглэгч зураг хавсаргаагүй.',
              style: TextStyle(color: C.muted, fontSize: 13.sp),
            )
          else
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                for (final (i, p) in r.photos.indexed)
                  GestureDetector(
                    onTap: () => PhotoViewerPage.open(r.photos, i),
                    child: Container(
                      width: 96.r,
                      height: 96.r,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: C.card,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: C.border),
                      ),
                      child: PhotoImage(p, width: 96.r, height: 96.r),
                    ),
                  ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 12.h),
          child: Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  'Санал илгээх',
                  onPressed: () => _offer(r),
                ),
              ),
              SizedBox(width: 10.w),
              OutlineBtn(
                'Алгасах',
                onPressed: () {
                  controller.skip(r);
                  Get.back();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _v(String s) => s.isEmpty ? '—' : s;

  Widget _divider() => Padding(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    child: const Divider(height: 1, color: C.border),
  );

  Widget _row(IconData icon, String k, String v) => Row(
    children: [
      Icon(icon, color: C.orange, size: 20.sp),
      SizedBox(width: 12.w),
      Text(
        k,
        style: TextStyle(color: C.muted, fontSize: 13.sp),
      ),
      SizedBox(width: 16.w),
      Expanded(
        child: Text(
          v,
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}
