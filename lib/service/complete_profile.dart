
import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/complete_profile.dart';


class CompleteProfileService {

  // Database -> profiles
  final database = Supabase.instance.client.from('profiles');

  // Create
  Future<void> createProfile(CompleteProfileModel profile) async {
    await database.insert(profile.toMap());
  }

}
