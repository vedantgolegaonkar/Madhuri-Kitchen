import 'package:flutter/material.dart';
import 'app_state.dart';

/// An InheritedNotifier that facilitates sharing [AppState] throughout the widget tree.
class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  /// Access the AppState from anywhere in the widget tree.
  static AppState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(provider != null, 'No AppStateProvider found in context');
    return provider!.notifier!;
  }
}
