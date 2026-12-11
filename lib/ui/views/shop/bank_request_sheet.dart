import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/shop/shop_info_ctrl.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/utils/validators.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/ui/views/component/auth_field.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

/// Данс солих (эсвэл анх бүртгүүлэх) хүсэлтийн sheet. Илгээсний дараа админ
/// баталтал одоогийн данс хэвээр байна.
class BankRequestSheet extends StatefulWidget {
  final ShopInfoController ctrl;
  const BankRequestSheet(this.ctrl, {super.key});

  static Future<void> show(ShopInfoController ctrl) =>
      AppSheet.show<void>(BankRequestSheet(ctrl));

  @override
  State<BankRequestSheet> createState() => _BankRequestSheetState();
}

class _BankRequestSheetState extends State<BankRequestSheet> {
  final _form = GlobalKey<FormState>();
  final _bank = TextEditingController();
  final _account = TextEditingController();
  final _holder = TextEditingController();
  final _note = TextEditingController();

  /// Давхар дарахад 2 хүсэлт илгээгдэхээс сэргийлнэ.
  bool _sending = false;

  /// Нэг удаа илгээх гэж оролдсоны дараа талбар засах бүрд алдааг шинэчилнэ
  /// (бөглөсөн талбарын улаан мессеж арилна).
  bool _tried = false;

  @override
  void dispose() {
    _bank.dispose();
    _account.dispose();
    _holder.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    if (!(_form.currentState?.validate() ?? false)) {
      setState(() => _tried = true);
      return;
    }
    setState(() => _sending = true);
    final ok = await widget.ctrl.sendBankRequest(
      bankName: _bank.text,
      bankAccount: _account.text,
      bankAccountName: _holder.text,
      note: _note.text,
    );
    if (mounted) setState(() => _sending = false);
    if (!ok || !mounted) return;
    // Зөвхөн энэ sheet-ийг хаана (доорх хуудсыг биш).
    Navigator.of(context).pop();
    await showResultDialog(
      success: true,
      title: 'Хүсэлт илгээгдлээ',
      message:
          'Админ шалгаж баталсны дараа таны данс солигдоно. '
          'Тэр хүртэл хэрэглэгчид одоогийн данс харагдана.',
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    // Гарын өндрийг Get.bottomSheet өөрөө нэмдэг.
    padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
    child: SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          SizedBox(height: 16.h),
          Flexible(
            child: SingleChildScrollView(
              child: Form(
                key: _form,
                autovalidateMode: _tried
                    ? AutovalidateMode.always
                    : AutovalidateMode.disabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Данс солих хүсэлт',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      'Аюулгүй байдлын үүднээс дансыг админ шалгаж баталсны '
                      'дараа солино.',
                      style: TextStyle(
                        color: C.muted,
                        fontSize: 12.sp,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    AuthField(
                      label: 'Банк',
                      hint: 'Жишээ нь: Хаан банк',
                      icon: Iconsax.bank,
                      controller: _bank,
                      validator: (v) => validateRequired(v, 'Банкны нэрээ'),
                      maxLength: 60,
                    ),
                    SizedBox(height: 14.h),
                    AuthField(
                      label: 'Дансны дугаар',
                      hint: 'Дансны дугаар эсвэл IBAN',
                      icon: Iconsax.card,
                      controller: _account,
                      validator: validateBankAccount,
                      maxLength: 40,
                    ),
                    SizedBox(height: 14.h),
                    AuthField(
                      label: 'Данс эзэмшигч',
                      hint: 'Дансны эзэмшигчийн нэр',
                      icon: Iconsax.user_tick,
                      controller: _holder,
                      validator: (v) =>
                          validateRequired(v, 'Данс эзэмшигчийн нэрээ'),
                      maxLength: 100,
                    ),
                    SizedBox(height: 14.h),
                    AuthField(
                      label: 'Тайлбар (заавал биш)',
                      hint: 'Жишээ нь: банк сольсон',
                      icon: Iconsax.message_text,
                      controller: _note,
                      maxLength: 255,
                      textInputAction: TextInputAction.done,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              'Хүсэлт илгээх',
              loading: _sending,
              onPressed: _send,
            ),
          ),
        ],
      ),
    ),
  );
}
