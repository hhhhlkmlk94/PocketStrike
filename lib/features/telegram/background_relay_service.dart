import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

const String kTelegramBackgroundChannelId = 'telegram_relay_channel';
const int kTelegramNotificationId = 888;

/// Configures and registers the 24/7 background foreground service for Android.
Future<void> initializeBackgroundRelayService() async {
  final service = FlutterBackgroundService();

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    kTelegramBackgroundChannelId,
    'PocketStrike 24/7 后台中继',
    description: '在后台保持 PocketStrike AI 智能体与 Telegram 的连接',
    importance: Importance.low,
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onBackgroundServiceStart,
      autoStart: false,
      isForegroundMode: true,
      notificationChannelId: kTelegramBackgroundChannelId,
      initialNotificationTitle: '⚡ PocketStrike 智能体在线',
      initialNotificationContent: '24/7 Telegram AI 中继已启用',
      foregroundServiceNotificationId: kTelegramNotificationId,
      foregroundServiceTypes: [
        AndroidForegroundType.dataSync,
        AndroidForegroundType.specialUse,
      ],
    ),
    iosConfiguration: IosConfiguration(
      autoStart: false,
      onForeground: onBackgroundServiceStart,
    ),
  );
}

@pragma('vm:entry-point')
void onBackgroundServiceStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  WidgetsFlutterBinding.ensureInitialized();

  service.on('stopService').listen((event) {
    service.stopSelf();
  });

  // Keep background process alive and update status periodically
  Timer.periodic(const Duration(seconds: 30), (timer) async {
    if (service is AndroidServiceInstance) {
      if (await service.isForegroundService()) {
        final now = DateTime.now();
        final timeStr =
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
        service.setForegroundNotificationInfo(
          title: '⚡ PocketStrike AI 智能体',
          content: '24/7 Telegram 中继运行中 • 上次心跳 $timeStr',
        );
      }
    }
  });
}
