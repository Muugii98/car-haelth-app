import 'package:car_health/ui/views/component/missing_args_view.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/offer/offers_ctrl.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/ui/views/component/photo_viewer.dart';
import 'package:car_health/ui/views/offer/offer_detail_widgets.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/ui/views/component/info_row.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Үнийн саналын дэлгэрэнгүй: дэлгүүр (нууцалсан нэр, үнэлгээ, борлуулалт), үнэ, нөхцөл, зураг.
/// Дэлгүүрийн нэр, утас, хаяг, данс баталгаажуулсны дараа шилжүүлгийн хуудсанд харагдана.
/// Arguments: [Offer].
class OfferDetailPage extends StatelessWidget {
  const OfferDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    if (args is! Offer) return const MissingArgsView();
    final ctrl = Get.find<OffersController>();
    // Захиалга үүсгээд буцаж ирэхэд жагсаалт шинэчлэгддэг: шинэ саналыг (order_id)
    // авч "Сонгох"-ын оронд "Төлбөрийн мэдээлэл" харуулна.
    return GetBuilder<OffersController>(
      builder: (_) => _page(
        ctrl,
        ctrl.offers.firstWhereOrNull((e) => e.id == args.id) ?? args,
      ),
    );
  }

  Widget _page(OffersController ctrl, Offer o) {
    return Scaffold(
      appBar: BackHeader(o.shop, eyebrow: 'Саналын дэлгэрэнгүй'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          OfferShopCard(o),
          SizedBox(height: 14.h),
          OfferPriceCard(o),
          _title('Саналын мэдээлэл'),
          AppCard(
            padding: EdgeInsets.all(18.r),
            child: Column(
              children: [
                if (ctrl.title.isNotEmpty) ...[
                  InfoRow(Iconsax.box, 'Сэлбэг', ctrl.title),
                  const InfoDivider(),
                ],
                if (ctrl.car.isNotEmpty) ...[
                  InfoRow(Iconsax.car, 'Машин', ctrl.car),
                  const InfoDivider(),
                ],
                InfoRow(
                  Iconsax.setting_2,
                  'Төлөв',
                  o.condition.isEmpty ? '—' : o.condition,
                ),
                const InfoDivider(),
                InfoRow(
                  Iconsax.shield_tick,
                  'Баталгаа',
                  o.warranty.isEmpty ? 'Баталгаагүй' : o.warranty,
                ),
                if (o.age.isNotEmpty) ...[
                  const InfoDivider(),
                  InfoRow(Iconsax.clock, 'Ирсэн', o.age),
                ],
              ],
            ),
          ),
          if (o.note.isNotEmpty) ...[
            _title('Дэлгүүрийн тайлбар'),
            AppCard(
              padding: EdgeInsets.all(18.r),
              child: Text(
                o.note,
                style: TextStyle(fontSize: 13.sp, height: 1.5),
              ),
            ),
          ],
          if (o.images.isNotEmpty) ...[
            _title('Барааны зураг (${o.images.length})'),
            _gallery(o),
          ],
          SizedBox(height: 24.h),
          _privacyNote(o),
        ],
      ),
      // Картын дэвсгэр home indicator хүртэл үргэлжилнэ.
      bottomNavigationBar: BottomActionBar(
        bordered: true,
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Саналын үнэ',
                    style: TextStyle(color: C.muted, fontSize: 11.sp),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    money(o.price),
                    style: TextStyle(
                      color: C.orange,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: PrimaryButton(
                o.ordered ? 'Төлбөрийн мэдээлэл' : 'Сонгох',
                onPressed: () => ctrl.choose(o),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String t) => Padding(
    padding: EdgeInsets.only(top: 24.h, bottom: 12.h),
    child: Text(
      t,
      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
    ),
  );

  /// Дэлгүүрийн мэдээлэл хэзээ харагдахыг тайлбарлана.
  Widget _privacyNote(Offer o) => AppCard(
    padding: EdgeInsets.all(16.r),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Iconsax.lock_1, color: C.orange, size: 20.sp),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            o.ordered
                ? 'Та энэ саналыг сонгосон. Дэлгүүрийн холбоо барих болон дансны мэдээлэл "Төлбөрийн мэдээлэл" хэсэгт байна.'
                : 'Дэлгүүрийн нэр, утас, хаяг, дансны мэдээлэл саналыг сонгож баталгаажуулсны дараа харагдана.',
            style: TextStyle(color: C.muted, fontSize: 12.sp, height: 1.5),
          ),
        ),
      ],
    ),
  );

  Widget _gallery(Offer o) => SizedBox(
    height: 104.r,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: o.images.length,
      separatorBuilder: (_, _) => SizedBox(width: 10.w),
      itemBuilder: (_, i) => GestureDetector(
        onTap: () => PhotoViewerPage.open(o.images, i),
        child: Container(
          width: 104.r,
          height: 104.r,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: C.border),
          ),
          child: PhotoImage(o.images[i], width: 104.r, height: 104.r),
        ),
      ),
    ),
  );
}
