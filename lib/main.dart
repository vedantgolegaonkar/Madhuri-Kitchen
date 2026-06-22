import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'core/theme/app_theme.dart';
import 'core/state/app_state.dart';
import 'core/state/app_state_provider.dart';
import 'navigation/app_navigation_shell.dart';
import 'screens/auth_screen.dart';
import 'screens/onboarding_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/local_notification_service.dart';

Future<void> clearFirestoreDatabase() async {
  debugPrint("==== STARTING FIRESTORE WIPE ====");
  final firestore = FirebaseFirestore.instance;
  final collections = ['users', 'customers', 'events', 'invoices', 'notifications', 'profiles', 'quotations'];
  
  for (final collectionPath in collections) {
    try {
      final snapshot = await firestore.collection(collectionPath).get();
      for (final doc in snapshot.docs) {
        await doc.reference.delete();
      }
      debugPrint("Cleared collection: $collectionPath");
    } catch (e) {
      debugPrint("Failed to clear collection: $collectionPath, error: $e");
    }
  }
  debugPrint("==== FINISHED FIRESTORE WIPE ====");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await LocalNotificationService.initialize();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // WIPE DB
  await clearFirestoreDatabase();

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
    ProviderScope(
      child: AppStateProvider(
        notifier: appState,
        child: const MadhurisKitchenApp(),
      ),
    ),
  );
}

/// Root application widget.
class MadhurisKitchenApp extends StatelessWidget {
  const MadhurisKitchenApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    return MaterialApp(
      title: "Madhuri's Kitchen",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: appState.isAuthenticated 
          ? (appState.isOnboarded ? const AppNavigationShell() : const OnboardingScreen()) 
          : const AuthScreen(),
    );
  }
}
