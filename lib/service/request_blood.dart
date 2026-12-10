
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/request_blood.dart';

class RequestBloodService {

  final database = Supabase.instance.client.from('request_blood');

  // Create Request
  Future<void> createRequest(RequestBloodModel requestblood) async {
    await database.insert(requestblood.toMap());
  }

  // Get All Pending Requests
  Future<List<RequestBloodModel>> getPendingRequests() async {

    final response = await database
        .select()
        .eq('status', 'Pending')
        .order('created_at', ascending: false);

    return response.map((request) {
      return RequestBloodModel.fromMap(request);
    }).toList();
  }

}
