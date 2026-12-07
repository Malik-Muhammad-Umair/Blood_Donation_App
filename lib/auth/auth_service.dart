import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  // Sign Up
  Future<void> signUp(String name, String email, String password) async {
    await supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'name': name,
      },
    );
  }

  // Sign In
  Future<void> signIn(String email, String password) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign Out
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  // Get User Email
  String? getUserEmail() {
    return supabase.auth.currentUser?.email;
  }
}