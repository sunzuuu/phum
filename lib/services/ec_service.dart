// lib/services/ec_service.dart
import 'dart:async';
import 'dart:io' show WebSocket;
import 'package:flutter/foundation.dart';

/// บริการอ่านค่า EC แบบอัตโนมัติ (เชื่อม ESP32 ผ่าน WebSocket)
/// UI เดิมไม่ต้องเปลี่ยน เพราะยังใช้ ec.ecInstant เหมือนเดิม
class ECService {
  /// ค่า EC ล่าสุด (µS/cm). โชว์ 0 เมื่อยังไม่จุ่ม/ยังไม่เชื่อม
  final ValueNotifier<double?> ecInstant = ValueNotifier<double?>(0);

  // ---------- ตั้งค่า ESP32 ----------
  // ใส่ IP ของ ESP32 (ดูจาก Serial Monitor) หรือใช้ mDNS เช่น "esp32-ec.local"
  static const String _host = '10.255.39.195'; // <-- เปลี่ยนให้ตรงของคุณ
  static const int _port = 81;

  WebSocket? _ws;
  StreamSubscription? _realSub;
  Timer? _reconnectTimer;
  bool _manuallyStopped = false;

  // ======= Public API (เหมือนเดิม) =======

  /// เริ่มอ่านค่าแบบสตรีม (เรียกใน initState และตอน resume อยู่แล้ว)
  Future<void> start() async {
    if (_ws != null) return; // เชื่อมอยู่แล้ว
    _manuallyStopped = false;
    await _connect();
  }

  /// หยุดอ่านค่าอัตโนมัติ (เรียกตอน paused/dispose อยู่แล้ว)
  void stop() {
    _manuallyStopped = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;

    _realSub?.cancel();
    _realSub = null;

    try { _ws?.close(); } catch (_) {}
    _ws = null;
  }

  /// ปล่อยทรัพยากร
  void dispose() => stop();

  /// เคลียร์ค่า — = 0 (ไม่จุ่ม/ไม่อ่าน)
  void clear() => ecInstant.value = 0;

  /// ใช้ push ค่าเองได้ หากคุณอ่านจากช่องทางอื่น
  void pushExternal(double? value) => ecInstant.value = value ?? 0;

  // ======= Internal =======

  Future<void> _connect() async {
    try {
      final uri = Uri(scheme: 'ws', host: _host, port: _port);
      final ws = await WebSocket.connect(uri.toString());
      ws.pingInterval = const Duration(seconds: 20);

      _ws = ws;

      _realSub = ws.listen(
            (msg) {
          if (msg is String && msg.startsWith('EC:')) {
            final v = double.tryParse(msg.substring(3).trim());
            // ถ้า parse ไม่ได้ -> 0
            ecInstant.value = (v ?? 0);
          }
        },
        onError: (e, st) {
          _scheduleReconnect();
        },
        onDone: () {
          _scheduleReconnect();
        },
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_manuallyStopped) return;

    _realSub?.cancel();
    _realSub = null;

    _ws = null;
    _reconnectTimer?.cancel();

    // ลองใหม่ใน 2 วินาที (ถ้าหลุด)
    _reconnectTimer = Timer(const Duration(seconds: 2), () async {
      await _connect();
    });
  }
}
