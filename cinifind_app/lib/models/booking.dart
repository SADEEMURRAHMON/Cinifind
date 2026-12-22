/// Booking state machine, per the CiniFind blueprint:
/// requested -> confirmed -> completed
///                     \-> cancelled
/// `disputed` exists in the schema for the full product but isn't
/// wired into this demo's UI yet — flagged deliberately, not a bug.
enum BookingStatus { requested, confirmed, completed, cancelled, disputed }

BookingStatus statusFromString(String value) {
  return BookingStatus.values.firstWhere(
    (s) => s.name == value,
    orElse: () => BookingStatus.requested,
  );
}

String statusLabel(BookingStatus status) {
  switch (status) {
    case BookingStatus.requested:
      return 'Requested';
    case BookingStatus.confirmed:
      return 'Confirmed';
    case BookingStatus.completed:
      return 'Completed';
    case BookingStatus.cancelled:
      return 'Cancelled';
    case BookingStatus.disputed:
      return 'Disputed';
  }
}

class Booking {
  final String id;
  final String requesterId; // director / production side
  final String providerId; // actor / technician side
  final String projectTitle;
  final String roleNeeded;
  final DateTime shootDate;
  final String locationText;
  final BookingStatus status;
  final DateTime createdAt;

  // Populated client-side after a join, not stored directly.
  final String? requesterName;
  final String? providerName;

  Booking({
    required this.id,
    required this.requesterId,
    required this.providerId,
    required this.projectTitle,
    required this.roleNeeded,
    required this.shootDate,
    required this.locationText,
    required this.status,
    required this.createdAt,
    this.requesterName,
    this.providerName,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as String,
      requesterId: map['requester_id'] as String,
      providerId: map['provider_id'] as String,
      projectTitle: map['project_title'] as String? ?? '',
      roleNeeded: map['role_needed'] as String? ?? '',
      shootDate: DateTime.parse(map['shoot_date'] as String),
      locationText: map['location_text'] as String? ?? '',
      status: statusFromString(map['status'] as String? ?? 'requested'),
      createdAt: DateTime.parse(map['created_at'] as String),
      requesterName: map['requester_name'] as String?,
      providerName: map['provider_name'] as String?,
    );
  }
}
