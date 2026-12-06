import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/profile/addresses_ctrl.dart';
import 'package:car_health/core/models/profile/address_model.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/auth_field.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/load_error.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AddressesPage extends GetView<AddressesController> {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Хүргэлтийн хаяг', eyebrow: 'Профайл'),
    body: GetBuilder<AddressesController>(
      builder: (_) {
        if (controller.loading) {
          return skPage([const AddressCardsSkeleton()]);
        }
        if (controller.failed && controller.items.isEmpty) {
          return Center(child: LoadError(onRetry: controller.retry));
        }
        if (controller.items.isEmpty) return _empty();
        return RefreshIndicator(
          color: C.orange,
          backgroundColor: C.card,
          onRefresh: controller.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(20.r),
            children: [
              for (final a in controller.items) ...[
                _card(a),
                SizedBox(height: 12.h),
              ],
            ],
          ),
        );
      },
    ),
    bottomNavigationBar: BottomActionBar(
      child: PrimaryButton('+ Хаяг нэмэх', onPressed: _openAdd),
    ),
  );

  Widget _empty() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 84.r,
          height: 84.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: C.orangeDark,
            border: Border.all(color: C.orange.withValues(alpha: .3)),
          ),
          child: Icon(Iconsax.location, color: C.orange, size: 36.sp),
        ),
        SizedBox(height: 16.h),
        Text(
          'Хаяг нэмээгүй байна',
          style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
        ),
        SizedBox(height: 6.h),
        Text(
          'Хүргэлтийн хаягаа нэмээд захиалгаа хурдан өгөөрэй',
          textAlign: TextAlign.center,
          style: TextStyle(color: C.muted, fontSize: 12.sp),
        ),
      ],
    ),
  );

  void _openAdd() {
    controller.resetForm();
    Get.bottomSheet(
      // Builder: гар нээгдэх бүрд viewInsets шинэчлэгдэж sheet дээш өргөгдөнө.
      Builder(
        builder: (context) => Container(
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            border: const Border(top: BorderSide(color: C.border)),
          ),
          padding: EdgeInsets.fromLTRB(
            20.w,
            10.h,
            20.w,
            MediaQuery.viewInsetsOf(context).bottom + 16.h,
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Form(
                key: controller.formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SheetHandle(),
                    SizedBox(height: 18.h),
                    Text(
                      'Хаяг нэмэх',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 18.h),
                    AuthField(
                      label: 'Нэр',
                      hint: 'Гэр, Ажил...',
                      icon: Iconsax.tag,
                      controller: controller.title,
                      validator: controller.validateTitle,
                    ),
                    SizedBox(height: 14.h),
                    AuthField(
                      label: 'Дэлгэрэнгүй хаяг',
                      hint: 'Газрын зургаас сонгох',
                      icon: Iconsax.location,
                      controller: controller.detail,
                      validator: controller.validateDetail,
                      maxLines: 3,
                      readOnly: true,
                      onTap: controller.pickOnMap,
                      suffix: Icon(Iconsax.map_1, color: C.orange, size: 20.sp),
                    ),
                    SizedBox(height: 20.h),
                    SizedBox(
                      width: double.infinity,
                      child: PrimaryButton('Нэмэх', onPressed: controller.add),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _card(Address a) {
    final on = a.isDefault;
    return AppCard(
      color: on ? C.orangeDark : C.card,
      borderColor: on ? C.orange : C.border,
      onTap: () => controller.setDefault(a),
      child: Row(
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: (on ? C.orange : C.muted).withValues(alpha: .14),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Iconsax.location,
              color: on ? C.orange : C.muted,
              size: 22.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        a.title,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (on) ...[
                      SizedBox(width: 8.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 2.h,
                        ),
                        decoration: BoxDecoration(
                          color: C.orange.withValues(alpha: .18),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Text(
                          'Үндсэн',
                          style: TextStyle(
                            color: C.orange,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  a.detail,
                  style: TextStyle(
                    color: C.muted,
                    fontSize: 12.sp,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Устгах',
            onPressed: () => controller.remove(a),
            icon: Icon(Iconsax.trash, color: C.muted, size: 20.sp),
          ),
        ],
      ),
    );
  }
}
