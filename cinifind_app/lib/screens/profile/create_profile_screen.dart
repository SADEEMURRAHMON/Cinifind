import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../models/profile.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';
import '../home/home_shell.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() => _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _experience = TextEditingController();
  final _bio = TextEditingController();

  // Only the roles the blueprint actually locked — no catch-all
  // "Other" bucket, which made search/filtering meaningless.
  static const _availableRoles = [
    TalentRole.actor,
    TalentRole.cameraman,
    TalentRole.editor,
    TalentRole.director,
    TalentRole.musician,
  ];

  TalentRole _role = TalentRole.actor;
  String _gender = genderOptions.first;
  String? _city;
  bool _loading = false;
  String? _error;

  Future<void> _cancelAndSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Cancel sign up?'),
        content: const Text(
          "You'll be signed out and can come back to finish this anytime.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancel Sign Up'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await AuthService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_city == null) {
      setState(() => _error = 'Select a city');
      return;
    }

    final age = int.tryParse(_age.text.trim()) ?? 0;
    if (age < 18) {
      // Minor-safety guardrail: the real product plan requires a
      // guardian-linked account before a minor's profile can go
      // live at all. That flow isn't built in this demo, so we
      // block the case outright rather than allow it unsafely.
      setState(() => _error =
          'Profiles for under-18s need a guardian-linked account — '
          "that flow isn't part of this build yet, so it's blocked "
          'here rather than allowed unsafely.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final userId = AuthService.currentUser!.id;
      final profile = Profile(
        id: userId,
        fullName: _name.text.trim(),
        age: age,
        gender: _gender,
        role: _role,
        experienceYears: int.tryParse(_experience.text.trim()) ?? 0,
        city: _city!,
        locality: '', // set later, from the Portfolio screen
        skillTags: const [], // set later, from the Portfolio screen
        bio: _bio.text.trim(),
        portfolioUrl: null, // set later, from the Portfolio screen
        photoUrls: const [],
        createdAt: DateTime.now(),
      );
      await ProfileService.createProfile(profile);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeShell()),
        (route) => false,
      );
    } catch (e) {
      setState(() => _error = 'Could not save profile. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _experience.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Up Your Profile'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: _loading ? null : _cancelAndSignOut,
            child: const Text('Cancel'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _age,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Age'),
                        validator: (v) => (v == null || int.tryParse(v.trim()) == null)
                            ? 'Enter a valid age'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _gender,
                        decoration: const InputDecoration(labelText: 'Gender'),
                        dropdownColor: AppColors.surfaceElevated,
                        items: genderOptions
                            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                            .toList(),
                        onChanged: (v) => setState(() => _gender = v ?? genderOptions.first),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<TalentRole>(
                  value: _role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  dropdownColor: AppColors.surfaceElevated,
                  items: _availableRoles
                      .map((r) => DropdownMenuItem(value: r, child: Text(roleLabel(r))))
                      .toList(),
                  onChanged: (v) => setState(() => _role = v ?? TalentRole.actor),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _experience,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Years of experience'),
                  validator: (v) => (v == null || int.tryParse(v.trim()) == null)
                      ? 'Enter a number (0 if just starting)'
                      : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _city,
                  decoration: const InputDecoration(labelText: 'City'),
                  dropdownColor: AppColors.surfaceElevated,
                  hint: const Text('Select your city'),
                  items: tamilNaduCities
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _city = v),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _bio,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Short bio'),
                ),
                const SizedBox(height: 10),
                const Text(
                  'You can add your locality, skills, portfolio link and '
                  "photos afterwards from your Profile tab — let's get "
                  'the basics in first.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(_error!, style: const TextStyle(color: AppColors.danger)),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save & Continue'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
