import 'package:car_health/core/utils/validators.dart';
import 'package:car_health/core/utils/time_ago.dart';
import 'package:car_health/core/models/shop/bank_request_model.dart';
import 'package:car_health/ui/views/shop/bank_request_sheet.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/core/constants/controllers.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_info_ctrl.dart';
import 'package:car_health/ui/views/component/auth_field.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/image_source_sheet.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ShopInfoPage extends GetView<ShopInfoController> {
  const ShopInfoPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: BackHeader(
      '${appController.businessOf} мэдээлэл',
      eyebrow: 'Профайл',
    ),
    body: GetBuilder<ShopInfoController>(
      builder: (_) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.all(24.r),
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _logo()),
              SizedBox(height: 24.h),
              AuthField(
                label: '${appController.businessOf} нэр',
                hint: appController.isRepair
                    ? 'Жишээ нь: Авто засвар А'
                    : 'Жишээ нь: Дэлгүүр А',
                icon: Iconsax.shop,
                controller: controller.shop,
                validator: controller.validateShop,
              ),
              SizedBox(height: 18.h),
              AuthField(
                label: 'Байршил',
                hint: 'Газрын зургаас сонгох',
                icon: Iconsax.location,
                controller: controller.address,
                validator: controller.validateAddress,
                maxLines: 2,
                readOnly: true,
                onTap: controller.pickOnMap,
                suffix: Icon(Iconsax.map_1, color: C.orange, size: 20.sp),
              ),
              SizedBox(height: 18.h),
              AuthField(
                label: 'Хариуцсан хүний нэр',
                hint: 'Таны нэр',
                icon: Iconsax.user,
                controller: controller.contact,
                validator: validateName,
              ),
              SizedBox(height: 18.h),
              AuthField(
                label: 'Холбоо барих утас',
                hint: 'Хэрэглэгчид харагдана · ${appController.phone}',
                icon: Iconsax.call,
                controller: controller.contactPhone,
                validator: validateOptionalPhone,
                keyboardType: TextInputType.phone,
                maxLength: 8,
                digitsOnly: true,
              ),
              SizedBox(height: 18.h),
              // Нэвтрэх утас нь өөрчлөгдөхгүй тул энд зөвхөн харуулна.
              Text(
                'Нэвтрэх утас',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                decoration: BoxDecoration(
                  color: C.card,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: C.border),
                ),
                child: Row(
                  children: [
                    Icon(Iconsax.call, size: 20.sp, color: C.muted),
                    SizedBox(width: 12.w),
                    Text(
                      appController.phone,
                      style: TextStyle(color: C.muted, fontSize: 13.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 28.h),
              _bankSection(),
              SizedBox(height: 28.h),
              Text(
                'Тайлбар',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: controller.description,
                maxLines: 4,
                maxLength: 200,
                decoration: InputDecoration(
                  hintText: '${appController.businessOf} тухай товч мэдээлэл',
                  filled: true,
                  fillColor: C.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16.r),
                    borderSide: const BorderSide(color: C.border),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    // Хадгалах товч гүйлгэх хэсэгт орохгүй, доор тогтмол байна.
    bottomNavigationBar: BottomActionBar(
      horizontal: 24,
      child: SizedBox(
        width: double.infinity,
        child: PrimaryButton('Хадгалах', onPressed: controller.save),
      ),
    ),
  );

  /// Хэрэглэгч төлбөрөө шууд шилжүүлэх данс. Энд зөвхөн харагдана — солих бол
  /// хүсэлт илгээж, админ батална (хакердсан бүртгэлээр мөнгө өөр данс руу
  /// чиглүүлэхээс сэргийлнэ).
  Widget _bankSection() {
    final req = controller.bankRequest;
    final hasBank = appController.shopHasBank;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Төлбөр хүлээн авах данс',
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 6.h),
        Text(
          'Хэрэглэгч захиалгын төлбөрийг энэ данс руу шууд шилжүүлнэ. '
          'Дансыг админ баталгаажуулж солино.',
          style: TextStyle(color: C.muted, fontSize: 12.sp, height: 1.4),
        ),
        SizedBox(height: 14.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: C.border),
          ),
          child: hasBank
              ? Column(
                  children: [
                    _bankRow(Iconsax.bank, 'Банк', appController.shopBankName),
                    SizedBox(height: 10.h),
                    _bankRow(
                      Iconsax.card,
                      'Дансны дугаар',
                      appController.shopBankAccount,
                    ),
                    SizedBox(height: 10.h),
                    _bankRow(
                      Iconsax.user_tick,
                      'Эзэмшигч',
                      appController.shopBankAccountName,
                    ),
                  ],
                )
              : Text(
                  'Данс бүртгэгдээгүй байна. Данс бүртгүүлэх хүсэлт илгээнэ үү — '
                  'данс батлагдах хүртэл санал илгээх боломжгүй.',
                  style: TextStyle(
                    color: C.danger,
                    fontSize: 12.sp,
                    height: 1.4,
                  ),
                ),
        ),
        if (req != null && (req.isPending || req.isRejected)) ...[
          SizedBox(height: 12.h),
          _requestStatus(req),
        ],
        if (req == null || !req.isPending) ...[
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => BankRequestSheet.show(controller),
              icon: Icon(Iconsax.edit_2, size: 18.sp, color: C.orange),
              label: Text(
                hasBank ? 'Данс солих хүсэлт илгээх' : 'Данс бүртгүүлэх хүсэлт',
                style: const TextStyle(color: C.orange),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                side: const BorderSide(color: C.orange),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _bankRow(IconData icon, String label, String value) => Row(
    children: [
      Icon(icon, size: 18.sp, color: C.orange),
      SizedBox(width: 10.w),
      Text(
        label,
        style: TextStyle(color: C.muted, fontSize: 12.sp),
      ),
      SizedBox(width: 12.w),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );

  /// Хүлээгдэж буй (цуцлах товчтой) эсвэл татгалзсан (шалтгаантай) хүсэлт.
  Widget _requestStatus(BankRequest req) {
    final color = req.isPending ? C.orange : C.danger;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                req.isPending ? Iconsax.clock : Iconsax.close_circle,
                size: 18.sp,
                color: color,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  req.isPending
                      ? 'Данс солих хүсэлт хянагдаж байна'
                      : 'Данс солих хүсэлт татгалзсан',
                  style: TextStyle(
                    color: color,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            'Шинэ данс: ${req.bankText}',
            style: TextStyle(fontSize: 12.sp, height: 1.4),
          ),
          if (req.createdAt != null)
            Text(
              'Илгээсэн: ${formatShortDateTime(req.createdAt!)}',
              style: TextStyle(color: C.muted, fontSize: 11.sp, height: 1.4),
            ),
          if (req.isRejected && req.adminNote.isNotEmpty)
            Text(
              'Шалтгаан: ${req.adminNote}',
              style: TextStyle(color: C.danger, fontSize: 12.sp, height: 1.4),
            ),
          if (req.isPending)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: controller.cancelBankRequest,
                child: const Text(
                  'Хүсэлт цуцлах',
                  style: TextStyle(color: C.muted),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _logo() => GestureDetector(
    onTap: _chooseSource,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(26.r),
          child: Container(
            width: 104.r,
            height: 104.r,
            color: C.card,
            child: controller.logoPath == null
                ? Icon(Iconsax.shop, color: C.muted, size: 40.sp)
                : PhotoImage(controller.logoPath!),
          ),
        ),
        Positioned(
          right: -6.r,
          bottom: -6.r,
          child: Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              gradient: C.brandGradient,
              shape: BoxShape.circle,
              border: Border.all(color: C.bg, width: 3),
            ),
            child: Icon(Iconsax.camera, color: C.onBrand, size: 18.sp),
          ),
        ),
      ],
    ),
  );

  void _chooseSource() => showImageSourceSheet(
    title: '${appController.businessOf} лого',
    onPick: controller.pickLogo,
    onRemove: controller.logoPath != null ? controller.removeLogo : null,
    removeLabel: 'Лого устгах',
  );
}
