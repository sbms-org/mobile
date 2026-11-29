import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../api/loyalty_api.dart';
import '../models/loyalty_model.dart';
import '../utils/logger.dart';

class LoyaltyState {
  final LoyaltyPoints? points;
  final List<LoyaltyTransaction> transactions;
  final bool isLoadingPoints;
  final bool isLoadingTransactions;
  final bool isRedeeming;
  final String? error;
  final String? redeemError;

  const LoyaltyState({
    this.points,
    this.transactions = const [],
    this.isLoadingPoints = false,
    this.isLoadingTransactions = false,
    this.isRedeeming = false,
    this.error,
    this.redeemError,
  });

  LoyaltyState copyWith({
    LoyaltyPoints? points,
    List<LoyaltyTransaction>? transactions,
    bool? isLoadingPoints,
    bool? isLoadingTransactions,
    bool? isRedeeming,
    String? error,
    String? redeemError,
  }) {
    return LoyaltyState(
      points: points ?? this.points,
      transactions: transactions ?? this.transactions,
      isLoadingPoints: isLoadingPoints ?? this.isLoadingPoints,
      isLoadingTransactions:
          isLoadingTransactions ?? this.isLoadingTransactions,
      isRedeeming: isRedeeming ?? this.isRedeeming,
      error: error,
      redeemError: redeemError,
    );
  }
}

class LoyaltyNotifier extends StateNotifier<LoyaltyState> {
  final LoyaltyApi _api;
  final SupabaseClient _supabase;

  LoyaltyNotifier(this._api, this._supabase) : super(const LoyaltyState());

  String? get _userId => _supabase.auth.currentUser?.id;

  Future<void> loadPoints() async {
    final userId = _userId;
    if (userId == null) return;

    state = state.copyWith(isLoadingPoints: true, error: null);
    try {
      final data = await _api.getLoyaltyPoints(userId);
      state = state.copyWith(
        points: data != null ? LoyaltyPoints.fromJson(data) : null,
        isLoadingPoints: false,
      );
    } catch (e, st) {
      AppLogger.e('Error loading loyalty points', e, st);
      state = state.copyWith(
        isLoadingPoints: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadTransactions() async {
    final userId = _userId;
    if (userId == null) return;

    state = state.copyWith(isLoadingTransactions: true, error: null);
    try {
      final data = await _api.getLoyaltyTransactions(userId);
      state = state.copyWith(
        transactions:
            data.map((json) => LoyaltyTransaction.fromJson(json)).toList(),
        isLoadingTransactions: false,
      );
    } catch (e, st) {
      AppLogger.e('Error loading loyalty transactions', e, st);
      state = state.copyWith(
        isLoadingTransactions: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> redeemPoints(int points, String referenceId) async {
    final userId = _userId;
    if (userId == null) return false;

    state = state.copyWith(isRedeeming: true, redeemError: null);
    try {
      await _api.redeemPoints(userId, points, referenceId);
      await loadPoints();
      await loadTransactions();
      state = state.copyWith(isRedeeming: false);
      return true;
    } catch (e, st) {
      AppLogger.e('Error redeeming points', e, st);
      state = state.copyWith(
        isRedeeming: false,
        redeemError: e.toString(),
      );
      return false;
    }
  }
}

final loyaltyProvider =
    StateNotifierProvider<LoyaltyNotifier, LoyaltyState>((ref) {
  final api = ref.watch(loyaltyApiProvider);
  return LoyaltyNotifier(api, Supabase.instance.client);
});
