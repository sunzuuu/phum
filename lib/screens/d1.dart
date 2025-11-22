// lib/screens/d1.dart
import 'package:flutter/material.dart';
import '../models/history_entry.dart';

class D1Screen extends StatelessWidget {
  final HistoryEntry entry;
  const D1Screen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    const bgTop = Color(0xFF0B6848);
    const bgMid = Color(0xFF2FA271);
    const cardBg = Color(0xFFE5F6EC);

    final ok = entry.ec >= 990 && entry.ec <= 1010; // ตัวอย่างสถานะ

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
              // Header: date chip
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Text(
                        entry.dateLabel,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.eco_rounded, color: Colors.white, size: 28),
                  ],
                ),
              ),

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
                    child: Column(
                      children: [
                        _StatRow(
                          label: 'EC',
                          value: entry.ec.toStringAsFixed(0),
                          unit: 'µS/cm',
                          trailing: Icon(
                            ok ? Icons.sentiment_satisfied_alt : Icons.sentiment_neutral,
                            color: ok ? Colors.green : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _StatRow(
                          label: 'น้ำ',
                          value: entry.waterL.toStringAsFixed(0),
                          unit: 'L',
                          trailing: const Icon(Icons.sentiment_satisfied_alt, color: Colors.green),
                        ),
                        const SizedBox(height: 10),
                        _StatRow(
                          label: 'ปุ๋ย',
                          value: entry.fertCc.toStringAsFixed(0),
                          unit: 'cc',
                          trailing: const Icon(Icons.sentiment_satisfied_alt, color: Colors.green),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        bottomNavigationBar: NavigationBar(
          selectedIndex: 3,
          onDestinationSelected: (i) {
            switch (i) {
              case 0: Navigator.pushReplacementNamed(context, '/home'); break;
              case 1: Navigator.pushReplacementNamed(context, '/profile'); break;
              case 2: Navigator.pushReplacementNamed(context, '/howto'); break;
              case 3: Navigator.pop(context); break;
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

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Widget trailing;
  const _StatRow({
    required this.label,
    required this.value,
    required this.unit,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 3))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F9FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE3E7EA)),
            ),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(unit, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
