import 'package:flutter/widgets.dart';
import 'package:iconsax/iconsax.dart';

/// Backend-ийн `icon` түлхүүрийг (Iconsax нэр) дүрс болгоно. Үл мэдэх бол өгөгдмөл дүрс.
IconData iconOf(String? key) => switch (key) {
  'arrow_swap' => Iconsax.arrow_swap,
  'car' => Iconsax.car,
  'drop' => Iconsax.drop,
  'element_3' => Iconsax.element_3,
  'filter' => Iconsax.filter,
  'flash_1' => Iconsax.flash_1,
  'gas_station' => Iconsax.gas_station,
  'lamp_on' => Iconsax.lamp_on,
  'record_circle' => Iconsax.record_circle,
  'repeat' => Iconsax.repeat,
  'setting_2' => Iconsax.setting_2,
  'setting_4' => Iconsax.setting_4,
  'user_square' => Iconsax.user_square,
  'wind_2' => Iconsax.wind_2,
  _ => Iconsax.setting_2,
};
