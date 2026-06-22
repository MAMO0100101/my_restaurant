import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

import 'api_env.dart';

enum ApiDeviceType {
  web,
  androidEmulator,
  androidPhysical,
  iosSimulator,
  iosPhysical,
  desktop,
}

class ApiConfig {
  ApiConfig._();

  static String? _host;
  static bool _initialized = false;
  static ApiDeviceType _deviceType = ApiDeviceType.desktop;

  /// Override at build/run time:
  /// flutter run --dart-define=API_HOST=192.168.1.10
  static const String customHost = String.fromEnvironment('API_HOST', defaultValue: '');

  /// flutter run --dart-define=API_PORT=3001
  static const int port = int.fromEnvironment('API_PORT', defaultValue: kDefaultApiPort);

  static bool get isInitialized => _initialized;
  static ApiDeviceType get deviceType => _deviceType;

  static String get host => _host ?? 'not-initialized';

  static String get baseUrl {
    final scheme = kUseHttps ? 'https' : 'http';
    final String hostPart;
    if (port == 443 && kUseHttps) {
      hostPart = '$scheme://$_host';
    } else if (port == 80 && !kUseHttps) {
      hostPart = '$scheme://$_host';
    } else {
      hostPart = '$scheme://$_host:$port';
    }
    if (kApiBasePath.isEmpty) return hostPart;
    return '$hostPart$kApiBasePath';
  }

  /// Call once before runApp — detects emulator vs real device.
  static Future<void> init() async {
    if (_initialized) return;

    if (customHost.isNotEmpty) {
      _host = customHost;
      _deviceType = ApiDeviceType.desktop;
      _initialized = true;
      _log();
      return;
    }

    if (kIsWeb) {
      _host = kDefaultLanHost;
      _deviceType = ApiDeviceType.web;
      _initialized = true;
      _log();
      return;
    }

    final deviceInfo = DeviceInfoPlugin();

    // Release builds always talk to the live production API.
    if (kReleaseMode) {
      _host = kDefaultLanHost;
      if (Platform.isAndroid) {
        final info = await deviceInfo.androidInfo;
        _deviceType = info.isPhysicalDevice
            ? ApiDeviceType.androidPhysical
            : ApiDeviceType.androidEmulator;
      } else if (Platform.isIOS) {
        final info = await deviceInfo.iosInfo;
        _deviceType = info.isPhysicalDevice
            ? ApiDeviceType.iosPhysical
            : ApiDeviceType.iosSimulator;
      } else {
        _deviceType = ApiDeviceType.desktop;
      }
      _initialized = true;
      _log();
      return;
    }

    if (Platform.isAndroid) {
      final info = await deviceInfo.androidInfo;
      if (info.isPhysicalDevice) {
        _host = kDefaultLanHost;
        _deviceType = ApiDeviceType.androidPhysical;
      } else {
        _host = '10.0.2.2';
        _deviceType = ApiDeviceType.androidEmulator;
      }
    } else if (Platform.isIOS) {
      final info = await deviceInfo.iosInfo;
      if (info.isPhysicalDevice) {
        _host = kDefaultLanHost;
        _deviceType = ApiDeviceType.iosPhysical;
      } else {
        _host = 'localhost';
        _deviceType = ApiDeviceType.iosSimulator;
      }
    } else {
      _host = 'localhost';
      _deviceType = ApiDeviceType.desktop;
    }

    _initialized = true;
    _log();
  }

  static void _log() {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[ApiConfig] device=$_deviceType → $baseUrl');
    }
  }

  static String deviceLabel() {
    switch (_deviceType) {
      case ApiDeviceType.web:
        return 'Web';
      case ApiDeviceType.androidEmulator:
        return 'Android Emulator';
      case ApiDeviceType.androidPhysical:
        return 'Android Phone';
      case ApiDeviceType.iosSimulator:
        return 'iOS Simulator';
      case ApiDeviceType.iosPhysical:
        return 'iPhone';
      case ApiDeviceType.desktop:
        return 'Desktop';
    }
  }

  static String resolveImageUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    if (path.startsWith('/')) {
      return '$baseUrl$path';
    }
    return path;
  }
}
