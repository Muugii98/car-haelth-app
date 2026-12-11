import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

/// Захиалга дууссаны дараа дэлгүүрт үнэлгээ (1–5 од) ба сэтгэгдэл үлдээх sheet.
/// [onSubmit] амжилттай бол true буцаана (алдааны dialog-ийг өөрөө харуулна).
class ReviewSheet extends StatefulWidget {
  final String shop;
  final Future<bool> Function(int rating, String comment) onSubmit;
  const ReviewSheet({super.key, required this.shop, required this.onSubmit});

  static Future<void> show({
    required String shop,
    required Future<bool> Function(int rating, String comment) onSubmit,
  }) => AppSheet.show<void>(ReviewSheet(shop: shop, onSubmit: onSubmit));

  static const labels = ['Муу', 'Дунд зэрэг', 'Сайн', 'Маш сайн', 'Гайхалтай'];

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  final _comment = TextEditingController();
  int _rating = 0;

  /// Давхар дарахад 2 удаа илгээгдэхээс сэргийлнэ.
  bool _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || _rating == 0) return;
    setState(() => _sending = true);
    final ok = await widget.onSubmit(_rating, _comment.text);
    if (mounted) setState(() => _sending = false);
    if (!ok || !mounted) return;
    // Зөвхөн энэ sheet-ийг хаана (доорх хуудсыг биш).
    Navigator.of(context).pop();
    await showResultDialog(
      success: true,
      title: 'Баярлалаа!',
      message: 'Таны үнэлгээ бусад хэрэглэгчдэд дэлгүүр сонгоход тусална.',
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
          SizedBox(height: 18.h),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Text(
                    'Үйлчилгээг үнэлнэ үү',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (widget.shop.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      widget.shop,
                      style: TextStyle(color: C.muted, fontSize: 13.sp),
                    ),
                  ],
                  SizedBox(height: 18.h),
                  StarRating(
                    rating: _rating,
                    size: 40,
                    onChanged: (v) => setState(() => _rating = v),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    _rating == 0
                        ? 'Од дээр дарж үнэлнэ үү'
                        : ReviewSheet.labels[_rating - 1],
                    style: TextStyle(
                      color: _rating == 0 ? C.muted : C.orange,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 18.h),
                  TextField(
                    controller: _comment,
                    maxLines: 4,
                    maxLength: 500,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText:
                          'Сэтгэгдэл (заавал биш): бараа, үйлчилгээ, хүргэлт…',
                      filled: true,
                      fillColor: C.bg,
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
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              'Илгээх',
              loading: _sending,
              onPressed: _rating == 0 ? null : _send,
            ),
          ),
        ],
      ),
    ),
  );
}

/// 1–5 од. [onChanged] өгвөл дарж сонгоно, үгүй бол зөвхөн харуулна.
class StarRating extends StatelessWidget {
  final int rating;
  final double size;
  final ValueChanged<int>? onChanged;
  const StarRating({
    super.key,
    required this.rating,
    this.size = 16,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        onChanged == null
            ? Padding(
                padding: EdgeInsets.only(right: 2.w),
                child: _star(i),
              )
            : Semantics(
                button: true,
                label: '$i од',
                child: InkResponse(
                  onTap: () => onChanged!(i),
                  radius: size.r * .7,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: _star(i),
                  ),
                ),
              ),
    ],
  );

  Widget _star(int i) => Icon(
    i <= rating ? Iconsax.star1 : Iconsax.star,
    color: i <= rating ? C.orange : C.muted,
    size: size.sp,
  );
}
