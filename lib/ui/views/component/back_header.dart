import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class BackHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? eyebrow, subtitle;
  const BackHeader(this.title, {super.key, this.eyebrow, this.subtitle});

  @override
  // Жижиг дэлгэцэнд 44px-ийн буцах товч багтахаар өндрийг хязгаарлана.
  Size get preferredSize => Size.fromHeight(tapSize(76.h - 18.h) + 18.h);

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.border)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 10.h),
        child: Row(
          children: [
            Semantics(
              button: true,
              label: 'Буцах',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => popRoute(),
                child: Container(
                  width: tapSize(44.r),
                  height: tapSize(44.r),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: C.border),
                  ),
                  child: Icon(Iconsax.arrow_left, size: 22.sp),
                ),
              ),
            ),
            SizedBox(width: 14.w),
            // Тогтмол өндөртэй тул мөр бүрийг 1 мөрөөр хязгаарлаж, урт нэрийг таслана.
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (eyebrow != null)
                    Text(
                      eyebrow!.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: C.orange,
                        fontSize: 11.sp,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: C.muted, fontSize: 12.sp),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
