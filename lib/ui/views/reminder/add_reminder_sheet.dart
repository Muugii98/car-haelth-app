import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/reminder/reminders_ctrl.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/chip_component.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

String formatDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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
    if (_title.isEmpty || _due == null) return;
    await widget.ctrl.add(_title, _due!, car: widget.car);
    Get.back();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20.w,
      20.h,
      20.w,
      MediaQuery.of(context).viewInsets.bottom + 20.h,
    ),
    child: SafeArea(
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
              decoration: const InputDecoration(hintText: 'Сануулгын нэр'),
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
                border: Border.all(color: C.border),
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
          SizedBox(height: 18.h),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              'Хадгалах',
              height: 48.h,
              onPressed: _title.isEmpty || _due == null ? null : _save,
            ),
          ),
        ],
      ),
    ),
  );
}
