import 'package:flutter/material.dart';
import '../../models/profile.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../bookings/booking_request_screen.dart';
import 'edit_portfolio_screen.dart';
import '../../widgets/video_preview_player.dart';

class ProfileDetailScreen extends StatefulWidget {
  final Profile profile;
  final List<Widget>? appBarActions;
  const ProfileDetailScreen({super.key, required this.profile, this.appBarActions});

  @override
  State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends State<ProfileDetailScreen> {
  late Profile _profile;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
  }

  Future<void> _editPortfolio() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => EditPortfolioScreen(profile: _profile)),
    );
    if (saved == true) {
      final refreshed = await ProfileService.getProfileById(_profile.id);
      if (refreshed != null && mounted) {
        setState(() => _profile = refreshed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final isOwnProfile = AuthService.currentUser?.id == profile.id;

    return Scaffold(
      appBar: AppBar(title: Text(profile.fullName), actions: widget.appBarActions),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.surfaceElevated,
                  child: Text(
                    profile.fullName.isNotEmpty
                        ? profile.fullName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                        color: AppColors.accent, fontSize: 32, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  profile.fullName,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              Center(
                child: Text(
                  profile.role.name.isEmpty ? '' : roleLabel(profile.role),
                  style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 20),
              _infoRow(Icons.location_on_outlined,
                  '${profile.locality.isEmpty ? '' : '${profile.locality}, '}${profile.city}'),
              _infoRow(Icons.person_outline, profile.gender.isEmpty ? 'Not specified' : profile.gender),
              _infoRow(Icons.work_history_outlined, '${profile.experienceYears} years experience'),
              _infoRow(Icons.star_rounded,
                  profile.completedBookings > 0
                      ? '${profile.avgRating.toStringAsFixed(1)} rating · ${profile.completedBookings} bookings completed'
                      : 'No completed bookings yet'),

              if (profile.videoUrl != null) ...[
                const SizedBox(height: 16),
                const Text('Reel', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                VideoPreviewPlayer(url: profile.videoUrl!),
              ],

              if (profile.photoUrls.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Photos', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: profile.photoUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        profile.photoUrls[i],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ],

              if (profile.skillTags.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Skills', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: profile.skillTags.map((t) => Chip(label: Text(t))).toList(),
                ),
              ],
              if (profile.bio.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('About', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(profile.bio, style: const TextStyle(color: AppColors.textSecondary)),
              ],
              if (profile.portfolioUrl != null) ...[
                const SizedBox(height: 16),
                const Text('Portfolio', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(profile.portfolioUrl!,
                    style: const TextStyle(color: AppColors.accent)),
              ],

              const SizedBox(height: 32),
              if (isOwnProfile)
                OutlinedButton.icon(
                  onPressed: _editPortfolio,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Portfolio'),
                ),
              if (!isOwnProfile)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BookingRequestScreen(provider: profile),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Request Booking'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
