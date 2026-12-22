import 'package:flutter/material.dart';
import '../../models/booking.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/rating_dialog.dart';
import '../../widgets/status_badge.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  late Future<List<Booking>> _future;
  final _userId = AuthService.currentUser!.id;

  @override
  void initState() {
    super.initState();
    _future = BookingService.getMyBookings(_userId);
  }

  void _refresh() {
    setState(() {
      _future = BookingService.getMyBookings(_userId);
    });
  }

  Future<void> _updateStatus(Booking b, BookingStatus status) async {
    try {
      await BookingService.updateStatus(b.id, status);
      _refresh();
      if (status == BookingStatus.completed && mounted) {
        await _maybeRate(b);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not update booking.')));
    }
  }

  Future<void> _maybeRate(Booking b) async {
    final isRequester = b.requesterId == _userId;
    final rateeId = isRequester ? b.providerId : b.requesterId;
    final rateeName = (isRequester ? b.providerName : b.requesterName) ?? 'them';

    final already = await BookingService.hasRated(bookingId: b.id, raterId: _userId);
    if (already || !mounted) return;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => RatingDialog(rateeName: rateeName),
    );
    if (result == null) return;

    await BookingService.submitRating(
      bookingId: b.id,
      raterId: _userId,
      rateeId: rateeId,
      score: result['score'] as int,
      comment: result['comment'] as String,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: FutureBuilder<List<Booking>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('Could not load bookings.'));
            }
            final bookings = snapshot.data ?? [];
            if (bookings.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 80),
                  Center(
                    child: Text(
                      'No bookings yet.\nSearch the directory to request one.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              itemBuilder: (context, i) => _bookingCard(bookings[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _bookingCard(Booking b) {
    final isRequester = b.requesterId == _userId;
    final otherName = isRequester ? (b.providerName ?? 'Talent') : (b.requesterName ?? 'Director');
    final dateStr = '${b.shootDate.day}/${b.shootDate.month}/${b.shootDate.year}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(b.projectTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                ),
                StatusBadge(status: b.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              isRequester ? 'Booking $otherName as ${b.roleNeeded}' : 'Requested by $otherName for ${b.roleNeeded}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text('$dateStr · ${b.locationText}',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 12),
            _actionsFor(b, isRequester),
          ],
        ),
      ),
    );
  }

  Widget _actionsFor(Booking b, bool isRequester) {
    // Only the provider (talent) can confirm/decline an incoming request.
    if (b.status == BookingStatus.requested && !isRequester) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _updateStatus(b, BookingStatus.cancelled),
              child: const Text('Decline'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _updateStatus(b, BookingStatus.confirmed),
              child: const Text('Confirm'),
            ),
          ),
        ],
      );
    }
    if (b.status == BookingStatus.requested && isRequester) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => _updateStatus(b, BookingStatus.cancelled),
          child: const Text('Withdraw request'),
        ),
      );
    }
    if (b.status == BookingStatus.confirmed) {
      return ElevatedButton(
        onPressed: () => _updateStatus(b, BookingStatus.completed),
        child: const Text('Mark as Completed'),
      );
    }
    if (b.status == BookingStatus.completed) {
      return TextButton.icon(
        onPressed: () => _maybeRate(b),
        icon: const Icon(Icons.star_border_rounded, size: 18),
        label: const Text('Rate this booking'),
      );
    }
    return const SizedBox.shrink();
  }
}
