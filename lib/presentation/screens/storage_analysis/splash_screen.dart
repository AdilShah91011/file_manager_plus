import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../permission/permission_gate_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 800),
          pageBuilder: (_, __, ___) => const PermissionGateScreen(),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 1. Icon Animation: Rotate, Scale, and Pulse
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Colors.blue.withOpacity(0.2),
                      blurRadius: 40,
                      spreadRadius: 10)
                ],
              ),
              child: const Icon(Icons.folder_shared,
                  size: 100, color: Colors.blueAccent),
            )
                .animate(
                    onPlay: (controller) => controller.repeat(reverse: true))
                .scale(
                    begin: Offset(0.9, 0.9),
                    end: Offset(1.1, 1.1),
                    duration: 1500.ms,
                    curve: Curves.easeInOut)
                .then()
                .rotate(duration: 2000.ms, curve: Curves.easeInOutBack),

            const SizedBox(height: 40),

            // 2. Text Animation: Slide, Fade and Blur
            const Text("File Manager +",
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87))
                .animate()
                .fadeIn(duration: 1000.ms)
                .slideY(begin: 0.5, end: 0, curve: Curves.easeOutCubic)
                .blurXY(begin: 10, end: 0, duration: 800.ms),

            // 3. Subtitle: Delayed reveal
            const Text("Your files, managed perfectly",
                    style: TextStyle(fontSize: 16, color: Colors.grey))
                .animate()
                .fadeIn(delay: 800.ms, duration: 1000.ms)
                .moveY(begin: 10, end: 0),

            const SizedBox(height: 60),

            // 4. Loading Indicator: Floating/Expanding
            const CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.blueAccent)
                .animate()
                .fadeIn(delay: 1500.ms)
                .scale(delay: 1500.ms, duration: 500.ms),
          ],
        ),
      ),
    );
  }
}
