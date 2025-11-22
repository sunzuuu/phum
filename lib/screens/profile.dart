// lib/screens/profile.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/farm_config.dart';
import '../services/storage.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameCtrl = TextEditingController();
  final minEcCtrl = TextEditingController();
  final maxEcCtrl = TextEditingController();
  final waterCtrl = TextEditingController();
  final fertCtrl = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final cfg = await Storage.loadConfig();
    if (cfg != null) {
      nameCtrl.text = cfg.farmName;
      minEcCtrl.text = cfg.targetECMin.toStringAsFixed(0);
      maxEcCtrl.text = cfg.targetECMax.toStringAsFixed(0);
      waterCtrl.text = cfg.waterLiters.toStringAsFixed(0);
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    minEcCtrl.dispose();
    maxEcCtrl.dispose();
    waterCtrl.dispose();
    fertCtrl.dispose();
    super.dispose();
  }

  double? _parseDouble(String s) => double.tryParse(s.trim());

  String? _requiredNum(String? v) {
    if ((v ?? '').trim().isEmpty) return 'กรอกข้อมูล';
    if (double.tryParse(v!.trim()) == null) return 'ตัวเลขเท่านั้น';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final minEc = _parseDouble(minEcCtrl.text)!;
    final maxEc = _parseDouble(maxEcCtrl.text)!;
    final water = _parseDouble(waterCtrl.text) ?? 0;
    final fert = _parseDouble(fertCtrl.text) ?? 0;

    if (minEc >= maxEc) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ค่า EC ต่ำสุดต้องน้อยกว่าค่า EC สูงสุด')),
      );
      return;
    }

    final cfg = FarmConfig(
      farmName:
      nameCtrl.text.trim().isEmpty ? 'ฟาร์มของฉัน' : nameCtrl.text.trim(),
      targetECMin: minEc,
      targetECMax: maxEc,
      waterLiters: water,
      // ถ้าจะเก็บค่าปุ๋ยใน config ด้วย เพิ่ม field ใน FarmConfig แล้วใส่ fert ตรงนี้
    );

    await Storage.saveConfig(cfg);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('บันทึกเรียบร้อย')),
    );
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    const bgTop = Color(0xFF0B6848);
    const bgMid = Color(0xFF2FA271);
    const cardBg = Color(0xFFE5F6EC);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bgTop, bgMid],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 0,
        ),
        body: SafeArea(
          child: _loading
              ? const Center(
            child: CircularProgressIndicator(color: Colors.white),
          )
              : ListView(
            padding:
            const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              // หัวข้อซ้าย + ไอคอนขวา
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border:
                      Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Text(
                      'ข้อมูลของฟาร์ม',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.eco_rounded,
                      color: Colors.white, size: 28),
                ],
              ),
              const SizedBox(height: 12),

              // การ์ดฟอร์ม
              Container(
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(
                    16, 16, 16, 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const _SectionTitle('ค่าการนำไฟฟ้า (EC)'),
                      const SizedBox(height: 8),
                      _UnitField(
                        controller: minEcCtrl,
                        label: 'ค่า EC ต่ำสุด',
                        unit: 'µS/cm',
                        validator: _requiredNum,
                      ),
                      const SizedBox(height: 10),
                      _UnitField(
                        controller: maxEcCtrl,
                        label: 'ค่า EC สูงสุด',
                        unit: 'µS/cm',
                        validator: _requiredNum,
                      ),
                      const SizedBox(height: 18),
                      const _SectionTitle('ปริมาณน้ำ / ปุ๋ย'),
                      const SizedBox(height: 8),
                      _UnitField(
                        controller: waterCtrl,
                        label: 'ระบุจำนวนปริมาณน้ำ',
                        unit: 'L',
                      ),
                      const SizedBox(height: 10),
                      _UnitField(
                        controller: fertCtrl,
                        label: 'ระบุปริมาณปุ๋ย',
                        unit: 'cc',
                      ),
                      const SizedBox(height: 18),
                      const _SectionTitle('ชื่อฟาร์ม'),
                      const SizedBox(height: 8),
                      _TextFieldPlain(
                        controller: nameCtrl,
                        hint: 'เช่น ฟาร์มคุณเอ',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.save_rounded),
                label: const Text('บันทึกข้อมูลฟาร์ม'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _save,
              ),
            ],
          ),
        ),

        // Bottom Navigation (ใช้ PNG icon + NavigationBar)
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: SizedBox(
            height: 72,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF46856C),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(
                          color:
                          Color.fromRGBO(91, 105, 95, 0.53),
                          offset: Offset(0, -1),
                          blurRadius: 7,
                        ),
                      ],
                    ),
                  ),
                ),
                NavigationBarTheme(
                  data: NavigationBarThemeData(
                    labelTextStyle:
                    MaterialStateProperty.resolveWith<TextStyle>(
                          (states) => TextStyle(
                        color: Colors.white.withOpacity(
                          states.contains(
                              MaterialState.selected)
                              ? 1.0
                              : 0.9,
                        ),
                        fontSize: 12,
                        fontWeight:
                        states.contains(
                            MaterialState.selected)
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    indicatorColor:
                    Colors.white.withOpacity(0.10),
                  ),
                  child: NavigationBar(
                    height: 72,
                    backgroundColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    selectedIndex: 0, // โปรไฟล์แท็บ
                    onDestinationSelected: (i) {
                      switch (i) {
                        case 0:
                          break; // อยู่หน้าปัจจุบัน
                        case 1:
                          Navigator.pushReplacementNamed(
                              context, '/home');
                          break;
                        case 2:
                          Navigator.pushReplacementNamed(
                              context, '/data');
                          break;
                      }
                    },
                    destinations: const [
                      NavigationDestination(
                          icon: Rectangle73Icon(),
                          label: 'ข้อมูล'),
                      NavigationDestination(
                          icon: UnionHomeIcon(),
                          label: 'หน้าแรก'),
                      NavigationDestination(
                          icon: Rectangle72Icon(),
                          label: 'ดาต้า'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// หัวข้อ section เล็ก ๆ
class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w700),
    );
  }
}

class _UnitField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String unit;
  final String? Function(String?)? validator;

  const _UnitField({
    required this.controller,
    required this.label,
    required this.unit,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border:
        Border.all(color: const Color(0xFFBFE8D2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              validator: validator,
              keyboardType:
              const TextInputType.numberWithOptions(
                  decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                    RegExp(r'[0-9.]'))
              ],
              decoration: InputDecoration(
                isDense: true,
                hintText: label,
                border: InputBorder.none,
                contentPadding:
                const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F9FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: const Color(0xFFE3E7EA)),
            ),
            child: Text(
              unit,
              style:
              const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _TextFieldPlain extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _TextFieldPlain({
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border:
        Border.all(color: const Color(0xFFBFE8D2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding:
      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 8, vertical: 10),
        ),
      ),
    );
  }
}

// ====== ไอคอน PNG พร้อม fallback ======
class Rectangle73Icon extends StatelessWidget {
  final double size;
  const Rectangle73Icon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/Rectangle73.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: Colors.white,
      colorBlendMode: BlendMode.srcIn,
      errorBuilder: (_, __, ___) => Icon(
        Icons.person_outline,
        color: Colors.white,
        size: size,
      ),
    );
  }
}

class UnionHomeIcon extends StatelessWidget {
  final double size;
  const UnionHomeIcon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/Union.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: Colors.white,
      colorBlendMode: BlendMode.srcIn,
      errorBuilder: (_, __, ___) => Icon(
        Icons.home_rounded,
        color: Colors.white,
        size: size,
      ),
    );
  }
}

class Rectangle72Icon extends StatelessWidget {
  final double size;
  const Rectangle72Icon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/Rectangle72.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      color: Colors.white,
      colorBlendMode: BlendMode.srcIn,
      errorBuilder: (_, __, ___) => Icon(
        Icons.layers_rounded,
        color: Colors.white,
        size: size,
      ),
    );
  }
}
