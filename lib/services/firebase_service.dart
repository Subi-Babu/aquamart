import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../data/seed_catalog.dart';
import '../models/app_user.dart';
import '../models/order_model.dart';
import '../models/product.dart';
import '../models/service_booking.dart';
import 'notification_service.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get db => FirebaseFirestore.instance;

  bool _fcmInitialized = false;

  Future<void> initMessagingForUser(String uid) async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await db.collection('users').doc(uid).set(
          {'fcmToken': token},
          SetOptions(merge: true),
        );
      }

      if (!_fcmInitialized) {
        _fcmInitialized = true;
        FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
          final title = msg.notification?.title ?? 'AquaMart Alert';
          final body = msg.notification?.body ?? '';
          NotificationService.instance.recordLocalAlert(
            title: title,
            body: body,
            channel: 'FCM Push',
          );
        });
      }
    } catch (e) {
      debugPrint('FCM init skipped/unavailable: $e');
    }
  }

  Future<void> ensureCatalogSeeded() async {
    try {
      final snap = await db.collection('products').limit(50).get();
      if (snap.docs.length >= 50) return;

      final batch = db.batch();
      for (final product in SeedCatalog.products) {
        final docRef = db.collection('products').doc(product.id);
        batch.set(docRef, product.toMap(), SetOptions(merge: true));
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Catalog seed error (offline or rules): $e');
    }
  }

  Stream<List<Product>> watchProducts() {
    return db.collection('products').snapshots().map((snap) {
      if (snap.docs.isEmpty) return SeedCatalog.products;
      return snap.docs
          .map((d) => Product.fromMap(d.id, d.data()))
          .toList();
    });
  }

  Stream<AppUser?> watchUserProfile(String uid) {
    return db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return AppUser.fromMap(doc.id, doc.data()!);
    });
  }

  Future<AppUser> fetchOrCreateProfile(User firebaseUser, {
    UserRole defaultRole = UserRole.customer,
  }) async {
    final docRef = db.collection('users').doc(firebaseUser.uid);
    final doc = await docRef.get();
    if (doc.exists && doc.data() != null) {
      return AppUser.fromMap(doc.id, doc.data()!);
    }

    final profile = AppUser(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      name: firebaseUser.displayName ?? 'AquaMart Member',
      phone: firebaseUser.phoneNumber ?? '',
      role: defaultRole,
      dealerStatus: defaultRole == UserRole.dealer
          ? DealerStatus.pending
          : DealerStatus.approved,
      createdAt: DateTime.now(),
    );
    await docRef.set(profile.toMap());
    return profile;
  }

  Future<void> saveUserProfile(AppUser user) async {
    await db.collection('users').doc(user.uid).set(
          user.toMap(),
          SetOptions(merge: true),
        );
  }

  Future<void> placeOrder(OrderModel order) async {
    await db.collection('orders').doc(order.id).set(order.toMap());
    await db.collection('notifications').add({
      'userId': order.userId,
      'orderId': order.id,
      'title': '${order.isDealerOrder ? "Bulk Order" : "Order"} ${order.id} Placed',
      'body': 'Total ₹${order.totalAmount.toStringAsFixed(0)} via ${order.paymentMethod}',
      'channel': 'FCM + EmailJS + TextBee',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Stream<List<OrderModel>> watchUserOrders(String uid) {
    return db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => OrderModel.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> createServiceBooking(ServiceBooking booking) async {
    await db.collection('service_bookings').doc(booking.id).set(booking.toMap());
  }

  Stream<List<ServiceBooking>> watchUserServiceBookings(String uid) {
    return db
        .collection('service_bookings')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final list = snap.docs
          .map((d) => ServiceBooking.fromMap(d.id, d.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }
}
