import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

enum AppViewMode { customer, seller }

class AppViewModeNotifier extends StateNotifier<AppViewMode> {
  AppViewModeNotifier() : super(AppViewMode.customer);

  void setMode(AppViewMode mode) {
    state = mode;
  }

  void toggleMode() {
    state = state == AppViewMode.customer ? AppViewMode.seller : AppViewMode.customer;
  }
}

final appViewModeProvider = StateNotifierProvider<AppViewModeNotifier, AppViewMode>((ref) {
  return AppViewModeNotifier();
});
