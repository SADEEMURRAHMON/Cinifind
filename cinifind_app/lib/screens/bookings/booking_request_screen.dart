import 'package:flutter/material.dart';
import '../../models/profile.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../theme/app_theme.dart';

class BookingRequestScreen extends StatefulWidget {
  final Profile provider;
  const BookingRequestScreen({super.key, required this.provider});

  @override
  State<BookingRequestScreen> createState() => _BookingRequestScreenState();
}

class _BookingRequestScreenState extends State<BookingRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _projectTitle = TextEditingController();
  final _location = TextEditingController();
  late final TextEditingController _roleNeeded =
      TextEditingController(text: roleLabel(widget.provider.role));

  DateTime? _shootDate;
  bool _loading = false;
  String? _error;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 3)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _shootDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_shootDate == null) {
      setState(() => _error = 'Pick a shoot date');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final userId = AuthService.currentUser!.id;
      await BookingService.createBookingRequest(
        requesterId: userId,
        providerId: widget.provider.id,
        projectTitle: _projectTitle.text.trim(),
        roleNeeded: _roleNeeded.text.trim(),
        shootDate: _shootDate!,
        locationText: _location.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Request sent to ${widget.provider.fullName}')),
      );
    } catch (e) {
      setState(() => _error = 'Could not send the request. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _projectTitle.dispose();
    _location.dispose();
    _roleNeeded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Book ${widget.provider.fullName}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _projectTitle,
                  decoration: const InputDecoration(labelText: 'Project title'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _roleNeeded,
                  decoration: const InputDecoration(labelText: 'Character / role needed'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(labelText: 'Shoot location'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Shoot date'),
                    child: Text(
                      _shootDate == null
                          ? 'Tap to select a date'
                          : '${_shootDate!.day}/${_shootDate!.month}/${_shootDate!.year}',
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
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
                      : const Text('Send Booking Request'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
