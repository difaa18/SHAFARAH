import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/auth_gateway.dart';
import 'main_shell.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashState();
}

class _SplashState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    Widget destination = const LoginScreen();
    try {
      final user = await AuthGateway.instance.repository.restore();
      if (user != null) destination = const MainShell();
    } catch (_) {
      await AuthGateway.instance.tokenStore.clear();
    }
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => destination));
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [C.green, C.sage],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned(top: -75, right: -50, child: _SplashOrb(size: 230)),
              Positioned(bottom: -100, left: -75, child: _SplashOrb(size: 290)),
              const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mosque_rounded, size: 68, color: C.sand),
                    SizedBox(height: 20),
                    Text(
                      'SHAFARAH',
                      style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 4),
                    ),
                    SizedBox(height: 8),
                    Text('Your Umrah Journey Companion', style: TextStyle(color: Color(0xFFDCE9E1), fontSize: 12)),
                    SizedBox(height: 42),
                    SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: C.sand, strokeWidth: 2)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _SplashOrb extends StatelessWidget {
  const _SplashOrb({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: .08)),
        ),
      );
}
