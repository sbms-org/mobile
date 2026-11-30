// import 'package:servicebook/core/models/pharmacy.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

// import '../models/api_models.dart';
// import '../utils/logger.dart';

// class PublicUserApi {

//   static SupabaseClient get _supabase => Supabase.instance.client;

//   static Future<ApiResponse<List<Pharmacy>>> getPharmacies(
//   ) async {
//     try {
//       // Fetch Pharmacys where user is owner OR a member (accepted)

//       final ownedResponse = await _supabase
//           .from('pharmacies').select('*');

//       final List<Pharmacy> allPharmacys = [];

//       allPharmacys.addAll(
//         (ownedResponse as List).map((json) {
//           final data = Map<String, dynamic>.from(json);
//           return Pharmacy.fromJson(_mapDbToModel(data));
//         }),
//       );

//       return ApiResponse(
//         success: true,
//         data: allPharmacys,
//         message: 'Pharmacys fetched',
//       );
//     } catch (e) {
//       AppLogger.e('Get Pharmacys failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }

//   static Map<String, dynamic> _mapDbToModel(Map<String, dynamic> data) {
//     if (data.containsKey('logo_url')) data['logoUrl'] = data['logo_url'];
//     if (data.containsKey('color_hex')) data['colorHex'] = data['color_hex'];
//     if (data.containsKey('created_at')) data['createdAt'] = data['created_at'];
//     data['projectCount'] = data['projectCount'] ?? 0;
//     data['memberCount'] = data['memberCount'] ?? 1;
//     data['storageUsed'] = data['storageUsed'] ?? 0.0;
//     data['storageLimit'] = data['storageLimit'] ?? 100.0;
//     return data;
//   }

//   static Future<ApiResponse<Pharmacy>> createPharmacy(
//     String name,
//     String description, {
//     String? colorHex,
//   }) async {
//     try {
//       final userId = _supabase.auth.currentUser?.id;
//       if (userId == null) throw 'User not authenticated';

//       final response = await _supabase
//           .from('pharmacies')
//           .insert({
//             'name': name,
//             'description': description,
//             'user_id': userId,
//             'color_hex': colorHex ?? '#6366F1',
//           })
//           .select()
//           .single();

//       return ApiResponse(
//         success: true,
//         data: Pharmacy.fromJson(response),
//         message: 'Pharmacy created',
//       );
//     } catch (e) {
//       AppLogger.e('Create Pharmacy failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }

//   static Future<ApiResponse<Pharmacy>> updatePharmacy(
//     String id,
//     Map<String, dynamic> updates,
//   ) async {
//     try {
//       final response = await _supabase
//           .from('Pharmacys')
//           .update(updates)
//           .eq('id', id)
//           .select()
//           .single();

//       return ApiResponse(
//         success: true,
//         data: Pharmacy.fromJson(response),
//         message: 'Pharmacy updated',
//       );
//     } catch (e) {
//       AppLogger.e('Update Pharmacy failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }

//   static Future<ApiResponse<void>> deletePharmacy(String id) async {
//     try {
//       await _supabase.from('Pharmacys').delete().eq('id', id);
//       return ApiResponse(success: true, message: 'Pharmacy deleted');
//     } catch (e) {
//       AppLogger.e('Delete Pharmacy failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }

//   // Member Management for Pharmacy
//   static Future<ApiResponse<void>> inviteMemberToPharmacy(
//     String pharmacyId,
//     String email, {
//     String role = 'member',
//   }) async {
//     try {
//       // 1. Check if profile exists for this email
//       final profileResponse = await _supabase
//           .from('profiles')
//           .select('id')
//           .eq('email', email)
//           .maybeSingle();

//       String? invitedUserId = profileResponse?['id'];

//       // 2. Create membership record
//       await _supabase.from('Pharmacy_members').insert({
//         'Pharmacy_id': pharmacyId,
//         'email': email,
//         'user_id': invitedUserId,
//         'role': role,
//         'status': 'pending',
//       });

//       return ApiResponse(success: true, message: 'Invite sent');
//     } catch (e) {
//       AppLogger.e('Invite member failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }

//   static Future<ApiResponse<List<Map<String, dynamic>>>>
//   getPharmacyInvitations() async {
//     try {
//       final user = _supabase.auth.currentUser;
//       if (user == null) throw 'Not authenticated';

//       final response = await _supabase
//           .from('pharmacy_members')
//           .select('*, pharmacies(name, description, color_hex)')
//           .or('email.eq."${user.email}",user_id.eq."${user.id}"')
//           .eq('status', 'pending');

//       return ApiResponse(
//         success: true,
//         data: List<Map<String, dynamic>>.from(response),
//         message: 'fetched Pharmacy invitations'
//       );
//     } catch (e) {
//       AppLogger.e('Get invitations failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }

//   static Future<ApiResponse<void>> respondToInvitation(
//     String invitationId,
//     bool accept,
//   ) async {
//     try {
//       final user = _supabase.auth.currentUser;
//       if (user == null) throw 'Not authenticated';

//       if (accept) {
//         await _supabase
//             .from('pharmacy_members')
//             .update({
//               'status': 'accepted',
//               'user_id': user.id,
//               'email': user.email, // Ensure email match
//             })
//             .eq('id', invitationId);
//       } else {
//         await _supabase
//             .from('pharmacy_members')
//             .delete()
//             .eq('id', invitationId);
//       }
//       return ApiResponse(
//         success: true,
//         message: accept ? 'Joined Pharmacy' : 'Invitation declined',
//       );
//     } catch (e) {
//       AppLogger.e('Respond to invitation failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }

//   static Future<ApiResponse<List<Map<String, dynamic>>>> getPharmacyMembers(
//     String pharmacyId,
//   ) async {
//     try {
//       final response = await _supabase
//           .from('Pharmacy_members')
//           .select('*, profiles(name, email)')
//           .eq('Pharmacy_id', pharmacyId);

//       return ApiResponse(
//         success: true,
//         data: List<Map<String, dynamic>>.from(response),
//         message: 'Pharmacy members fetched',
//       );
//     } catch (e) {
//       AppLogger.e('Get Pharmacy members failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }

//   static Future<ApiResponse<void>> removeMemberFromPharmacy(
//     String pharmacyId,
//     String memberId,
//   ) async {
//     try {
//       await _supabase
//           .from('Pharmacy_members')
//           .delete()
//           .eq('Pharmacy_id', pharmacyId)
//           .eq('id', memberId);
//       return ApiResponse(success: true, message: 'Member removed');
//     } catch (e) {
//       AppLogger.e('Remove member failed', e);
//       return ApiResponse(success: false, message: e.toString());
//     }
//   }
// }
