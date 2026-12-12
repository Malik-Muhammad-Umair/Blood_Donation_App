
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/acceptrequestmodel.dart';

class AcceptRequestService {
  final database =
  Supabase.instance.client.from('request_acceptances');

  // Accept Blood Request
  Future<void> acceptRequest(AcceptRequestModel request) async {
    try {
      await database.insert(request.toMap());
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Get My Donations
  Future<List<Map<String, dynamic>>> getMyDonations() async {
    try {
      final donorId =
          Supabase.instance.client.auth.currentUser!.id;

      final response = await database
          .select('*, request_blood(*)')
          .eq('donor_id', donorId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  // Cancel Donation
  Future<void> cancelDonation(String acceptanceId) async {
    try {
      final donorId =
          Supabase.instance.client.auth.currentUser!.id;

      await database
          .update({'status': 'Cancelled'})
          .eq('id', acceptanceId)
          .eq('donor_id', donorId);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
