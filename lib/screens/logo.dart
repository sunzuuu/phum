import 'package:flutter/material.dart';
import '../services/storage.dart';

class LogoScreen extends StatefulWidget {
  const LogoScreen({super.key});

  @override
  State<LogoScreen> createState() => _LogoScreenState();
}

class _LogoScreenState extends State<LogoScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () async {
      final cfg = await Storage.loadConfig();
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        cfg == null ? '/profile' : '/home',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEFF7F0), Color(0xFF0EA573)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Image.asset('assets/images/logo.png.png',
            width: 160,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
