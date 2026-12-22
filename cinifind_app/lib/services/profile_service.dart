import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';
import 'supabase_service.dart';

class ProfileService {
  /// Returns the caller's own profile row, or null if they haven't
  /// finished profile setup yet.
  static Future<Profile?> getMyProfile(String userId) async {
    final data = await supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return Profile.fromMap(data);
  }

  static Future<void> createProfile(Profile profile) async {
    await supabase.from('profiles').insert(profile.toInsertMap());
  }

  static Future<void> updateProfile(Profile profile) async {
    await supabase
        .from('profiles')
        .update(profile.toInsertMap())
        .eq('id', profile.id);
  }

  /// Directory search. All filters are optional — pass null/empty to
  /// skip. `excludeUserId` leaves the current user's own profile out
  /// of their own search results, since you can't book yourself.
  static Future<List<Profile>> searchDirectory({
    TalentRole? role,
    String? city,
    String? query,
    String? excludeUserId,
  }) async {
    var builder = supabase.from('profiles').select();

    if (role != null) {
      builder = builder.eq('role', role.name);
    }
    if (city != null && city.trim().isNotEmpty) {
      builder = builder.eq('city', city.trim());
    }
    if (query != null && query.trim().isNotEmpty) {
      builder = builder.ilike('full_name', '%${query.trim()}%');
    }
    if (excludeUserId != null) {
      builder = builder.neq('id', excludeUserId);
    }

    final data = await builder.order('created_at', ascending: false);
    return (data as List<dynamic>)
        .map((row) => Profile.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  static Future<Profile?> getProfileById(String id) async {
    final data =
        await supabase.from('profiles').select().eq('id', id).maybeSingle();
    if (data == null) return null;
    return Profile.fromMap(data);
  }

  /// Updates only the "Portfolio" fields (locality, skills, portfolio
  /// link, photos) — kept separate from the main profile update so
  /// the Portfolio screen doesn't need to resend name/age/role/etc.
  static Future<void> updatePortfolio({
    required String userId,
    required String locality,
    required List<String> skillTags,
    String? portfolioUrl,
    String? videoUrl,
    required List<String> photoUrls,
  }) async {
    await supabase.from('profiles').update({
      'locality': locality,
      'skill_tags': skillTags,
      'portfolio_url': portfolioUrl,
      'video_url': videoUrl,
      'photo_urls': photoUrls,
    }).eq('id', userId);
  }

  /// Uploads a photo to the `portfolio-photos` storage bucket under
  /// the user's own folder, and returns its public URL. Requires the
  /// bucket + storage policies from the migration SQL to already
  /// exist — see the setup steps.
  static Future<String> uploadPortfolioPhoto({
    required String userId,
    required File file,
  }) async {
    final fileExt = file.path.split('.').last;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final path = '$userId/$fileName';

    await supabase.storage.from('portfolio-photos').upload(
          path,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    return supabase.storage.from('portfolio-photos').getPublicUrl(path);
  }

  /// Uploads a video to the `portfolio-videos` storage bucket under
  /// the user's own folder, and returns its public URL.
  static Future<String> uploadPortfolioVideo({
    required String userId,
    required File file,
  }) async {
    final fileExt = file.path.split('.').last;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
    final path = '$userId/$fileName';

    await supabase.storage.from('portfolio-videos').upload(
          path,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    return supabase.storage.from('portfolio-videos').getPublicUrl(path);
  }
}
