import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;
  bool _hasError = false;
  bool _isNavigating = false; // Flag para evitar múltiplas chamadas

  @override
  void initState() {
    super.initState();
    _controller =
        VideoPlayerController.asset("assets/videos/splash_animation_green.mp4")
          ..initialize().then((_) {
            FlutterNativeSplash.remove();

            if (mounted) {
              setState(() {});
              _controller.play();
            }
          }).catchError((error) {
            debugPrint("Erro ao carregar vídeo: $error");
            if (mounted) {
              setState(() => _hasError = true);
              _goToNext();
            }
          });

    _controller.addListener(_videoListener);
  }

  void _videoListener() {
    // Verifica se o vídeo inicializou e se chegou ao fim
    if (_controller.value.isInitialized &&
        _controller.value.position >= _controller.value.duration) {
      _goToNext();
    }
  }

  void _goToNext() {
    if (_isNavigating || !mounted) return;

    _isNavigating = true;

    // Pequeno delay ou uso de Microtask garante que o ciclo de renderização atual termine
    Future.microtask(() {
      if (mounted) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        } else {
          Navigator.pushReplacementNamed(context, '/onboarding');
        }
      }
    });
  }

  @override
  void dispose() {
    // 1. Remove o listener primeiro
    _controller.removeListener(_videoListener);
    // 2. Para o vídeo para soltar o hardware (MediaCodec)
    _controller.pause();
    // 3. Destrói o controller
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF54CA69),
      body: Center(
        child: _hasError || !_controller.value.isInitialized
            ? Image.asset('assets/images/splashNoBg.png',
                width: 200) // Fallback
            : AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
      ),
    );
  }
}
