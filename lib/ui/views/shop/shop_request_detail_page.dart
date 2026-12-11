import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/ui/views/component/missing_args_view.dart';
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
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/info_row.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Дэлгүүрт ирсэн хүсэлтийн дэлгэрэнгүй.
class ShopRequestDetailPage extends GetView<ShopDashboardController> {
  const ShopRequestDetailPage({super.key});

  Future<void> _offer(ShopRequest r) =>
      OfferSheet.show(controller, r, closePage: true);

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    if (args is! ShopRequest) return const MissingArgsView();
    final r = args;
    return Scaffold(
      appBar: BackHeader(r.title, eyebrow: 'Хүсэлтийн дэлгэрэнгүй'),
      body: ListView(
        padding: EdgeInsets.all(20.r),
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Tag(r.car, accent: true),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                r.age,
                style: TextStyle(color: C.muted, fontSize: 13.sp),
              ),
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
                InfoRow(Iconsax.car, 'Машин', r.car.isEmpty ? '—' : r.car),
                const InfoDivider(),
                InfoRow(Iconsax.calendar_1, 'Үйлдвэрлэсэн он', _v(r.carYear)),
                const InfoDivider(),
                InfoRow(Iconsax.hashtag, 'Рамын дугаар', _v(r.carFrame)),
                const InfoDivider(),
                InfoRow(Iconsax.setting_4, 'Хөдөлгүүр', _v(r.carEngine)),
                if (r.carVin.isNotEmpty && r.carVin != r.carFrame) ...[
                  const InfoDivider(),
                  InfoRow(Iconsax.scan_barcode, 'VIN', r.carVin),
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
                InfoRow(Iconsax.box, 'Сэлбэг', r.title),
                const InfoDivider(),
                InfoRow(Iconsax.setting_2, 'Нөхцөл / зураг', r.status),
                const InfoDivider(),
                InfoRow(Iconsax.user, 'Хэрэглэгч', r.customer),
                const InfoDivider(),
                InfoRow(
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
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: PrimaryButton('Санал илгээх', onPressed: () => _offer(r)),
            ),
            SizedBox(width: 10.w),
            OutlineBtn(
              'Алгасах',
              onPressed: () {
                // Эхлээд хуудсаа хаагаад, дараа нь "Буцаах" мессежийг жагсаалт дээр харуулна.
                popRoute();
                controller.skip(r);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _v(String s) => s.isEmpty ? '—' : s;
}
