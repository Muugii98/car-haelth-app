import 'package:car_health/core/utils/time_ago.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/reminder/reminders_ctrl.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/chip_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

/// Сануулга нэмэх sheet: төрөл (эсвэл өөрөө бичих) + дуусах огноо.
class AddReminderSheet extends StatefulWidget {
  final RemindersController ctrl;
  final String car;
  const AddReminderSheet(this.ctrl, {super.key, this.car = ''});

  @override
  State<AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<AddReminderSheet> {
  final _custom = TextEditingController();
  int _type = 0;
  DateTime? _due;

  /// "Хадгалах" дарсны дараа дутуу талбарыг улаанаар тэмдэглэнэ.
  bool _tried = false;

  /// Давхар дарахад 2 сануулга үүсэж, доорх хуудас ч хаагдахаас сэргийлнэ.
  bool _saving = false;

  bool get _isOther => _type == RemindersController.presets.length - 1;

  String get _title =>
      _isOther ? _custom.text.trim() : RemindersController.presets[_type];

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _due ?? now.add(const Duration(days: 30)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: C.orange,
            surface: C.card,
          ),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _due = d);
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_title.isEmpty || _due == null) {
      setState(() => _tried = true);
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.ctrl.add(_title, _due!, car: widget.car);
    } catch (e) {
      // Дискэнд хадгалж чадаагүй ч жагсаалтад нэмэгдсэн; sheet-ийг хаана.
      debugPrint('Сануулга хадгалах алдаа: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    // Get.back() биш: хэрэглэгч энэ хооронд sheet-ийг хаасан бол доорх
    // хуудсыг хаахгүйн тулд зөвхөн энэ sheet-ийн route-ийг хаана.
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20.w,
      20.h,
      20.w,
      // Гарын өндрийг Get.bottomSheet өөрөө нэмдэг (давхар тооцвол товч дээш хөөгдөнө).
      20.h,
    ),
    child: SafeArea(
      // Жижиг дэлгэцэнд гар нээлттэй үед багтахгүй бол гүйлгэнэ.
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Сануулга нэмэх',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 16.h),
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                for (final (i, t) in RemindersController.presets.indexed)
                  Chip2(
                    t,
                    selected: _type == i,
                    onTap: () => setState(() => _type = i),
                  ),
              ],
            ),
            if (_isOther) ...[
              SizedBox(height: 14.h),
              TextField(
                controller: _custom,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Сануулгын нэр',
                  errorText: _tried && _title.isEmpty
                      ? 'Сануулгын нэрээ бичнэ үү'
                      : null,
                ),
              ),
            ],
            SizedBox(height: 16.h),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                height: 48.h,
                padding: EdgeInsets.symmetric(horizontal: 14.w),
                decoration: BoxDecoration(
                  color: C.bg,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: _tried && _due == null ? C.danger : C.border,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Iconsax.calendar_1, color: C.orange, size: 18.sp),
                    SizedBox(width: 10.w),
                    Text(
                      _due == null ? 'Дуусах огноо сонгох' : formatDate(_due!),
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: _due == null ? C.muted : C.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_tried && _due == null)
              Padding(
                padding: EdgeInsets.only(top: 6.h, left: 4.w),
                child: Text(
                  'Дуусах огноогоо сонгоно уу',
                  style: TextStyle(color: C.danger, fontSize: 11.sp),
                ),
              ),
            SizedBox(height: 18.h),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                'Хадгалах',
                height: 48.h,
                loading: _saving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
