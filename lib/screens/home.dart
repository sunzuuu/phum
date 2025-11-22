// lib/screens/home.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/farm_config.dart';
import '../services/storage.dart';
import '../services/ec_service.dart';
import '../services/pump_service.dart';
import '../services/ws_service.dart';
import '../models/dose_data.dart';

// ==================== HOME SCREEN ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  static const double _immersionThreshold = 5;

  FarmConfig? cfg;
  late final ECService ec;
  late final PumpService pump;
  late final WsService _ws;

  DoseData? _dose;
  StreamSubscription<DoseData>? _doseSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    ec = ECService();
    ec.start();

    pump = PumpService(
      espIp: "10.255.39.195",
      litersPerMinute: 20,
    );
    pump.connect();

    _ws = WsService(url: 'ws://10.255.39.195:81');
    _ws.connect();

    _doseSub = _ws.doseStream.listen((d) {
      if (!mounted) return;
      setState(() => _dose = d);
    });

    _loadCfg();
  }

  Future<void> _loadCfg() async {
    cfg = await Storage.loadConfig();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    pump.dispose();
    ec.stop();
    ec.dispose();
    _doseSub?.cancel();
    _ws.close();
    super.dispose();
  }

  bool _isImmersed(double? v) => (v ?? 0) >= _immersionThreshold;
  double _shownEc(double? v) => _isImmersed(v) ? (v ?? 0) : 0;

  bool _isEcInRange(double? v) {
    if (!_isImmersed(v) || cfg == null) return true;
    final ecv = v!;
    return ecv >= cfg!.targetECMin && ecv <= cfg!.targetECMax;
  }

  Future<void> _onStartStop() async {
    if (!pump.running.value) {
      pump.start();
      setState(() {});
      return;
    }

    final removed = pump.stop();

    if (cfg != null) {
      cfg = cfg!.copyWith(
        waterLiters: (cfg!.waterLiters - removed).clamp(0, 1e12),
      );
      await Storage.saveConfig(cfg!);
    }

    final v = ec.ecInstant.value;
    if (_isImmersed(v)) {
      await Storage.addHistory(v!, cfg?.farmName ?? 'farm');
    }

    if (mounted) setState(() {});
  }

  Widget _ecRealtimeRow() {
    return ValueListenableBuilder<double?>(
      valueListenable: ec.ecInstant,
      builder: (_, ecValue, __) {
        final immersed = _isImmersed(ecValue);
        final shown = _shownEc(ecValue);
        final good = immersed ? _isEcInRange(ecValue) : true;

        return _StatRowFancy(
          label: 'EC',
          mainText: shown.toStringAsFixed(0),
          unit: 'µS/cm',
          good: good,
        );
      },
    );
  }

  // ==================== UI (Figma Background) ====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
      ),
      bottomNavigationBar: const _BottomNav(currentIndex: 1),

      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/figmabackground1.png'),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        child: SafeArea(
          child: ValueListenableBuilder<bool>(
            valueListenable: pump.running,
            builder: (_, running, __) {
              return Stack(
                children: [
                  // logo มุมบนขวา
                  Positioned(
                    right: 16,
                    top: 10,
                    child: Image.asset(
                      'assets/images/Rectangle 82.png',
                      width: 36,
                      height: 36,
                    ),
                  ),

                  ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    children: [
                      _TopBar(farmName: cfg?.farmName ?? 'เริ่มCLEARPHAM'),
                      const SizedBox(height: 8),

                      _StartAndMascot(
                        running: running,
                        onToggle: _onStartStop,
                        mascot: _mascot(),
                      ),
                      const SizedBox(height: 10),

                      // ===== Rectangle49 =====
                      Rectangle49(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // REALTIME CARD
                            Container(
                              padding:
                              const EdgeInsets.fromLTRB(14, 14, 14, 16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5FBF6),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(
                                        bottom: 8, left: 4),
                                    child: Text(
                                      'ข้อมูลREALTIME',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  _ecRealtimeRow(),
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),
                            const Padding(
                              padding: EdgeInsets.only(left: 6, bottom: 8),
                              child: Text(
                                'คำแนะนำ',
                                style: TextStyle(
                                  color: Color(0xFF608C75),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),

                            // ปุ๋ย A/B จาก ESP32
                            StreamBuilder<DoseData>(
                              stream: _ws.doseStream,
                              builder: (context, snap) {
                                final d = snap.data;
                                final double total = (d?.totalMl ?? 0.0);

                                final double fertA = total / 2.0;
                                final double fertB = total / 2.0;

                                return _RecommendPanelAB(
                                  fertA: fertA.toStringAsFixed(
                                      (fertA % 1 == 0) ? 0 : 1),
                                  fertB: fertB.toStringAsFixed(
                                      (fertB % 1 == 0) ? 0 : 1),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
Widget _mascot() {
  return Image.asset(
    'assets/images/mascotpham.png',  // ใส่ชื่อไฟล์การ์ตูนของคุณ
    height: 140,
    fit: BoxFit.contain,
    errorBuilder: (_, __, ___) => const SizedBox(height: 140),
  );
}

// ====================== UI CLASSES (Figma components) ======================

class _StopButton extends StatelessWidget {
  final VoidCallback onTap;
  const _StopButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Text(
          'STOP',
          style: TextStyle(
            color: Color(0xFFE74C3C),
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _EcRealtimeCard extends StatelessWidget {
  final ECService ec;
  const _EcRealtimeCard({required this.ec});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ValueListenableBuilder<double?>(
        valueListenable: ec.ecInstant,
        builder: (_, value, __) {
          final v = value ?? 0;
          return Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F7EE),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'EC',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1B6044),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Text(
                v.toStringAsFixed(0),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'µS/cm',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.emoji_emotions_rounded,
                color: Color(0xFF2DBE68),
                size: 28,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DoseABCard extends StatelessWidget {
  const _DoseABCard();
  @override
  Widget build(BuildContext context) => Container();
}

class _DoseCardSingle extends StatelessWidget {
  final String label;
  final String valueText;
  final String unit;

  const _DoseCardSingle({
    required this.label,
    required this.valueText,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFFE8F7EE),
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF1B6044),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            valueText,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            unit,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterSuggestCard extends StatelessWidget {
  const _WaterSuggestCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFFE8F7EE),
            child: Text(
              'น้ำ',
              style: TextStyle(
                color: Color(0xFF1B6044),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 12),
          Text(
            '1.5',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(width: 6),
          Text(
            'L',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

Widget mascot() {
    return Image.asset('assets/images/mascotpham.png',
      height: 120,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => const SizedBox(height: 120),
    );
  }

  String _ecDisplayForceRange({
    required bool immersed,
    required double? targetMin,
    required double? targetMax,
    required double fallback,
  }) {
    if (immersed && targetMin != null && targetMax != null) {
      return '${targetMin.toStringAsFixed(0)}-${targetMax.toStringAsFixed(0)}';
    }
    return fallback.toStringAsFixed(0);
  }


// ================== Top bar (i • ชิปชื่อฟาร์ม) ==================
class _TopBar extends StatelessWidget {
  final String farmName;
  const _TopBar({required this.farmName});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.info_outline, color: Colors.white),
          onPressed: () {},
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))
            ],
          ),
          child: Text(farmName, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        const Spacer(),
        // โลโก้จริงจะถูกวางแบบ Positioned ขวาบนใน Stack แล้ว
        const SizedBox(width: 36, height: 36),
      ],
    );
  }
}

// ================== START button + Mascot ==================
class _StartAndMascot extends StatelessWidget {
  final bool running;
  final VoidCallback onToggle;
  final Widget mascot;
  const _StartAndMascot({required this.running, required this.onToggle, required this.mascot});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ปุ่ม START ด้านซ้าย
          Align(
            alignment: Alignment.centerLeft,
            child: _StartButton(running: running, onToggle: onToggle),
          ),
          // มาสคอตด้านขวาซ้อนทับ
          Positioned(
            right: 10,
            bottom: -6,
            child: mascot,
          ),
        ],
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  final bool running;
  final VoidCallback onToggle;

  const _StartButton({
    required this.running,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: SizedBox(
        width: 150,
        height: 150,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ► ใส่ PNG วงกลม START/STOP
            Image.asset(
              running
                  ? 'assets/images/circle.png'
                  : 'assets/images/circle.png',
              width: 150,
              height: 150,
              fit: BoxFit.contain,
            ),

            // ► ข้อความซ้อนบน PNG (ถ้าไม่อยากมี จะให้ตัดออกได้)
            Text(
              running ? 'STOP' : 'START',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: running
                    ? const Color(0xFFE74C3C)
                    : const Color(0xFF0EA573),
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// ================== Realtime Stat Row ==================
class _StatRowFancy extends StatelessWidget {
  final String label;
  final String mainText;
  final String unit;
  final bool good;

  const _StatRowFancy({
    required this.label,
    required this.mainText,
    required this.unit,
    required this.good,
  });

  @override
  Widget build(BuildContext context) {
    final icon = good ? Icons.tag_faces_rounded : Icons.sentiment_dissatisfied_rounded;
    final iconColor = good ? const Color(0xFF2DBE68) : const Color(0xFFE74C3C);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x19000000), blurRadius: 10, offset: Offset(0, 4))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          // ชิปชื่อคอลัมน์
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F9FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE3E7EA)),
              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 4))],
            ),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),

          // ค่าหลัก
          Expanded(
            child: Row(
              children: [
                Text(mainText, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(width: 6),
                Text(unit, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),

          // เส้นคั่นแนวตั้ง + ไอคอนยิ้ม
          Container(width: 1, height: 24, color: const Color(0xFFE9EEF1)),
          const SizedBox(width: 10),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F7F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
        ],
      ),
    );
  }
}

// ============== Figma Rectangle49 (แทนพื้นหลังเขียวอ่อนเดิม) ==============
class Rectangle49 extends StatelessWidget {
  final Widget child;
  const Rectangle49({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 660,
      height: 600,

      decoration: BoxDecoration(
        image: const DecorationImage(
          image: AssetImage('assets/images/Rectangle 49.png'),
          fit: BoxFit.fill,   // ให้ภาพครอบเต็ม container
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,   // เอา element ทั้งหมดไปวางบนรูป
      ),
    );
  }
}


  Widget _smallCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String value,
        required String unit,
      }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF608C75)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF608C75), fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value, // แสดงค่า เช่น 2.4
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        unit, // mL
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black45),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }



  Widget _pill({required IconData icon, required String title, required String value, required String unit}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
          const SizedBox(width: 6),
          Text(unit, style: const TextStyle(color: Colors.grey)),
        ]),
      ]),
    );
  }


// ================== Bottom Nav (Custom) ==================
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false, // กันไม่ให้ไปชนด้านบน แต่ด้านล่างชิดขอบ
      child: SizedBox(
        height: 90, // 👈 ปรับความสูงได้
        width: double.infinity,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(30), // 👈 โค้งเฉพาะด้านบน
          ),
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/Rectangle 2.png'),
                fit: BoxFit.cover, // ใช้ PNG พื้นหลัง
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _navItem(
                  icon: Icons.person_outline,
                  label: 'โปรไฟล์',
                  selected: currentIndex == 0,
                  onTap: () =>
                      Navigator.pushReplacementNamed(context, '/profile'),
                ),
                _navItem(
                  icon: Icons.home_rounded,
                  label: 'หน้าแรก',
                  selected: currentIndex == 1,
                  onTap: () {},
                ),
                _navItem(
                  icon: Icons.layers_rounded,
                  label: 'วิธีใช้',
                  selected: currentIndex == 2,
                  onTap: () =>
                      Navigator.pushReplacementNamed(context, '/howto'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


  Widget _navItem({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final iconColor = selected ? Colors.white : Colors.white70;
    final textColor = selected ? Colors.white : Colors.white70;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 26, color: iconColor),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

// ================== แนะนำปุ๋ย A/B (แทนปุ๋ยรวม) ==================
class _RecommendPanelAB extends StatelessWidget {
  final String fertA; // mL
  final String fertB; // mL
  const _RecommendPanelAB({required this.fertA, required this.fertB});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5FBF6),
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8, left: 4),
            child: Text(
              'แนะนำเติมปุ๋ย',
              style: TextStyle(
                color: Color(0xFF608C75),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: _ABCard(label: 'A', value: fertA)),
              const SizedBox(width: 12),
              Expanded(child: _ABCard(label: 'B', value: fertB)),
            ],
          ),
        ],
      ),
    );
  }
}

// การ์ดแสดงค่า A หรือ B
class _ABCard extends StatelessWidget {
  final String label;
  final String value;
  const _ABCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          _ABBadge(text: label),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'mL',
            style: TextStyle(color: Color(0xFF8CA39A), fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// วงกลมตัวอักษร A / B
class _ABBadge extends StatelessWidget {
  final String text;
  const _ABBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFEFF7F0),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(color: Color(0xFF1B5E46), fontWeight: FontWeight.w800),
      ),
    );
  }
}

