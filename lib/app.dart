import 'package:flutter/material.dart';

import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'services/charging_telemetry_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';
import 'widgets/arc_reactor_charging_dialog.dart';

/// Root application widget with theme + onboarding routing.
class PrivateAgentApp extends StatefulWidget {
  const PrivateAgentApp({super.key});

  /// Global key for overlay dialogs and system-level screen pushes.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  State<PrivateAgentApp> createState() => _PrivateAgentAppState();
}

class _PrivateAgentAppState extends State<PrivateAgentApp> {
  final _settings = SettingsService.instance;
  bool _chargingHudModalOpen = false;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettingsChanged);
    ChargingTelemetryService.instance.showCinematicHud
        .addListener(_onChargingHudTriggered);
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    ChargingTelemetryService.instance.showCinematicHud
        .removeListener(_onChargingHudTriggered);
    _settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onChargingHudTriggered() {
    if (ChargingTelemetryService.instance.showCinematicHud.value &&
        !_chargingHudModalOpen) {
      ChargingTelemetryService.instance.showCinematicHud.value = false;
      final nav = PrivateAgentApp.navigatorKey.currentState;
      if (nav != null) {
        _chargingHudModalOpen = true;
        showDialog(
          context: nav.context,
          barrierColor: Colors.black.withValues(alpha: 0.7),
          builder: (_) => const ArcReactorChargingDialog(),
        ).whenComplete(() {
          _chargingHudModalOpen = false;
        });
      }
    }
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final Widget mainRoute = _settings.onboardingComplete
        ? const HomeScreen()
        : OnboardingScreen(onFinished: () => setState(() {}));

    return MaterialApp(
      navigatorKey: PrivateAgentApp.navigatorKey,
      title: 'Quantron',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _settings.themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        child: _showSplash ? const _OrsericSplashScreen() : mainRoute,
      ),
    );
  }
}

class _OrsericSplashScreen extends StatelessWidget {
  const _OrsericSplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: Image.asset(
          'assets/images/quantron/splash_orseric.jpg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
