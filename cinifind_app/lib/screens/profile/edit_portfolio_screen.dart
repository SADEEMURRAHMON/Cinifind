import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/app_data.dart';
import '../../models/profile.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';

class EditPortfolioScreen extends StatefulWidget {
  final Profile profile;
  const EditPortfolioScreen({super.key, required this.profile});

  @override
  State<EditPortfolioScreen> createState() => _EditPortfolioScreenState();
}

class _EditPortfolioScreenState extends State<EditPortfolioScreen> {
  late String? _locality;
  late String _localityFreeText;
  late Set<String> _selectedSkills;
  late final TextEditingController _portfolioLink;
  late List<String> _photoUrls;
  final List<File> _pendingPhotos = [];
  String? _existingVideoUrl;
  File? _pendingVideo;
  bool _removeExistingVideo = false;

  bool _saving = false;
  String? _error;

  List<String> get _localityOptions => localitiesByCity[widget.profile.city] ?? [];
  bool get _hasCuratedLocalities => _localityOptions.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final existingLocality = widget.profile.locality;
    if (_hasCuratedLocalitiesFor(widget.profile.city) &&
        localitiesByCity[widget.profile.city]!.contains(existingLocality)) {
      _locality = existingLocality;
      _localityFreeText = '';
    } else {
      _locality = null;
      _localityFreeText = existingLocality;
    }
    _selectedSkills = widget.profile.skillTags.toSet();
    _portfolioLink = TextEditingController(text: widget.profile.portfolioUrl ?? '');
    _photoUrls = List.of(widget.profile.photoUrls);
    _existingVideoUrl = widget.profile.videoUrl;
  }

  bool _hasCuratedLocalitiesFor(String city) => localitiesByCity.containsKey(city);

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;
    setState(() => _pendingPhotos.add(File(picked.path)));
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() {
      _pendingVideo = File(picked.path);
      _removeExistingVideo = false;
    });
  }

  void _removeVideo() {
    setState(() {
      _pendingVideo = null;
      if (_existingVideoUrl != null) _removeExistingVideo = true;
    });
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      // Upload any newly picked photos first, then combine with the
      // ones already saved on the profile.
      final uploadedUrls = <String>[];
      for (final file in _pendingPhotos) {
        final url = await ProfileService.uploadPortfolioPhoto(
          userId: widget.profile.id,
          file: file,
        );
        uploadedUrls.add(url);
      }

      final finalLocality = _hasCuratedLocalities ? (_locality ?? '') : _localityFreeText.trim();

      String? finalVideoUrl = _existingVideoUrl;
      if (_pendingVideo != null) {
        finalVideoUrl = await ProfileService.uploadPortfolioVideo(
          userId: widget.profile.id,
          file: _pendingVideo!,
        );
      } else if (_removeExistingVideo) {
        finalVideoUrl = null;
      }

      await ProfileService.updatePortfolio(
        userId: widget.profile.id,
        locality: finalLocality,
        skillTags: _selectedSkills.toList(),
        portfolioUrl: _portfolioLink.text.trim().isEmpty ? null : _portfolioLink.text.trim(),
        videoUrl: finalVideoUrl,
        photoUrls: [..._photoUrls, ...uploadedUrls],
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      setState(() => _error = 'Could not save your portfolio. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _removeSavedPhoto(String url) {
    setState(() => _photoUrls.remove(url));
  }

  void _removePendingPhoto(File file) {
    setState(() => _pendingPhotos.remove(file));
  }

  @override
  void dispose() {
    _portfolioLink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Portfolio')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Locality', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (_hasCuratedLocalities)
                DropdownButtonFormField<String>(
                  value: _locality,
                  decoration: const InputDecoration(hintText: 'Select your locality'),
                  dropdownColor: AppColors.surfaceElevated,
                  items: _localityOptions
                      .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                      .toList(),
                  onChanged: (v) => setState(() => _locality = v),
                )
              else
                TextFormField(
                  initialValue: _localityFreeText,
                  decoration: const InputDecoration(
                    hintText: 'Enter your locality',
                  ),
                  onChanged: (v) => _localityFreeText = v,
                ),
              const SizedBox(height: 24),

              const Text('Skills', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text(
                'Tap to select — helps directors filter for exactly what they need.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: predefinedSkillTags.map((skill) {
                  final selected = _selectedSkills.contains(skill);
                  return FilterChip(
                    label: Text(skill),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _selectedSkills.add(skill);
                      } else {
                        _selectedSkills.remove(skill);
                      }
                    }),
                    selectedColor: AppColors.accent.withOpacity(0.25),
                    checkmarkColor: AppColors.accent,
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              const Text('Portfolio / reel link', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _portfolioLink,
                decoration: const InputDecoration(hintText: 'https://...'),
              ),
              const SizedBox(height: 24),

              const Text('Reel video', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (_pendingVideo != null)
                _videoStatusTile(
                  label: 'New video selected — will upload on save',
                  onRemove: () => setState(() => _pendingVideo = null),
                )
              else if (_existingVideoUrl != null && !_removeExistingVideo)
                _videoStatusTile(
                  label: 'Video already on your profile',
                  onRemove: _removeVideo,
                )
              else
                OutlinedButton.icon(
                  onPressed: _pickVideo,
                  icon: const Icon(Icons.videocam_outlined),
                  label: const Text('Add a reel video'),
                ),
              const SizedBox(height: 24),

              const Text('Photos', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ..._photoUrls.map((url) => _photoThumb(
                        image: Image.network(url, fit: BoxFit.cover),
                        onRemove: () => _removeSavedPhoto(url),
                      )),
                  ..._pendingPhotos.map((file) => _photoThumb(
                        image: Image.file(file, fit: BoxFit.cover),
                        onRemove: () => _removePendingPhoto(file),
                      )),
                  InkWell(
                    onTap: _pickPhoto,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: const Icon(Icons.add_a_photo_outlined, color: AppColors.accent),
                    ),
                  ),
                ],
              ),

              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ],
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Portfolio'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _videoStatusTile({required String label, required VoidCallback onRemove}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          const Icon(Icons.videocam, color: AppColors.accent, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }

  Widget _photoThumb({required Widget image, required VoidCallback onRemove}) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(width: 90, height: 90, child: image),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: InkWell(
            onTap: onRemove,
            child: const CircleAvatar(
              radius: 11,
              backgroundColor: Colors.black87,
              child: Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
