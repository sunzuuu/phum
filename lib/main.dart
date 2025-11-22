import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'screens/logo.dart';
import 'screens/home.dart';
import 'screens/profile.dart';
import 'screens/howto.dart';
import 'screens/data.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // ซ่อน Status Bar + Navigation Bar (แถบขาวล่าง)
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [],
  );

  // รันแอป
  runApp(const ClearPhamApp());
}

class ClearPhamApp extends StatelessWidget {
  const ClearPhamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CLEAR PHAM',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA573),
        ),
      ),

      // หน้าแรกที่รันคือ Splash Screen
      home: const SplashScreen(),

      // Routes ต่าง ๆ
      routes: {
        '/logo': (_) => const LogoScreen(),
        '/home': (_) => const HomeScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/howto': (_) => const HowToScreen(),
        '/data': (_) => const DataScreen(),
      },
    );
  }
}
