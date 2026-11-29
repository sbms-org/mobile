import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';

final categoryApiProvider = Provider<CategoryApi>(
  (ref) => CategoryApi(Supabase.instance.client),
);

class CategoryApi {
  final SupabaseClient _supabase;

  CategoryApi(this._supabase);

  /// Fetch all categories as a flat list
  Future<List<Map<String, dynamic>>> fetchAllCategories() async {
    try {
      AppLogger.i('fetchAllCategories requested');
      final data = await _supabase
          .from('categories')
          .select('*')
          .order('sort_order', ascending: true);
      AppLogger.i('fetchAllCategories success: found ${data.length} categories');
      return List<Map<String, dynamic>>.from(data);
    } catch (e, st) {
      AppLogger.e('fetchAllCategories failed: $e', e, st);
      throw _handleError(e);
    }
  }

  /// Fetch category tree (root categories with their children)
  Future<List<Map<String, dynamic>>> fetchCategoryTree() async {
    try {
      AppLogger.i('fetchCategoryTree requested');
      final data = await _supabase
          .from('categories')
          .select('*, children:categories(*)');
      // Filter for root categories in memory if needed, or use a more complex join
      final roots = data.where((cat) => cat['parent_id'] == null).toList();
      AppLogger.i('fetchCategoryTree success: found ${roots.length} root categories');
      return List<Map<String, dynamic>>.from(roots);
    } catch (e, st) {
      AppLogger.e('fetchCategoryTree failed: $e', e, st);
      throw _handleError(e);
    }
  }

  /// Fetch variant templates for a category
  Future<Map<String, dynamic>?> fetchCategoryTemplate(String categoryName) async {
    try {
      AppLogger.i('fetchCategoryTemplate requested: categoryName=$categoryName');
      final data = await _supabase
          .from('category_templates')
          .select('*')
          .eq('category_name', categoryName)
          .maybeSingle();
      AppLogger.i('fetchCategoryTemplate success: ${data != null ? 'found' : 'not found'}');
      return data;
    } catch (e, st) {
      AppLogger.e('fetchCategoryTemplate failed for categoryName=$categoryName: $e', e, st);
      throw _handleError(e);
    }
  }

  String _handleError(Object e) {
    AppLogger.d('Handling CategoryApi error: $e');
    if (e is PostgrestException) {
      return e.message;
    }
    return e.toString();
  }
}
