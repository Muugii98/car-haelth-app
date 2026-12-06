import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/garage/add_custom_car_ctrl.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class AddCustomCarPage extends GetView<AddCustomCarController> {
  const AddCustomCarPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Жагсаалтад байхгүй машин'),
    body: Form(
      key: controller.formKey,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
        children: [
          Container(
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              color: C.orangeDark,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: C.orangeBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Iconsax.message_question, color: C.orange, size: 24.sp),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'Бид таны машиныг жагсаалтад нэмээд мэдэгдэнэ. Энэ хооронд '
                    'хүсэлт илгээх боломжтой — дэлгүүрүүд машины мэдээллийг '
                    'харж санал өгнө.',
                    style: TextStyle(fontSize: 13.sp, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 22.h),
          _field(
            'Үйлдвэрлэгч',
            'Жишээ нь: Subaru',
            controller.make,
            validator: controller.required,
          ),
          _field(
            'Загвар',
            'Жишээ нь: Forester',
            controller.model,
            validator: controller.required,
          ),
          _field(
            'Үйлдвэрлэсэн он',
            'Жишээ нь: 2014',
            controller.year,
            validator: controller.validateYear,
            keyboard: TextInputType.number,
            digitsOnly: true,
            maxLength: 4,
          ),
          _field(
            'Рамын дугаар / VIN',
            'Сэлбэг тохируулахад тусална',
            controller.vin,
            optional: true,
          ),
        ],
      ),
    ),
    bottomNavigationBar: BottomActionBar(
      bordered: true,
      child: SizedBox(
        width: double.infinity,
        child: PrimaryButton('Хадгалах', onPressed: controller.save),
      ),
    ),
  );

  Widget _field(
    String label,
    String hint,
    TextEditingController c, {
    String? Function(String?)? validator,
    TextInputType? keyboard,
    bool digitsOnly = false,
    int? maxLength,
    bool optional = false,
  }) => Padding(
    padding: EdgeInsets.only(bottom: 18.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
            children: [
              if (optional)
                TextSpan(
                  text: ' (заавал биш)',
                  style: TextStyle(
                    color: C.muted,
                    fontWeight: FontWeight.w400,
                    fontSize: 13.sp,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 10.h),
        TextFormField(
          controller: c,
          validator: validator,
          keyboardType: keyboard,
          maxLength: maxLength,
          inputFormatters: digitsOnly
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          style: TextStyle(fontSize: 13.sp),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: TextStyle(color: C.muted, fontSize: 13.sp),
            filled: true,
            fillColor: C.card,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 20.w,
              vertical: 18.h,
            ),
            enabledBorder: inputBorder(C.border, 1, 18),
            focusedBorder: inputBorder(C.orange, 1.5, 18),
            errorBorder: inputBorder(C.danger, 1, 18),
            focusedErrorBorder: inputBorder(C.danger, 1.5, 18),
          ),
        ),
      ],
    ),
  );
}
