// lib/screens/howto.dart
import 'package:flutter/material.dart';

class HowToScreen extends StatelessWidget {
  const HowToScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const bgTop = Color(0xFF0B6848);
    const bgMid = Color(0xFF2FA271);
    const cardBg = Color(0xFFE5F6EC);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [bgTop, bgMid],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Text(
                        'วิธีการใช้งาน',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.eco_rounded, color: Colors.white, size: 28),
                  ],
                ),
              ),

              // Content card
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 6)),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: const [
                          BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 3)),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: ListView(
                        children: const [
                          _StepItem(no: 1, lines: ['กรอกข้อมูล']),
                          SizedBox(height: 10),
                          _StepItem(no: 2, lines: ['เช็คข้อมูลได้แบบ REALTIME พร้อมให้คำแนะนำ']),
                          SizedBox(height: 10),
                          _StepItem(
                            no: 3,
                            lines: ['กดปุ่ม “START” เพื่อเริ่ม CLEARPHAM', 'และกดปุ่ม “STOP” เพื่อหยุด'],
                          ),
                          SizedBox(height: 10),
                          _StepItem(no: 4, lines: ['มีการเก็บข้อมูลย้อนหลัง']),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        bottomNavigationBar: NavigationBar(
          selectedIndex: 2,
          onDestinationSelected: (i) {
            switch (i) {
              case 0: Navigator.pushReplacementNamed(context, '/home'); break;
              case 1: Navigator.pushReplacementNamed(context, '/profile'); break;
              case 2: break;
              case 3: Navigator.pushReplacementNamed(context, '/data'); break;
            }
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'หน้าแรก'),
            NavigationDestination(icon: Icon(Icons.person_outline), label: 'ข้อมูล'),
            NavigationDestination(icon: Icon(Icons.help_rounded), label: 'แนะนำ'),
            NavigationDestination(icon: Icon(Icons.layers_rounded), label: 'ย้อนหลัง'),
          ],
        ),
      ),
    );
  }
}

/// รายการขั้นตอนแบบ “เลขในวงกลม” + ข้อความ 1–2 บรรทัด (ไม่มีไอคอนท้ายแถว)
class _StepItem extends StatelessWidget {
  final int no;
  final List<String> lines;
  const _StepItem({required this.no, required this.lines});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // วงกลมหมายเลข
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFBFD8C8)),
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(color: Color(0x0F000000), blurRadius: 4, offset: Offset(0, 2)),
              ],
            ),
            alignment: Alignment.center,
            child: Text('$no', style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          // ข้อความ
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: lines
                  .map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(t, style: const TextStyle(fontSize: 14)),
              ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
