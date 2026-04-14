import 'package:supabase_flutter/supabase_flutter.dart';
import 'user_profile.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<UserProfile?> getMyProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final response = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) return null;

    return UserProfile.fromMap(response);
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _client.from('profiles').upsert(profile.toMap());
  }

  Future<bool> hasProfile() async {
    final profile = await getMyProfile();
    return profile != null;
  }
}