import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class PumpService {
  // === State สำหรับ UI เดิม ===
  final ValueNotifier<bool> running = ValueNotifier(false);
  final ValueNotifier<double> removedLiters = ValueNotifier(0);

  // อัตราการดูด (ลิตร/นาที)
  double litersPerMinute;

  // Timer สำหรับจำลองน้ำออก
  Timer? _tick;

  // === WebSocket สำหรับปั๊มจริง ===
  WebSocketChannel? _channel;
  StreamSubscription? _channelSub;

  // IP ของ ESP32 เช่น "192.168.1.50"
  final String espIp;

  PumpService({required this.espIp, this.litersPerMinute = 20});

  // -----------------------------------------------------------
  //  CONNECT to ESP32
  // -----------------------------------------------------------
  void connect() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse("ws://$espIp:81/"));

      _channelSub = _channel!.stream.listen((msg) {
        print("WS >> $msg");

        if (msg == "Pump:ON") {
          running.value = true;
        } else if (msg == "Pump:OFF") {
          running.value = false;
        }
      }, onError: (e) {
        print("WebSocket error: $e");
      }, onDone: () {
        print("WebSocket closed, reconnecting…");
        Future.delayed(const Duration(seconds: 2), connect);
      });
    } catch (e) {
      print("Connect error: $e");
      Future.delayed(const Duration(seconds: 2), connect);
    }
  }

  // -----------------------------------------------------------
  // START PUMP (ส่งไป ESP32)
  // -----------------------------------------------------------
  void start() {
    if (running.value) return;

    // ส่งคำสั่งไปปั๊มจริง
    _channel?.sink.add("ON");

    // อัปเดตสถานะ UI ทันที
    running.value = true;
    removedLiters.value = 0;

    // เริ่มจับเวลา
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      removedLiters.value += (litersPerMinute / 60.0);
    });
  }

  // -----------------------------------------------------------
  // STOP PUMP (ส่งไป ESP32)
  // -----------------------------------------------------------
  double stop() {
    if (!running.value) return 0;

    // ส่งคำสั่งไปปั๊มจริง
    _channel?.sink.add("OFF");

    // หยุดจำลองน้ำออก
    running.value = false;
    _tick?.cancel();
    _tick = null;

    return removedLiters.value;
  }

  // -----------------------------------------------------------
  // ปิด WebSocket
  // -----------------------------------------------------------
  void dispose() {
    _tick?.cancel();
    _channelSub?.cancel();
    _channel?.sink.close();
  }
}
