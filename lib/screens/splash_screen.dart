import 'package:flutter/material.dart';
import 'dart:async';
import 'createaccount_screen.dart';
import '../rides/mapscreen.dart';
import '../services/active_ride_manager.dart';
import '../services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _startupTimer;

  @override
  void initState() {
    super.initState();
    _scheduleStartupNavigation();
  }

  Future<void> _scheduleStartupNavigation() async {
    final bool launchedFromNotification =
        await ActiveRideManager.instance.wasLaunchedFromNotification();
    if (!mounted) return;

    if (launchedFromNotification) {
      await _navigateAfterSplash();
      return;
    }

    // Check login session after 4 seconds
    _startupTimer = Timer(const Duration(seconds: 4), _navigateAfterSplash);
  }

  Future<void> _navigateAfterSplash() async {
    if (!mounted) return;

    final bool loggedIn = await AuthService().isLoggedIn();

    if (!mounted) return;

    if (loggedIn) {
      await AuthService().fetchProfile().timeout(
        const Duration(seconds: 3),
        onTimeout: () => {'success': false},
      );
      if (!mounted) return;
      final Widget? activeRideScreen =
          await ActiveRideManager.instance.resolveScreenAfterAuth();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => activeRideScreen ?? const MappingScreen(),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  void dispose() {
    _startupTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
        backgroundColor: const Color(0xFFFFD329),

        body: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

              //  BIG ANIMATION GIF
              Expanded(
              flex: 18,
              child: Center(
                child: Image.asset(
                  'assets/animation3.gif',   // oUR GIF
                  width: width * 1.4,
                  fit: BoxFit.contain,
                ),
              ),
            ),
              ],
            ),
        ),
    );
  }
}
