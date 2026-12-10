
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/complete_profile.dart';

class CompleteProfileService {
  final database = Supabase.instance.client.from('profiles');

  // Create Profile
  Future<void> createProfile(CompleteProfileModel profile) async {
    await database.insert(profile.toMap());
  }

  // Fetch Profile
  Future<CompleteProfileModel?> getProfile(String userId) async {
    final response = await database
        .select()
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return CompleteProfileModel.fromMap(response);
  }
}
