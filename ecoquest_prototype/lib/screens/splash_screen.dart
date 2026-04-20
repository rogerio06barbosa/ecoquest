import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'onboarding_screen.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  void _navigateToNext() async {
    // 1. Espera o tempo que quiseres que a imagem de ecrã total apareça (ex: 2 seg)
    await Future.delayed(const Duration(seconds: 2));
    
    // 2. Remove a splash nativa (aquela quadrada/centralizada)
    FlutterNativeSplash.remove();

    // 3. Vai para o Onboarding
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF58ED62),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/splashBg.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}