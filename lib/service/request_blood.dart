
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/request_blood.dart';

class RequestBloodService {
  final database = Supabase.instance.client.from('request_blood');

  Future<void> createRequest(RequestBloodModel requestblood) async {
    try {
      await database.insert(requestblood.toMap());
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<List<RequestBloodModel>> getPendingRequests() async {
    try {
      final response = await database
          .select()
          .eq('status', 'Pending')
          .order('created_at', ascending: false);

      return response.map<RequestBloodModel>((request) {
        return RequestBloodModel.fromMap(request);
      }).toList();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Get Logged In User Requests
  Future<List<Map<String, dynamic>>> getMyRequests() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;

      final response = await database
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Update My Request Status
  Future<void> updateRequestStatus(
      String requestId, String status) async {
    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;

      await database
          .update({'status': status})
          .eq('id', requestId)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
