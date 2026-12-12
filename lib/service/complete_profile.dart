import 'package:geocoding/geocoding.dart' as geo;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/complete_profile.dart';

class CompleteProfileService {
  final database = Supabase.instance.client.from('profiles');

  final geo.Geocoding geocoding = geo.Geocoding();

  // ---------------- EXISTING ----------------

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

  // ---------------- NEW ----------------

  // Update the info a user is allowed to change:
  // phone, location (+ coordinates) and last donation date.
  // Blood group, date of birth and email are NOT editable.
  Future<void> updateProfile({
    required String userId,
    required String phone,
    required String location,
    String? lastDonation, // 'yyyy-MM-dd' or null to clear
    bool locationChanged = false,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'phone': phone,
        'location': location,
        'last_donation': lastDonation,
      };

      // Only convert location to coordinates when it was changed
      if (locationChanged) {
        final locations = await geocoding.locationFromAddress(location);

        if (locations.isEmpty) {
          throw Exception('Location not found. Please enter a valid location.');
        }

        data['latitude'] = locations.first.latitude;
        data['longitude'] = locations.first.longitude;
      }

      await database.update(data).eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  // Update user name (stored in auth user metadata)
  Future<void> updateName(String name) async {
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(
          data: {
            'name': name,
            'full_name': name,
          },
        ),
      );
    } on AuthException catch (e) {
      throw Exception(e.message);
    }
  }

  // Get availability switch (defaults to true)
  Future<bool> getAvailability(String userId) async {
    final response = await database
        .select('is_available')
        .eq('user_id', userId)
        .maybeSingle();

    if (response == null) return true;

    return response['is_available'] != false;
  }

  // Update availability switch
  Future<void> setAvailability(String userId, bool value) async {
    try {
      await database.update({'is_available': value}).eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  // Statistics: donations I accepted (not cancelled) and requests I created
  Future<Map<String, int>> getStats(String userId) async {
    final client = Supabase.instance.client;

    final donations = await client
        .from('request_acceptances')
        .select('id')
        .eq('donor_id', userId)
        .neq('status', 'Cancelled');

    final requests = await client
        .from('request_blood')
        .select('id')
        .eq('user_id', userId);

    return {
      'donations': (donations as List).length,
      'requests': (requests as List).length,
    };
  }

  // Donation history (requests I accepted), newest first
  Future<List<Map<String, dynamic>>> getDonationHistory(
      String userId, {
        int limit = 10,
      }) async {
    final response = await Supabase.instance.client
        .from('request_acceptances')
        .select('*, request_blood(hospital, blood_group, units, required_date)')
        .eq('donor_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);

    return List<Map<String, dynamic>>.from(response);
  }
}