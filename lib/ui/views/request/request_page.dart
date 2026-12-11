import 'package:car_health/ui/views/component/car_picker_sheet.dart';
import 'package:car_health/core/constants/theme.dart';
import 'package:car_health/ui/skeletons/skeleton_blocks.dart';
import 'package:car_health/core/constants/values.dart';
import 'package:car_health/core/models/car/car_model.dart';
import 'package:car_health/core/controllers/request/request_ctrl.dart';
import 'package:car_health/ui/views/component/app_card.dart';
import 'package:car_health/ui/views/component/back_header.dart';
import 'package:car_health/ui/views/component/button_component.dart';
import 'package:car_health/ui/views/component/chip_component.dart';
import 'package:car_health/ui/views/component/floating_bottom.dart';
import 'package:car_health/ui/views/component/image_source_sheet.dart';
import 'package:car_health/ui/views/component/photo_image.dart';
import 'package:car_health/material.dart';
import 'package:car_health/ui/views/component/photo_remove_button.dart';
import 'package:car_health/ui/views/component/segment_tabs.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:get/get.dart';

class RequestPage extends GetView<RequestController> {
  const RequestPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BackHeader('Хүсэлт'),
    body: FloatingBottom(
      content: GetBuilder<RequestController>(
        builder: (_) => ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            20.w,
            20.h,
            20.w,
            FloatingBottom.contentPadding,
          ),
          children: [
            _tabs(),
            SizedBox(height: 12.h),
            _broadcastNote(),
            if (controller.tab == 0) ..._parts() else ..._repair(),
          ],
        ),
      ),
      button: GetBuilder<RequestController>(
        builder: (_) => PrimaryButton(
          'Хүсэлт илгээх',
          onPressed: controller.submit,
          loading: controller.submitting,
        ),
      ),
    ),
  );

  Widget _tabs() => SegmentTabs(
    labels: const ['Сэлбэг хайх', 'Авто засвар'],
    icons: const [Iconsax.search_normal_1, Iconsax.setting_2],
    selected: controller.tab,
    onChanged: controller.setTab,
  );

  /// Олон мөрт талбарт: гар нээгдэхэд Flutter зөвхөн курсорын мөрийг
  /// харагдуулдаг тул талбар гарын ард үргэлжилдэг. Талбарын бүтэн өндрийг
  /// гарын дээр гаргахын тулд доошоо талбарын өндөртэй ойролцоо зай нэхнэ.
  EdgeInsets get _noteScrollPadding => EdgeInsets.only(bottom: 120.h);

  /// Нэг мөрт талбарт: курсорын мөр + бага зэрэг зай хангалттай.
  EdgeInsets get _fieldScrollPadding => EdgeInsets.only(bottom: 56.h);

  /// Хүсэлт хаашаа явдгийг урьдчилан тайлбарлана.
  Widget _broadcastNote() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Iconsax.info_circle, color: C.muted, size: 15.sp),
      SizedBox(width: 8.w),
      Expanded(
        child: Text(
          'Хүсэлт бүртгэлтэй бүх дэлгүүр, засварын газарт илгээгдэж, '
          'санал ирнэ. Ихэнх тохиолдолд хэдхэн минутын дотор хариу ирдэг.',
          style: TextStyle(color: C.muted, fontSize: 11.5.sp, height: 1.4),
        ),
      ),
    ],
  );

  List<Widget> _parts() => [
    _label('Машин'),
    _carCard(),
    _label('Сэлбэгийн нэр'),
    TextField(
      controller: controller.name,
      scrollPadding: _fieldScrollPadding,
      style: TextStyle(fontSize: 13.sp),
      decoration: _dec(null, error: controller.nameError),
    ),
    _label('Зураг'),
    _photos(),
    _label('Төлөв'),
    Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: [
        for (final (i, t) in ['Шинэ', 'Хуучин', 'Аль нь ч'].indexed)
          Chip2(
            t,
            selected: controller.cond == i,
            onTap: () => controller.setCond(i),
          ),
      ],
    ),
    _label('Нэмэлт тайлбар'),
    TextField(
      controller: controller.note,
      maxLines: 4,
      scrollPadding: _noteScrollPadding,
      decoration: _dec('Жишээ нь: эх үйлдвэрийнх байвал сайн'),
    ),
  ];

  List<Widget> _repair() => [
    _label('Машин'),
    _carCard(),
    _label('Засварын төрөл'),
    Wrap(
      spacing: 10.w,
      runSpacing: 10.h,
      children: [
        for (final (i, t) in RequestController.repairTypes.indexed)
          Chip2(
            t,
            selected: controller.repairType == i,
            onTap: () => controller.setRepairType(i),
          ),
      ],
    ),
    if (controller.isOtherRepair) ...[
      SizedBox(height: 14.h),
      TextField(
        controller: controller.customRepair,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        scrollPadding: _fieldScrollPadding,
        style: TextStyle(fontSize: 13.sp),
        decoration: _dec(
          'Засварын төрлөө бичнэ үү (жишээ нь: Хаалга засах)',
          error: controller.repairError,
        ),
      ),
    ],
    _label('Асуудлын тайлбар'),
    TextField(
      controller: controller.repairNote,
      maxLines: 4,
      scrollPadding: _noteScrollPadding,
      decoration: _dec(
        'Жишээ нь: хөдөлгүүр асахдаа сонсогдох чимээ гарч байна',
      ),
    ),
    _label('Зураг'),
    _photos(),
  ];

  Widget _carCard() {
    if (controller.carsLoading) return skBox(double.infinity, 62.h, r: 20.r);
    final cars = controller.cars;
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
      onTap: cars.isEmpty
          ? () => Get.toNamed('/add-car')
          : () => showCarPickerSheet(
              cars: cars,
              selectedId: controller.car.id,
              onPick: controller.selectCar,
            ),
      child: Row(
        children: [
          Icon(Iconsax.car, color: C.orange, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: cars.isEmpty
                ? Text(
                    'Машин нэмэх',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.car.name,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (_carInfo(controller.car).isNotEmpty) ...[
                        SizedBox(height: 3.h),
                        Text(
                          _carInfo(controller.car),
                          style: TextStyle(color: C.muted, fontSize: 12.sp),
                        ),
                      ],
                    ],
                  ),
          ),
          Text(
            cars.length > 1 ? 'Солих' : '',
            style: TextStyle(
              color: C.orange,
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(width: 6.w),
          Icon(Iconsax.arrow_right_3, color: C.muted, size: 16.sp),
        ],
      ),
    );
  }

  String _carInfo(Car c) => [
    if (c.year.isNotEmpty) c.year,
    if (c.frame.isNotEmpty) c.frame,
    if (c.engine.isNotEmpty) c.engine,
  ].join(' · ');

  void _addPhoto() =>
      showImageSourceSheet(title: 'Зураг нэмэх', onPick: controller.pickPhoto);

  Widget _photos() => SizedBox(
    height: 92.r,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final (i, path) in controller.photos.indexed)
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 92.r,
                height: 92.r,
                margin: EdgeInsets.only(right: 10.w),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: C.surface2,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: PhotoImage(path, width: 92.r, height: 92.r),
              ),
              Positioned(
                top: 0,
                right: 10.w,
                child: PhotoRemoveButton(
                  onTap: () => controller.removePhoto(i),
                ),
              ),
            ],
          ),
        if (controller.photos.length < RequestController.maxPhotos)
          GestureDetector(
            onTap: _addPhoto,
            child: Container(
              width: 92.r,
              height: 92.r,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: C.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Iconsax.camera, color: C.orange),
                  SizedBox(height: 6.h),
                  Text(
                    'Нэмэх',
                    style: TextStyle(
                      color: C.muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  Widget _label(String t) => Padding(
    padding: EdgeInsets.only(top: 22.h, bottom: 10.h),
    child: Text(
      t,
      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w800),
    ),
  );

  /// Загвар нь theme-ийн inputDecorationTheme-ээс; энд зөвхөн ялгаатай хэсэг.
  InputDecoration _dec(String? hint, {String? error}) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: C.muted, fontSize: 14.sp),
    errorText: error,
    enabledBorder: inputBorder(hint == null ? C.orange : C.border, 1, 18),
    focusedBorder: inputBorder(C.orange, 1, 18),
    errorBorder: inputBorder(C.danger, 1, 18),
    focusedErrorBorder: inputBorder(C.danger, 1.5, 18),
  );
}
