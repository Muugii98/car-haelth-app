import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/profile/profile_ctrl.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/chip_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class TopUpSheet extends StatelessWidget {
  final ProfileController ctrl;
  const TopUpSheet(this.ctrl, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20.w,
      20.h,
      20.w,
      MediaQuery.of(context).viewInsets.bottom + 20.h,
    ),
    child: GetBuilder<ProfileController>(
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Данс цэнэглэх',
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: [
              for (final a in ProfileController.quickAmounts)
                Chip2(
                  money(a),
                  selected: ctrl.amountValue == a,
                  onTap: () => ctrl.pickAmount(a),
                ),
            ],
          ),
          SizedBox(height: 16.h),
          TextField(
            controller: ctrl.amount,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              MoneyInputFormatter(),
            ],
            onChanged: (_) => ctrl.update(),
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: 'Дүн',
              hintText: '50,000',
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
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton('Цэнэглэх', onPressed: ctrl.topUp),
          ),
        ],
      ),
    ),
  );
}
