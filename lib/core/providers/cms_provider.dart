import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/cms_api.dart';
import '../models/cms_model.dart';

final bannersProvider = FutureProvider<List<Banner>>((ref) async {
  final cmsApi = ref.watch(cmsApiProvider);
  final data = await cmsApi.fetchBanners(position: 'home_main');
  return data.map((e) => Banner.fromJson(e)).toList();
});

final staticPageProvider = FutureProvider.family<StaticPage?, String>((ref, slug) async {
  final cmsApi = ref.watch(cmsApiProvider);
  final data = await cmsApi.fetchPageBySlug(slug);
  if (data == null) return null;
  return StaticPage.fromJson(data);
});

final settingByKeyProvider = FutureProvider.family<String?, String>((ref, key) async {
  final cmsApi = ref.watch(cmsApiProvider);
  final data = await cmsApi.fetchSettingByKey(key);
  return data?['value'] as String?;
});
