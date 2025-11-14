import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:universal_platform/universal_platform.dart'; // Import ini untuk akses ke Window

class KioskModeHandler {
  // --- Platform Channel untuk Kiosk Mode (Android Native) ---
  static const MethodChannel _channel = MethodChannel(
    'com.exambro.app/kiosk_mode',
  );
  // Definisi Event Channel untuk iOS
  static const EventChannel _eventChannel = EventChannel(
    'com.exambro.app/screen_recording_status',
  );

  static Future<void> startKioskMode() async {
    try {
      await _channel.invokeMethod('startLockTask');
      debugPrint('Kiosk Mode (Lock Task) STARTED');
    } on PlatformException catch (e) {
      debugPrint("Gagal memulai Kiosk Mode: ${e.message}");
    }
  }

  static Future<void> stopKioskMode() async {
    try {
      await _channel.invokeMethod('stopLockTask');
      debugPrint('Kiosk Mode (Lock Task) STOPPED');
    } on PlatformException catch (e) {
      debugPrint("Gagal menghentikan Kiosk Mode: ${e.message}");
    }
  }

  // --- Fungsi untuk Blokir Screenshot (FLAG_SECURE) ---

  // Mengaktifkan blokir screenshot (hanya berfungsi di Android)
  static Future<void> enableScreenSecurity() async {
    try {
      if (UniversalPlatform.isAndroid) {
        await _channel.invokeMethod('setScreenSecure');
        debugPrint('Screen Security ENABLED via Channel.');
      }
    } on PlatformException catch (e) {
      debugPrint('Gagal mengaktifkan Screen Security: ${e.message}');
    }
  }

  // Menonaktifkan blokir screenshot
  static Future<void> disableScreenSecurity() async {
    try {
      if (UniversalPlatform.isAndroid) {
        await _channel.invokeMethod('clearScreenSecure');
        debugPrint('Screen Security DISABLED via Channel.');
      }
    } on PlatformException catch (e) {
      debugPrint('Gagal menonaktifkan Screen Security: ${e.message}');
    }
  }

  static Stream<bool> get isScreenRecordingStream {
    if (UniversalPlatform.isIOS) {
      return _eventChannel.receiveBroadcastStream().cast<bool>();
    }
    return const Stream.empty();
  }
}
