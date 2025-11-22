// lib/screens/data.dart
import 'package:flutter/material.dart';
import '../models/history_entry.dart';
import './d1.dart';

class DataScreen extends StatelessWidget {
  const DataScreen({super.key});

  // TODO: ต่อจริงดึงจาก Storage/loadHistory แทน mock นี้
  List<HistoryEntry> get _mock => const [
    HistoryEntry(dateLabel: '1 กันยายน 2568',  ec: 990,  waterL: 1000, fertCc: 100),
    HistoryEntry(dateLabel: '4 กันยายน 2568',  ec: 1002, waterL: 1000, fertCc: 120),
    HistoryEntry(dateLabel: '8 กันยายน 2568',  ec: 980,  waterL: 800,  fertCc: 90),
    HistoryEntry(dateLabel: '12 กันยายน 2568', ec: 1010, waterL: 950,  fertCc: 110),
  ];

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
                      child: const Text(
                        'ข้อมูลย้อนหลัง',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Spacer(),
                    const Icon(Icons.eco_rounded, color: Colors.white, size: 28),
                  ],
                ),
              ),

              // List container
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
                    child: ListView.separated(
                      itemCount: _mock.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final e = _mock[i];
                        return _HistoryTile(
                          entry: e,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => D1Screen(entry: e)),
                            );
                          },
                        );
                      },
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
              case 3: break;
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

class _HistoryTile extends StatelessWidget {
  final HistoryEntry entry;
  final VoidCallback onTap;
  const _HistoryTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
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
                child: const Text('CLEARPHAM', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  entry.dateLabel,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
