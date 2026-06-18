import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'core/state/app_state.dart';
import 'core/state/app_state_provider.dart';
import 'navigation/app_navigation_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI overlay style for a clean status bar.
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final appState = AppState();

  runApp(
    AppStateProvider(
      notifier: appState,
      child: const MadhurisKitchenApp(),
    ),
  );
}

/// Root application widget.
class MadhurisKitchenApp extends StatelessWidget {
  const MadhurisKitchenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Madhuri's Kitchen",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AppNavigationShell(),
    );
  }
}
