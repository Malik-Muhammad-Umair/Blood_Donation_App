
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

class DonorService {
  final supabase = Supabase.instance.client;

  // GET ALL DONORS
  Future<List<Map<String, dynamic>>> getDonors() async {
    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('User not logged in');
      }

      // GET CURRENT USER LOCATION
      final myProfile = await supabase
          .from('profiles')
          .select('latitude, longitude')
          .eq('user_id', user.id)
          .maybeSingle();

      if (myProfile == null ||
          myProfile['latitude'] == null ||
          myProfile['longitude'] == null) {
        throw Exception('Please complete your profile location first');
      }

      double myLatitude =
      double.parse(myProfile['latitude'].toString());

      double myLongitude =
      double.parse(myProfile['longitude'].toString());

      // GET OTHER DONORS
      final response = await supabase
          .from('profiles')
          .select(
        'user_id, blood_group, phone, location, latitude, longitude, last_donation',
      )
          .neq('user_id', user.id);

      List<Map<String, dynamic>> donors = [];

      for (var donor in response) {
        if (donor['latitude'] == null ||
            donor['longitude'] == null) {
          continue;
        }

        double donorLatitude =
        double.parse(donor['latitude'].toString());

        double donorLongitude =
        double.parse(donor['longitude'].toString());

        // CALCULATE DISTANCE
        double distance = calculateDistance(
          myLatitude,
          myLongitude,
          donorLatitude,
          donorLongitude,
        );

        // CHECK DONOR AVAILABILITY
        bool available = true;

        if (donor['last_donation'] != null) {
          DateTime lastDonation =
          DateTime.parse(donor['last_donation']);

          int days = DateTime.now()
              .difference(lastDonation)
              .inDays;

          available = days >= 90;
        }

        donors.add({
          ...donor,
          'distance': distance,
          'available': available,
        });
      }

      // SORT NEAREST DONORS FIRST
      donors.sort((a, b) {
        return (a['distance'] as double)
            .compareTo(b['distance'] as double);
      });

      return donors;
    } catch (e) {
      throw Exception('Unable to load donors: $e');
    }
  }

  // DISTANCE CALCULATION
  double calculateDistance(
      double lat1,
      double lon1,
      double lat2,
      double lon2,
      ) {
    const double earthRadius = 6371;

    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);

    double a =
        sin(dLat / 2) * sin(dLat / 2) +
            cos(_toRadians(lat1)) *
                cos(_toRadians(lat2)) *
                sin(dLon / 2) *
                sin(dLon / 2);

    double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _toRadians(double degree) {
    return degree * pi / 180;
  }
}
