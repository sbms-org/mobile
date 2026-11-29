import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/logger.dart';
import 'auth_provider.dart';

final bookmarkProvider = AsyncNotifierProvider<BookmarkNotifier, List<Map<String, dynamic>>>(
  BookmarkNotifier.new,
);

class BookmarkNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  final _supabase = Supabase.instance.client;

  @override
  Future<List<Map<String, dynamic>>> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return [];

    try {
      final response = await _supabase
          .from('bookmarks')
          .select('*, pharmacy:sellers!pharmacy_id(*, user:profiles!user_id(*))')
          .eq('user_id', user.id);

      final List<Map<String, dynamic>> bookmarks = [];
      for (var item in response) {
        if (item['pharmacy'] != null) {
          bookmarks.add(item['pharmacy']);
        }
      }

      return bookmarks;
    } catch (e) {
      AppLogger.e('Error fetching bookmarks: $e');
      return [];
    }
  }

  Future<void> toggleBookmark(Map<String, dynamic> pharmacy) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final currentBookmarks = state.value ?? [];
    final pharmacyId = pharmacy['id'];
    final isBookmarked = currentBookmarks.any((p) => p['id'] == pharmacyId);

    try {
      if (isBookmarked) {
        await _supabase
            .from('bookmarks')
            .delete()
            .eq('user_id', user.id)
            .eq('pharmacy_id', pharmacyId);

        state = AsyncData(currentBookmarks.where((p) => p['id'] != pharmacyId).toList());
        AppLogger.d('Removed ${pharmacy['store_name']} from bookmarks');
      } else {
        await _supabase.from('bookmarks').insert({
          'user_id': user.id,
          'pharmacy_id': pharmacyId,
        });

        state = AsyncData([...currentBookmarks, pharmacy]);
        AppLogger.d('Added ${pharmacy['store_name']} to bookmarks');
      }
    } catch (e) {
      AppLogger.e('Error toggling bookmark: $e');
    }
  }

  bool isBookmarked(String pharmacyId) {
    return state.value?.any((p) => p['id'] == pharmacyId) ?? false;
  }
}
