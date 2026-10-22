import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/car_catalog.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/garage/add_car_ctrl.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/icon_box.dart';
import 'package:car_health/ui/views/component/segment_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AddCarPage extends GetView<AddCarController> {
  const AddCarPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Машин нэмэх'),
    body: GetBuilder<AddCarController>(
      builder: (_) => ListView(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          SegmentTabs(
            labels: const ['Рамын дугаараар', 'Жагсаалтаас'],
            selected: controller.tab,
            onChanged: controller.setTab,
          ),
          SizedBox(height: 18.h),
          if (controller.tab == 0) ..._vinTab() else ..._listTab(),
          SizedBox(height: 22.h),
          Center(
            child: GestureDetector(
              onTap: controller.openCustom,
              child: Text(
                'Миний машин жагсаалтад алга',
                style: TextStyle(
                  color: C.orange,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: GetBuilder<AddCarController>(
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: C.card,
          border: Border(top: BorderSide(color: C.border)),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20.r),
            child: SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                controller.buttonLabel,
                onPressed: controller.buttonEnabled ? controller.submit : null,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  // ---------------- Рамын дугаараар ----------------
  List<Widget> _vinTab() {
    final m = controller.match;
    return [
      _label('Рамын дугаар'),
      TextField(
        controller: controller.vin,
        textCapitalization: TextCapitalization.characters,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\- ]')),
          LengthLimitingTextInputFormatter(20),
        ],
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
        ),
        decoration: InputDecoration(
          hintText: 'ZVW30-1234567',
          hintStyle: TextStyle(
            color: C.muted,
            fontSize: 13.sp,
            fontWeight: FontWeight.w500,
            letterSpacing: 1,
          ),
          filled: true,
          fillColor: C.card,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 20.h,
          ),
          enabledBorder: _border(C.orange),
          focusedBorder: _border(C.orange, 1.5),
        ),
      ),
      SizedBox(height: 12.h),
      Text(
        'Машины гэрчилгээн дээрх "Рамын дугаар" хэсгээс харна уу. '
        'Европ, Америк машинд 17 оронтой VIN кодоо оруулна.',
        style: TextStyle(color: C.muted, fontSize: 13.sp, height: 1.45),
      ),
      if (m != null) ...[
        SizedBox(height: 20.h),
        Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: C.orange),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 26.r,
                    height: 26.r,
                    decoration: const BoxDecoration(
                      color: C.orange,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Iconsax.tick_circle,
                      size: 16.sp,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Машин танигдлаа',
                    style: TextStyle(
                      color: C.orange,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14.h),
              Row(
                children: [
                  IconBox(Iconsax.car, size: 52.r),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${m.make.name} ${m.gen.name}',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${m.gen.frameLabel} · ${m.gen.kind} · ${m.gen.years} оны үе',
                          style: TextStyle(color: C.muted, fontSize: 13.sp),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                child: const Divider(height: 1, color: C.border),
              ),
              Text(
                'Үйлдвэрлэсэн он',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 10.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: BoxDecoration(
                  color: C.bg,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: C.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: controller.vinYear,
                    dropdownColor: C.card,
                    icon: Icon(Iconsax.arrow_down_1, size: 18.sp),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: C.text,
                    ),
                    items: [
                      for (final y in controller.yearsOf(m.gen))
                        DropdownMenuItem(value: y, child: Text('$y')),
                    ],
                    onChanged: controller.setVinYear,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  // ---------------- Жагсаалтаас ----------------
  List<Widget> _listTab() {
    final c = controller;
    final step = c.step;
    return [
      _stepper(),
      SizedBox(height: 22.h),
      Text(switch (step) {
        0 => 'Үйлдвэрлэгчээ сонгоно уу',
        1 => '${c.make?.name}-ийн аль загвар вэ?',
        2 => '${c.model?.name}-ийн аль үе вэ?',
        _ => 'Аль онд үйлдвэрлэсэн бэ?',
      }, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800)),
      SizedBox(height: 14.h),
      if (step == 0 && c.catalogLoading) const RadioRowsSkeleton(),
      if (step == 0 && !c.catalogLoading && carCatalog.isEmpty)
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32.h),
          child: Column(
            children: [
              Text(
                c.catalogFailed
                    ? 'Жагсаалтыг ачаалж чадсангүй'
                    : 'Жагсаалт хоосон байна',
                style: TextStyle(color: C.muted, fontSize: 13.sp),
              ),
              SizedBox(height: 12.h),
              OutlineBtn('Дахин оролдох', onPressed: c.loadCatalog),
            ],
          ),
        ),
      if (step == 0)
        for (final m in carCatalog)
          _radio(m.name, null, c.make == m, () => c.pickMake(m)),
      if (step == 1)
        for (final m in c.make!.models)
          _radio(m.name, null, c.model == m, () => c.pickModel(m)),
      if (step == 2)
        for (final g in c.model!.generations)
          _radio(
            g.name,
            '${g.frameLabel} · ${g.years}',
            c.gen == g,
            () => c.pickGen(g),
          ),
      if (step == 3)
        for (final y in c.yearsOf(c.gen!))
          _radio('$y', null, c.year == y, () => c.pickYear(y)),
    ];
  }

  Widget _stepper() => Container(
    padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
    decoration: BoxDecoration(
      color: C.card,
      borderRadius: BorderRadius.circular(20.r),
      border: Border.all(color: C.border),
    ),
    child: Row(
      children: [
        for (var i = 0; i < AddCarController.stepTitles.length; i++)
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => controller.goStep(i),
              child: Column(
                children: [
                  _stepDot(i),
                  SizedBox(height: 8.h),
                  Text(
                    AddCarController.stepTitles[i],
                    style: TextStyle(color: C.muted, fontSize: 12.sp),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    i < controller.step
                        ? (controller.stepValue(i) ?? '—')
                        : '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                      color: i < controller.step ? C.text : C.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Widget _stepDot(int i) {
    final done = i < controller.step;
    final current = i == controller.step;
    return Container(
      width: 28.r,
      height: 28.r,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? C.orange : Colors.transparent,
        border: Border.all(
          color: done || current ? C.orange : C.muted,
          width: 2,
        ),
      ),
      child: done
          ? Icon(Iconsax.tick_circle, size: 16.sp, color: Colors.black)
          : Text(
              '${i + 1}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: current ? C.orange : C.muted,
              ),
            ),
    );
  }

  Widget _radio(String title, String? sub, bool on, VoidCallback onTap) =>
      Padding(
        padding: EdgeInsets.only(bottom: 12.h),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
            decoration: BoxDecoration(
              color: on ? C.orangeDark : C.card,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: on ? C.orange : C.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (sub != null) ...[
                        SizedBox(height: 4.h),
                        Text(
                          sub,
                          style: TextStyle(color: C.muted, fontSize: 13.sp),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  width: 26.r,
                  height: 26.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: on ? C.orange : C.muted,
                      width: 2,
                    ),
                  ),
                  child: on
                      ? Container(
                          width: 12.r,
                          height: 12.r,
                          decoration: const BoxDecoration(
                            color: C.orange,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      );

  Widget _label(String t) => Padding(
    padding: EdgeInsets.only(bottom: 10.h),
    child: Text(
      t,
      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
    ),
  );

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18.r),
    borderSide: BorderSide(color: c, width: w),
  );
}
