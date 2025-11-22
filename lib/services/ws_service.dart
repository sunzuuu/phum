// lib/services/ws_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/dose_data.dart';

class WsService {
  /// URL ตัวอย่าง: ws://10.255.39.195:81
  final String url;

  WebSocketChannel? _ch;
  StreamSubscription? _sub;

  // === สตรีมข้อมูล ===
  final _doseCtr = StreamController<DoseData>.broadcast();
  Stream<DoseData> get doseStream => _doseCtr.stream;

  final _ecCtr = StreamController<double>.broadcast(); // เผื่อ UI เดิมใช้อยู่
  Stream<double> get ecStream => _ecCtr.stream;

  WsService({required this.url});

  bool get isConnected => _ch != null;

  /// เรียกจาก Home: _ws.connect();
  void connect() {
    if (_ch != null) return; // กันเรียกซ้ำ
    _ch = WebSocketChannel.connect(Uri.parse(url));
    _sub = _ch!.stream.listen(_onMessage, onDone: _onDone, onError: _onError);
  }

  void _onMessage(dynamic data) {
    // 1) กรณี legacy "EC:123.45"
    if (data is String && data.startsWith("EC:")) {
      final v = double.tryParse(data.substring(3).trim());
      if (v != null) _ecCtr.add(v);
      return;
    }

    // 2) กรณี JSON
    try {
      final Map<String, dynamic> msg = jsonDecode(data as String);
      final type = (msg['type'] ?? '').toString();

      if (type == 'dose_update') {
        final d = DoseData.fromJson(msg);
        _doseCtr.add(d);
      }
      // อย่างอื่น เช่น ack/pong ไม่ต้องทำอะไร
    } catch (_) {
      // เงียบไว้ ไม่ให้กระทบสตรีมหลัก
    }
  }

  // === ส่งคำสั่งเดิม ๆ (ไม่แตะ) ===
  void sendText(String txt) => _ch?.sink.add(txt);

  void setConfig({double? volumeMl, double? roundStep, double? maxEach}) {
    if (_ch == null) return;
    final m = {
      'cmd': 'set',
      if (volumeMl != null) 'volume_ml': volumeMl,
      if (roundStep != null) 'round_step': roundStep,
      if (maxEach != null) 'max_each': maxEach,
    };
    _ch!.sink.add(jsonEncode(m));
  }

  void _onDone() {
    // ถ้าต้องการ auto-reconnect สามารถเพิ่ม logic ที่นี่ได้
  }

  void _onError(Object err) {
    // log ได้ตามต้องการ
  }

  /// เรียกจาก Home: _ws.close();
  void close() {
    try { _sub?.cancel(); } catch (_) {}
    try { _ch?.sink.close(); } catch (_) {}
    _sub = null;
    _ch = null;
  }

  void dispose() {
    close();
    try { _doseCtr.close(); } catch (_) {}
    try { _ecCtr.close(); } catch (_) {}
  }
}
