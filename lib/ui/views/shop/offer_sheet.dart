import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_dashboard_ctrl.dart';
import 'package:car_health/core/models/request/shop_request_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/image_source_sheet.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/ui/views/component/photo_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class OfferSheet extends StatelessWidget {
  final ShopDashboardController controller;
  final ShopRequest request;
  const OfferSheet({
    super.key,
    required this.controller,
    required this.request,
  });

  static Future<void> show(
    ShopDashboardController controller,
    ShopRequest request,
  ) async {
    controller.resetOffer();
    await Get.bottomSheet(
      OfferSheet(controller: controller, request: request),
      isScrollControlled: true,
      backgroundColor: C.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
    );
  }

  void _addPhoto() => showImageSourceSheet(
    title: 'Барааны зураг',
    onPick: controller.pickOfferPhoto,
  );

  /// Дэлгүүрийн өөрийн барааны зураг (хэрэглэгчид саналтай хамт харагдана).
  Widget _ownPhotos() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Таны барааны зураг',
        style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
      ),
      SizedBox(height: 8.h),
      SizedBox(
        height: 76.r,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final (i, path) in controller.offerPhotos.indexed)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  GestureDetector(
                    onTap: () =>
                        PhotoViewerPage.open(controller.offerPhotos, i),
                    child: Container(
                      width: 76.r,
                      height: 76.r,
                      margin: EdgeInsets.only(right: 10.w),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: C.bg,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: C.border),
                      ),
                      child: PhotoImage(path, width: 76.r, height: 76.r),
                    ),
                  ),
                  Positioned(
                    top: -6.r,
                    right: 4.w,
                    child: GestureDetector(
                      onTap: () => controller.removeOfferPhoto(i),
                      child: Container(
                        width: 22.r,
                        height: 22.r,
                        decoration: BoxDecoration(
                          color: C.card,
                          shape: BoxShape.circle,
                          border: Border.all(color: C.border),
                        ),
                        child: Icon(Icons.close_rounded, size: 13.sp),
                      ),
                    ),
                  ),
                ],
              ),
            if (controller.offerPhotos.length <
                ShopDashboardController.maxOfferPhotos)
              GestureDetector(
                onTap: _addPhoto,
                child: Container(
                  width: 76.r,
                  height: 76.r,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(color: C.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Iconsax.camera, color: C.orange),
                      SizedBox(height: 4.h),
                      Text(
                        'Зураг',
                        style: TextStyle(
                          color: C.muted,
                          fontWeight: FontWeight.w600,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => GetBuilder<ShopDashboardController>(
    builder: (_) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              request.title,
              style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
            ),
            if (request.photos.isNotEmpty) ...[
              SizedBox(height: 14.h),
              // Үнэ тооцохдоо зургийг томруулж харах боломжтой.
              SizedBox(
                height: 76.r,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: request.photos.length,
                  separatorBuilder: (_, _) => SizedBox(width: 10.w),
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => PhotoViewerPage.open(request.photos, i),
                    child: Container(
                      width: 76.r,
                      height: 76.r,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: C.bg,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: C.border),
                      ),
                      child: PhotoImage(
                        request.photos[i],
                        width: 76.r,
                        height: 76.r,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Хүсэлтийн зураг · дарж томруулна',
                style: TextStyle(color: C.muted, fontSize: 11.sp),
              ),
            ],
            SizedBox(height: 16.h),
            _ownPhotos(),
            SizedBox(height: 16.h),
            TextField(
              controller: controller.price,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                MoneyInputFormatter(),
              ],
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                labelText: 'Үнэ',
                hintText: '85,000',
                suffixText: '₮',
                suffixStyle: TextStyle(
                  color: C.orange,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                ),
                filled: true,
                fillColor: C.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14.r),
                  borderSide: const BorderSide(color: C.border),
                ),
              ),
            ),
            SizedBox(height: 14.h),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                'Санал илгээх',
                onPressed: () => controller.sendOffer(request),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
