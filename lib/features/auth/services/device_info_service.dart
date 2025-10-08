import 'dart:developer';

import 'package:device_info_plus/device_info_plus.dart';

/// Handles device-specific information retrieval
class DeviceInfoService {
  final DeviceInfoPlugin _deviceInfo;

  DeviceInfoService(this._deviceInfo);

  Future<Map> getAndroidDeviceInfo() async {
    try {
      final info = await _deviceInfo.androidInfo;

      return {
        'fingerprint': info.fingerprint,
        'brand': info.board,
        'model': info.model,
        'osVersion': info.version.release,
        'abi': {
          'abiArc': info.supported64BitAbis.isEmpty ? '32' : '64',
          'supportedAbis': info.supportedAbis.toString(),
        }
      };
    } catch (e) {
      log(e.toString());
      rethrow;
    }
  }
}
