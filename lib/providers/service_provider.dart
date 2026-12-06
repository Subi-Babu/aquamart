import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/service_booking.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class ServiceProvider extends ChangeNotifier {
  List<ServiceBooking> _bookings = [];
  bool _submitting = false;
  StreamSubscription<List<ServiceBooking>>? _sub;
  String? _boundUid;

  List<ServiceBooking> get bookings => _bookings;
  bool get isSubmitting => _submitting;

  void bindUser(String? uid) {
    if (_boundUid == uid) return;
    _boundUid = uid;
    _sub?.cancel();
    if (uid == null) {
      _bookings = [];
      notifyListeners();
      return;
    }

    _sub = FirebaseService.instance.watchUserServiceBookings(uid).listen(
      (list) {
        _bookings = list;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  Future<ServiceBooking> bookService({
    required AppUser user,
    required String serviceType,
    required String purifierModel,
    required String preferredDate,
    required String preferredSlot,
    required String address,
    required String issueNotes,
  }) async {
    _submitting = true;
    notifyListeners();

    final booking = ServiceBooking(
      id: 'SRV-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      userId: user.uid,
      userName: user.name,
      userPhone: user.phone,
      serviceType: serviceType,
      purifierModel: purifierModel,
      preferredDate: preferredDate,
      preferredSlot: preferredSlot,
      address: address,
      issueNotes: issueNotes,
      status: 'Requested',
      createdAt: DateTime.now(),
    );

    try {
      await FirebaseService.instance.createServiceBooking(booking);
    } catch (e) {
      debugPrint('Service booking write fallback: $e');
      _bookings = [booking, ..._bookings];
    }

    NotificationService.instance.recordLocalAlert(
      title: 'Service Booked (${booking.id})',
      body: '$serviceType scheduled for $preferredDate ($preferredSlot).',
      channel: 'FCM Push',
    );

    _submitting = false;
    notifyListeners();
    return booking;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
