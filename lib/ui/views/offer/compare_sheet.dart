import 'package:car_health/core/utils/dialogs.dart';
import 'package:car_health/ui/views/component/app_sheet.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/controllers/offer/offers_ctrl.dart';
import 'package:car_health/core/models/offer/offer_model.dart';
import 'package:car_health/core/utils/money.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Сонгосон саналуудыг (2-3) хүснэгт хэлбэрээр зэрэгцүүлж харуулна.
Future<void> showCompareSheet(OffersController ctrl) {
  final offers = ctrl.compared;
  return AppSheet.show(_CompareSheet(offers, onChoose: ctrl.choose));
}

class _CompareSheet extends StatelessWidget {
  final List<Offer> offers;
  final void Function(Offer) onChoose;
  const _CompareSheet(this.offers, {required this.onChoose});

  /// Мөр бүрийн (нэр, утга, хамгийн сайн нь онцлогдох эсэх).
  List<(String, List<String>, Set<int>)> _rows() {
    final prices = [for (final o in offers) o.price];
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final ratings = [for (final o in offers) o.rating];
    final maxRating = ratings.reduce((a, b) => a > b ? a : b);
    final maxSales = offers
        .map((o) => o.salesCount)
        .reduce((a, b) => a > b ? a : b);
    String dash(String s) => s.isEmpty ? '—' : s;
    return [
      (
        'Үнэ',
        [for (final o in offers) money(o.price)],
        {
          for (final (i, o) in offers.indexed)
            if (o.price == minPrice) i,
        },
      ),
      (
        'Үнэлгээ',
        [
          for (final o in offers)
            o.rating > 0 ? '${o.rating} (${o.ratingCount})' : '—',
        ],
        {
          if (maxRating > 0)
            for (final (i, o) in offers.indexed)
              if (o.rating == maxRating) i,
        },
      ),
      ('Нөхцөл', [for (final o in offers) dash(o.condition)], {}),
      ('Баталгаа', [for (final o in offers) dash(o.warranty)], {}),
      (
        'Борлуулалт',
        [for (final o in offers) '${o.salesCount}'],
        {
          if (maxSales > 0)
            for (final (i, o) in offers.indexed)
              if (o.salesCount == maxSales) i,
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Саналуудыг харьцуулах',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                SizedBox(width: 74.w),
                for (final o in offers)
                  Expanded(
                    child: Text(
                      o.shop,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            const Divider(height: 1, color: C.border),
            for (final r in rows) ...[
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Row(
                  children: [
                    SizedBox(
                      width: 74.w,
                      child: Text(
                        r.$1,
                        style: TextStyle(color: C.muted, fontSize: 12.sp),
                      ),
                    ),
                    for (final (i, v) in r.$2.indexed)
                      Expanded(
                        child: Text(
                          v,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: r.$3.contains(i) ? C.orange : C.text,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1, color: C.border),
            ],
            SizedBox(height: 14.h),
            Row(
              children: [
                SizedBox(width: 74.w),
                for (final o in offers)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: PrimaryButton(
                        'Сонгох',
                        height: 38.h,
                        onPressed: () {
                          popRoute();
                          onChoose(o);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
