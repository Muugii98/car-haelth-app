import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Утсаар залгана. Төхөөрөмж залгаж чадахгүй (iPad, SIM-гүй) бол дугаарыг
/// хуулж, мэдэгдэл харуулна — юу ч болохгүй мэт санагдуулахгүй.
Future<void> callPhone(String phone) async {
  final number = phone.trim();
  if (number.isEmpty) {
    Get.snackbar('Холбогдох', 'Утасны дугаар олдсонгүй');
    return;
  }
  if (await _launch(Uri(scheme: 'tel', path: number))) return;
  await Clipboard.setData(ClipboardData(text: number));
  Get.snackbar('Залгах боломжгүй', '$number дугаарыг хууллаа');
}

/// Гадны апп-д (газрын зураг, хөтөч) нээнэ. Амжилтгүй бол мэдэгдэл.
Future<void> openExternal(Uri uri) async {
  if (await _launch(uri)) return;
  Get.snackbar('Нээх боломжгүй', 'Холбоосыг нээх апп олдсонгүй');
}

Future<bool> _launch(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
