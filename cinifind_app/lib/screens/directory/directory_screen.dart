import 'package:flutter/material.dart';
import '../../data/app_data.dart';
import '../../models/profile.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_card.dart';
import '../profile/profile_detail_screen.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final _queryController = TextEditingController();
  String? _cityFilter;
  TalentRole? _roleFilter;
  late Future<List<Profile>> _future;

  String get _myId => AuthService.currentUser!.id;

  @override
  void initState() {
    super.initState();
    _future = ProfileService.searchDirectory(excludeUserId: _myId);
  }

  void _search() {
    setState(() {
      _future = ProfileService.searchDirectory(
        role: _roleFilter,
        city: _cityFilter,
        query: _queryController.text,
        excludeUserId: _myId,
      );
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Talent Directory')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Column(
              children: [
                TextField(
                  controller: _queryController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Search by name',
                  ),
                  onSubmitted: (_) => _search(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        value: _cityFilter,
                        decoration: const InputDecoration(labelText: 'City'),
                        dropdownColor: AppColors.surfaceElevated,
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All cities')),
                          ...tamilNaduCities.map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          ),
                        ],
                        onChanged: (v) {
                          setState(() => _cityFilter = v);
                          _search();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<TalentRole?>(
                        value: _roleFilter,
                        decoration: const InputDecoration(labelText: 'Role'),
                        dropdownColor: AppColors.surfaceElevated,
                        items: [
                          const DropdownMenuItem(value: null, child: Text('All roles')),
                          ...TalentRole.values.map(
                            (r) => DropdownMenuItem(value: r, child: Text(roleLabel(r))),
                          ),
                        ],
                        onChanged: (v) {
                          setState(() => _roleFilter = v);
                          _search();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(onPressed: _search, child: const Text('Apply filters')),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<List<Profile>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load the directory.'));
                }
                final profiles = snapshot.data ?? [];
                if (profiles.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No matches yet. Try widening your search, '
                        'or invite more people to join CiniFind.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: profiles.length,
                  itemBuilder: (context, i) {
                    final p = profiles[i];
                    return ProfileCard(
                      profile: p,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ProfileDetailScreen(profile: p)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
