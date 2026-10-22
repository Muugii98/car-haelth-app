import 'package:car_health/core/constants/values.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletons/skeletons.dart';

/// Skeleton loading-ийн үндсэн блокууд (`skeletons` багцын SkeletonAvatar/SkeletonLine дээр).
/// Блок бүр өөрийн shimmer-тэй тул карт (бодит дизайнтай ижил) дотор тавьж болно.

/// Дөрвөлжин блок (зураг, товч, шошго).
Widget skBox(double w, double h, {double r = 12}) => SkeletonAvatar(
  style: SkeletonAvatarStyle(
    width: w,
    height: h,
    borderRadius: BorderRadius.circular(r),
  ),
);

/// Дугуй блок (avatar, дүрс).
Widget skCircle(double d) => SkeletonAvatar(
  style: SkeletonAvatarStyle(width: d, height: d, shape: BoxShape.circle),
);

/// Текстийн мөр. [w] өгөөгүй бол боломжит өргөнийг дүүргэнэ.
Widget skLine({double? w, double h = 12}) => SkeletonLine(
  style: SkeletonLineStyle(
    width: w ?? double.infinity,
    height: h,
    borderRadius: BorderRadius.circular(6),
  ),
);

/// Бодит [AppCard]-тай ижил хүрээтэй карт (дотор нь skeleton блокууд).
Widget skCard({required Widget child, EdgeInsets? padding}) => Container(
  width: double.infinity,
  padding: padding ?? EdgeInsets.all(16.r),
  decoration: BoxDecoration(
    color: C.card,
    borderRadius: BorderRadius.circular(20.r),
    border: Border.all(color: C.border),
  ),
  child: child,
);

/// Skeleton-уудыг босоо жагсаалтаар зайтай байрлуулна.
Widget skList(int count, Widget Function(int i) item, {double gap = 12}) =>
    Column(
      children: [
        for (var i = 0; i < count; i++) ...[
          item(i),
          if (i < count - 1) SizedBox(height: gap.h),
        ],
      ],
    );

/// Бүтэн хуудасны skeleton: гүйлгэгдэхгүй ListView (хуудасны жинхэнэ зайтай).
Widget skPage(List<Widget> children, {EdgeInsets? padding}) => ListView(
  physics: const NeverScrollableScrollPhysics(),
  padding: padding ?? EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
  children: children,
);

// ---------------------------------------------------------------------------
// Нүүр хуудас
// ---------------------------------------------------------------------------

/// "Миний хүсэлтүүд" жагсаалтын skeleton.
class RequestCardsSkeleton extends StatelessWidget {
  final int count;
  const RequestCardsSkeleton({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (_) => skCard(
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skLine(w: 130.w, h: 14.h),
                SizedBox(height: 8.h),
                skLine(w: 80.w, h: 11.h),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          skBox(112.w, 36.h, r: 12.r),
        ],
      ),
    ),
  );
}

/// "Түгээмэл сэлбэг" chip-үүдийн skeleton.
class ChipsSkeleton extends StatelessWidget {
  final int count;
  const ChipsSkeleton({super.key, this.count = 6});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10.w,
    runSpacing: 10.h,
    children: [
      for (var i = 0; i < count; i++)
        skBox([150, 90, 120, 130, 160, 100][i % 6].w, 44.h, r: 22.r),
    ],
  );
}

// ---------------------------------------------------------------------------
// Ангилал
// ---------------------------------------------------------------------------

class CategoryGridSkeleton extends StatelessWidget {
  const CategoryGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    mainAxisSpacing: 12.h,
    crossAxisSpacing: 12.w,
    childAspectRatio: .86,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (var i = 0; i < 12; i++)
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(color: C.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              skBox(54.r, 54.r, r: 18.r),
              SizedBox(height: 12.h),
              skLine(w: 56.w, h: 11.h),
            ],
          ),
        ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Гараж
// ---------------------------------------------------------------------------

class CarCardsSkeleton extends StatelessWidget {
  final int count;
  const CarCardsSkeleton({super.key, this.count = 2});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (_) => skCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Row(
              children: [
                skBox(48.r, 48.r, r: 14.r),
                SizedBox(width: 14.w),
                Expanded(
                  child: skLine(w: 130.w, h: 14.h),
                ),
                skBox(86.w, 36.h, r: 12.r),
              ],
            ),
          ),
          const Divider(height: 1, color: C.border),
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        skLine(w: 36.w, h: 10.h),
                        SizedBox(height: 8.h),
                        skLine(w: 60.w, h: 13.h),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
    gap: 14,
  );
}

// ---------------------------------------------------------------------------
// Захиалга
// ---------------------------------------------------------------------------

class OrderCardsSkeleton extends StatelessWidget {
  final int count;
  const OrderCardsSkeleton({super.key, this.count = 2});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (_) => skCard(
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: skLine(w: 140.w, h: 14.h),
              ),
              SizedBox(width: 12.w),
              skLine(w: 70.w, h: 14.h),
            ],
          ),
          SizedBox(height: 10.h),
          skLine(w: 170.w, h: 11.h),
          SizedBox(height: 16.h),
          const Divider(height: 1, color: C.border),
          SizedBox(height: 16.h),
          for (var i = 0; i < 4; i++) ...[
            Row(
              children: [
                skCircle(26.r),
                SizedBox(width: 14.w),
                skLine(w: [120, 150, 110, 90][i].w, h: 12.h),
              ],
            ),
            if (i < 3) SizedBox(height: 18.h),
          ],
        ],
      ),
    ),
    gap: 14,
  );
}

// ---------------------------------------------------------------------------
// Үнийн санал
// ---------------------------------------------------------------------------

class OfferCardsSkeleton extends StatelessWidget {
  final int count;
  const OfferCardsSkeleton({super.key, this.count = 2});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (_) => skCard(
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              skBox(56.r, 56.r, r: 14.r),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    skLine(w: 120.w, h: 14.h),
                    SizedBox(height: 8.h),
                    skLine(w: 160.w, h: 11.h),
                    SizedBox(height: 6.h),
                    skLine(w: 90.w, h: 11.h),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              skLine(w: 72.w, h: 18.h),
            ],
          ),
          SizedBox(height: 14.h),
          Row(
            children: [
              skBox(64.w, 26.h, r: 10.r),
              SizedBox(width: 6.w),
              skBox(96.w, 26.h, r: 10.r),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(child: skBox(double.infinity, 40.h, r: 12.r)),
              SizedBox(width: 10.w),
              Expanded(child: skBox(double.infinity, 40.h, r: 12.r)),
            ],
          ),
        ],
      ),
    ),
    gap: 14,
  );
}

// ---------------------------------------------------------------------------
// Мэдэгдэл, хаяг, тусламж, жагсаалтын мөр
// ---------------------------------------------------------------------------

class NotificationListSkeleton extends StatelessWidget {
  final int count;
  const NotificationListSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (_) => skCard(
      padding: EdgeInsets.all(16.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          skCircle(42.r),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skLine(w: 150.w, h: 13.h),
                SizedBox(height: 8.h),
                skLine(h: 11.h),
                SizedBox(height: 6.h),
                skLine(w: 110.w, h: 11.h),
                SizedBox(height: 8.h),
                skLine(w: 60.w, h: 10.h),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class AddressCardsSkeleton extends StatelessWidget {
  final int count;
  const AddressCardsSkeleton({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (_) => skCard(
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          skBox(44.r, 44.r, r: 14.r),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skLine(w: 90.w, h: 14.h),
                SizedBox(height: 8.h),
                skLine(h: 11.h),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          skCircle(24.r),
        ],
      ),
    ),
  );
}

/// Тусламж: түгээмэл асуулт + холбоо барих.
class HelpSkeleton extends StatelessWidget {
  const HelpSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      skLine(w: 120.w, h: 13.h),
      SizedBox(height: 12.h),
      skCard(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 8.h),
        child: Column(
          children: [
            for (var i = 0; i < 4; i++) ...[
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Row(
                  children: [
                    Expanded(
                      child: skLine(w: [200, 170, 220, 150][i].w, h: 13.h),
                    ),
                    skCircle(18.r),
                  ],
                ),
              ),
              if (i < 3) const Divider(height: 1, color: C.border),
            ],
          ],
        ),
      ),
      SizedBox(height: 26.h),
      skLine(w: 100.w, h: 13.h),
      SizedBox(height: 12.h),
      skList(
        2,
        (_) => skCard(
          padding: EdgeInsets.all(18.r),
          child: Row(
            children: [
              skCircle(22.r),
              SizedBox(width: 14.w),
              skLine(w: 50.w, h: 13.h),
              const Spacer(),
              skLine(w: 110.w, h: 13.h),
            ],
          ),
        ),
      ),
    ],
  );
}

/// Радио сонголтын мөрүүд (машины каталог гэх мэт).
class RadioRowsSkeleton extends StatelessWidget {
  final int count;
  const RadioRowsSkeleton({super.key, this.count = 6});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (i) => skCard(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 20.h),
      child: Row(
        children: [
          Expanded(
            child: skLine(w: [110, 80, 100, 90, 70, 120][i % 6].w, h: 13.h),
          ),
          skCircle(26.r),
        ],
      ),
    ),
  );
}

/// Бүртгэлийн эрх сонгох картууд.
class RoleCardsSkeleton extends StatelessWidget {
  const RoleCardsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => skList(
    3,
    (_) => skCard(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Row(
        children: [
          skBox(42.r, 42.r, r: 13.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skLine(w: 110.w, h: 13.h),
                SizedBox(height: 7.h),
                skLine(w: 190.w, h: 11.h),
              ],
            ),
          ),
          skCircle(22.r),
        ],
      ),
    ),
    gap: 10,
  );
}

// ---------------------------------------------------------------------------
// Дэлгүүр
// ---------------------------------------------------------------------------

/// Дэлгүүрт ирсэн хүсэлт, санал, захиалгын картууд.
class ShopCardsSkeleton extends StatelessWidget {
  final int count;
  const ShopCardsSkeleton({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (_) => skCard(
      padding: EdgeInsets.all(18.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              skBox(110.w, 28.h, r: 10.r),
              const Spacer(),
              skLine(w: 70.w, h: 12.h),
            ],
          ),
          SizedBox(height: 16.h),
          skLine(w: 150.w, h: 14.h),
          SizedBox(height: 8.h),
          skLine(w: 110.w, h: 11.h),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(child: skBox(double.infinity, 42.h, r: 13.r)),
              SizedBox(width: 10.w),
              skBox(86.w, 42.h, r: 13.r),
            ],
          ),
        ],
      ),
    ),
    gap: 14,
  );
}

class ProductCardsSkeleton extends StatelessWidget {
  final int count;
  const ProductCardsSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) => skList(
    count,
    (_) => skCard(
      padding: EdgeInsets.all(16.r),
      child: Row(
        children: [
          skBox(60.r, 60.r, r: 14.r),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                skLine(w: 140.w, h: 14.h),
                SizedBox(height: 8.h),
                skLine(w: 90.w, h: 11.h),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    skLine(w: 70.w, h: 14.h),
                    SizedBox(width: 12.w),
                    skLine(w: 70.w, h: 11.h),
                  ],
                ),
              ],
            ),
          ),
          skCircle(24.r),
        ],
      ),
    ),
  );
}

/// Тайлан: орлогын карт, 4 статистик, түгээмэл хүсэлтүүд.
class ReportSkeleton extends StatelessWidget {
  const ReportSkeleton({super.key});

  Widget _stat() => Expanded(
    child: skCard(
      padding: EdgeInsets.all(14.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          skLine(w: 50.w, h: 15.h),
          SizedBox(height: 8.h),
          skLine(w: 80.w, h: 11.h),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      skCard(
        padding: EdgeInsets.all(18.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            skLine(w: 60.w, h: 11.h),
            SizedBox(height: 10.h),
            skLine(w: 170.w, h: 28.h),
          ],
        ),
      ),
      SizedBox(height: 12.h),
      Row(
        children: [
          _stat(),
          SizedBox(width: 12.w),
          _stat(),
        ],
      ),
      SizedBox(height: 12.h),
      Row(
        children: [
          _stat(),
          SizedBox(width: 12.w),
          _stat(),
        ],
      ),
      SizedBox(height: 26.h),
      skLine(w: 140.w, h: 13.h),
      SizedBox(height: 14.h),
      skCard(
        padding: EdgeInsets.all(18.r),
        child: Column(
          children: [
            for (var i = 0; i < 4; i++) ...[
              Row(
                children: [
                  Expanded(
                    child: skLine(w: [130, 110, 90, 70][i].w, h: 12.h),
                  ),
                  skLine(w: 20.w, h: 12.h),
                ],
              ),
              SizedBox(height: 8.h),
              skLine(h: 6.h),
              if (i < 3) SizedBox(height: 14.h),
            ],
          ],
        ),
      ),
    ],
  );
}
