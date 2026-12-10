import 'package:flutter/services.dart';

/// Kotlin 侧提供的网关桥：启动/停止前台服务、查询状态。
class GatewayBridge {
  static const _ch = MethodChannel('workbuddy/gateway');

  static Future<bool> start({
    int port = 8888,
    bool lan = false,
    String password = 'admin',
  }) async {
    final ok = await _ch.invokeMethod<bool>('start', {
      'port': port,
      'lan': lan,
      'password': password,
    });
    return ok == true;
  }

  static Future<void> stop() => _ch.invokeMethod<bool>('stop').then((_) {});

  static Future<Map<String, dynamic>> status() async {
    final m = await _ch.invokeMapMethod<String, dynamic>('status');
    return m ?? const {};
  }
}
