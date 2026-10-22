import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lambda/modules/network_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling a background message");
  print(message.notification!.title);
}

class Notify {
  /// Апп нээлттэй (foreground) үед push мэдэгдэл ирэх бүрт дуудагдана — апп
  /// өөрийн жагсаалтыг шинэчлэхэд ашиглана.
  static void Function(RemoteMessage message)? onForegroundMessage;

  SharedPreferences? _prefs;
  NetworkUtil _netUtil = new NetworkUtil();

  Future? initNotify(String userId, BuildContext ctx) {
    Firebase.initializeApp().whenComplete(() async {
      await configFirebase(userId, ctx);
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      onForegroundMessage?.call(message);
      if (message.notification != null) {
        print(
            'Message also contained a notification: ${message.notification!.title}');
        print('Message also contained a image: ${message.data['image']}');

        Get.rawSnackbar(
          messageText: Container(
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18.0),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  // fat-app-ын хар ногоон "шил" snackbar загвар (BrandSnackbar)
                  decoration: BoxDecoration(
                    color: Color(0xff0e3f38).withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(18.0),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                  ),
                  child: Row(
                    children: [
                      message.data.containsKey('image') &&
                              message.data['image'] != null &&
                              message.data['image'] != ''
                          ? Container(
                              height: 40,
                              width: 40,
                              margin: EdgeInsets.only(right: 14),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(8)),
                                image: DecorationImage(
                                  image: NetworkImage(message.data['image']),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          : Container(
                              width: 40,
                              height: 40,
                              margin: EdgeInsets.only(right: 14),
                              decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.all(Radius.circular(8)),
                                  image: DecorationImage(
                                    image: AssetImage('assets/images/logo.png'),
                                    fit: BoxFit.cover,
                                  )),
                            ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.notification?.title ?? '',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              message.notification?.body ?? '',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          backgroundColor: Colors.transparent,
          onTap: (val) {
            if (message.data.containsKey('deep_link')) {
              final deepLink = message.data['deep_link'];
              final params = message.data['params'];
              print('deeplink------$deepLink');
              // ⚠️ `params` байхгүй (null) үед `{'params': null}` нь Map<String, String>
              // төрөлд таарахгүй тул TypeError шидэж, навигаци огт хийгддэггүй байсан.
              Get.offAllNamed(deepLink, parameters: params != null ? {'params': '$params'} : null);
              Get.closeCurrentSnackbar();
            }
          },
          borderRadius: 18,
          margin: EdgeInsets.all(16),
          snackPosition: SnackPosition.TOP,
          duration: Duration(seconds: 4),
        );
      }
    });
    return null;
  }

  Future configFirebase(userId, BuildContext ctx) async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true, // Required to display a heads up notification
        badge: true,
        sound: true,
      );

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      String? token = await messaging.getToken();
      print("FCM Token: $token");
      _prefs = await SharedPreferences.getInstance();
      _prefs!.setString("pushToken", token!);
      final response = await _netUtil
          .getNotShowError('/api/device-register/$userId/$token');
      print('response ---- device register ----- $response');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }
  }

  Future<void> checkPermission() async {
    _prefs = await SharedPreferences.getInstance();
    String? userId = _prefs!.getString("userId");

    var response = await _netUtil.get('/check/notify/$userId');

    _prefs!.setBool("watch", response.chartdata['watchAccess']);
    _prefs!.setBool("hentai", response.chartdata['hentaiAccess']);
    _prefs!.setString("xp", response.chartdata['xp'].toString());
    _prefs!.setString("day", response.chartdata['day'].toString());

    if (response.chartdata['hasNotification'] == true) {
      _prefs!.setBool("hasNotification", true);
    } else {
      _prefs!.setBool("hasNotification", false);
    }
  }
}
