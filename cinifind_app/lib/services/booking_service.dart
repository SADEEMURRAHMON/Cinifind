import '../models/booking.dart';
import 'supabase_service.dart';

class BookingService {
  static Future<void> createBookingRequest({
    required String requesterId,
    required String providerId,
    required String projectTitle,
    required String roleNeeded,
    required DateTime shootDate,
    required String locationText,
  }) async {
    await supabase.from('bookings').insert({
      'requester_id': requesterId,
      'provider_id': providerId,
      'project_title': projectTitle,
      'role_needed': roleNeeded,
      'shoot_date': shootDate.toIso8601String(),
      'location_text': locationText,
      'status': 'requested',
    });
  }

  /// Bookings where the current user is either side of the deal —
  /// requester (they're casting) or provider (they've been requested).
  static Future<List<Booking>> getMyBookings(String userId) async {
    final data = await supabase
        .from('bookings')
        .select('*, requester:requester_id(full_name), provider:provider_id(full_name)')
        .or('requester_id.eq.$userId,provider_id.eq.$userId')
        .order('created_at', ascending: false);

    return (data as List<dynamic>).map((row) {
      final map = Map<String, dynamic>.from(row as Map<String, dynamic>);
      final requesterJoin = map['requester'] as Map<String, dynamic>?;
      final providerJoin = map['provider'] as Map<String, dynamic>?;
      map['requester_name'] = requesterJoin?['full_name'];
      map['provider_name'] = providerJoin?['full_name'];
      return Booking.fromMap(map);
    }).toList();
  }

  static Future<void> updateStatus(String bookingId, BookingStatus status) async {
    await supabase
        .from('bookings')
        .update({'status': status.name})
        .eq('id', bookingId);
  }

  /// Submits a rating for a completed booking. `rateeId` is whoever is
  /// being rated (the other side of the booking, not the caller).
  static Future<void> submitRating({
    required String bookingId,
    required String raterId,
    required String rateeId,
    required int score,
    String comment = '',
  }) async {
    await supabase.from('ratings').insert({
      'booking_id': bookingId,
      'rater_id': raterId,
      'ratee_id': rateeId,
      'score': score,
      'comment': comment,
    });
  }

  static Future<bool> hasRated({
    required String bookingId,
    required String raterId,
  }) async {
    final data = await supabase
        .from('ratings')
        .select('id')
        .eq('booking_id', bookingId)
        .eq('rater_id', raterId)
        .maybeSingle();
    return data != null;
  }
}
