import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/help_ctrl.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class HelpPage extends GetView<HelpController> {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Тусламж', eyebrow: 'Профайл'),
    body: GetBuilder<HelpController>(
      builder: (_) {
        if (controller.loading) {
          return skPage([const HelpSkeleton()]);
        }
        if (controller.failed) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Мэдээлэл ачаалж чадсангүй',
                  style: TextStyle(color: C.muted, fontSize: 13.sp),
                ),
                SizedBox(height: 12.h),
                OutlineBtn('Дахин оролдох', onPressed: controller.load),
              ],
            ),
          );
        }
        return RefreshIndicator(
          color: C.orange,
          backgroundColor: C.card,
          onRefresh: controller.load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(20.r),
            children: [
              if (controller.faq.isNotEmpty) ...[
                Text(
                  'Түгээмэл асуулт',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 12.h),
                _faq(context),
                SizedBox(height: 26.h),
              ],
              if (controller.contacts.isNotEmpty) ...[
                Text(
                  'Холбоо барих',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 12.h),
                for (final c in controller.contacts) ...[
                  _contact(c),
                  SizedBox(height: 12.h),
                ],
                Center(
                  child: Text(
                    'Дарж хуулах · Даваа–Баасан 09:00–18:00',
                    style: TextStyle(color: C.muted, fontSize: 11.sp),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );

  Widget _faq(BuildContext context) {
    final faq = controller.faq;
    return Container(
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: C.border),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (final (i, q) in faq.indexed) ...[
                ExpansionTile(
                  tilePadding: EdgeInsets.symmetric(horizontal: 18.w),
                  childrenPadding: EdgeInsets.fromLTRB(18.w, 0, 18.w, 16.h),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  iconColor: C.orange,
                  collapsedIconColor: C.muted,
                  title: Text(
                    q.question,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  children: [
                    Text(
                      q.answer,
                      style: TextStyle(
                        color: C.muted,
                        fontSize: 12.sp,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
                if (i < faq.length - 1)
                  const Divider(height: 1, color: C.border),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _contact(ContactItem c) => AppCard(
    onTap: () {
      Clipboard.setData(ClipboardData(text: c.value));
      Get.snackbar(c.label, 'Хууллаа: ${c.value}');
    },
    child: Row(
      children: [
        Icon(c.icon, color: C.orange),
        SizedBox(width: 14.w),
        Text(
          c.label,
          style: TextStyle(color: C.muted, fontSize: 13.sp),
        ),
        const Spacer(),
        Text(
          c.value,
          style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}
