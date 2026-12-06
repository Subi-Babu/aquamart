import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  final _firebase = FirebaseService.instance;

  AppUser? _user;
  bool _isLoading = false;
  bool _isBootstrapping = true;
  String? _error;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<AppUser?>? _profileSub;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isBootstrapping => _isBootstrapping;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  void init() {
    _authSub?.cancel();
    _authSub = _firebase.auth.authStateChanges().listen((fbUser) async {
      if (fbUser == null) {
        _profileSub?.cancel();
        _user = null;
        _isBootstrapping = false;
        notifyListeners();
        return;
      }

      try {
        final profile = await _firebase.fetchOrCreateProfile(fbUser);
        _user = profile;
        _isBootstrapping = false;
        notifyListeners();
        unawaited(_firebase.initMessagingForUser(fbUser.uid));
        unawaited(_firebase.ensureCatalogSeeded());

        _profileSub?.cancel();
        _profileSub = _firebase.watchUserProfile(fbUser.uid).listen((updated) {
          if (updated != null) {
            final wasPending =
                _user?.dealerStatus == DealerStatus.pending &&
                    updated.dealerStatus == DealerStatus.approved;
            _user = updated;
            if (wasPending) {
              NotificationService.instance.recordLocalAlert(
                title: 'Dealer Account Approved!',
                body:
                    'Welcome to AquaMart Wholesale! Your dealer pricing & bulk ordering are now unlocked.',
                channel: 'FCM Push',
              );
            }
            notifyListeners();
          }
        });
      } catch (e) {
        _isBootstrapping = false;
        _error = e.toString();
        notifyListeners();
      }
    });
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      await _firebase.auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _setBusy(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _friendlyAuthError(e);
      _setBusy(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setBusy(false);
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String phone,
    required UserRole role,
    String? businessName,
    String? gstNumber,
    String? city,
    String? appliedReferralCode,
  }) async {
    _setBusy(true);
    try {
      final cred = await _firebase.auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final fbUser = cred.user!;
      await fbUser.updateDisplayName(name.trim());

      final hasRef =
          appliedReferralCode != null && appliedReferralCode.trim().isNotEmpty;

      final appUser = AppUser(
        uid: fbUser.uid,
        email: email.trim(),
        name: name.trim(),
        phone: phone.trim(),
        role: role,
        dealerStatus: role == UserRole.dealer
            ? DealerStatus.pending
            : DealerStatus.approved,
        businessName: role == UserRole.dealer ? businessName?.trim() : null,
        gstNumber: role == UserRole.dealer ? gstNumber?.trim() : null,
        city: role == UserRole.dealer ? city?.trim() : null,
        referralCredits: hasRef ? 500 : 250,
        createdAt: DateTime.now(),
      );

      await _firebase.saveUserProfile(appUser);
      _user = appUser;
      _setBusy(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _friendlyAuthError(e);
      _setBusy(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setBusy(false);
      return false;
    }
  }

  /// Signs into or registers a real Firebase demo account in `aquamart-8d751`
  /// so Customer and Dealer flows sync live with Firestore & the Admin Panel.
  Future<bool> signInDemo({required UserRole role}) async {
    final isDealer = role == UserRole.dealer;
    final email = isDealer ? 'dealer@aquamart.app' : 'customer@aquamart.app';
    const password = 'AquaMart@2026';

    _setBusy(true);
    try {
      await _firebase.auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _setBusy(false);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'wrong-password') {
        try {
          final cred = await _firebase.auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
          final demoUser = AppUser(
            uid: cred.user!.uid,
            email: email,
            name: isDealer ? 'Apex Water Solutions' : 'Aarav Nair',
            phone: isDealer ? '+91 98450 22110' : '+91 98765 43210',
            role: role,
            dealerStatus:
                isDealer ? DealerStatus.pending : DealerStatus.approved,
            businessName: isDealer ? 'Apex Water Solutions Pvt Ltd' : null,
            gstNumber: isDealer ? '29AABCA1234F1Z5' : null,
            city: isDealer ? 'Bengaluru' : null,
            referralCredits: 500,
            createdAt: DateTime.now(),
          );
          await _firebase.saveUserProfile(demoUser);
          _user = demoUser;
          _setBusy(false);
          return true;
        } on FirebaseAuthException catch (inner) {
          _error = _friendlyAuthError(inner);
          _setBusy(false);
          return false;
        }
      }
      _error = _friendlyAuthError(e);
      _setBusy(false);
      return false;
    } catch (e) {
      _error = e.toString();
      _setBusy(false);
      return false;
    }
  }

  Future<void> signOut() async {
    _profileSub?.cancel();
    await _firebase.auth.signOut();
    _user = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setBusy(bool value) {
    _isLoading = value;
    if (value) _error = null;
    notifyListeners();
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    final msg = (e.message ?? '').toLowerCase();
    if (e.code == 'internal-error' ||
        e.code == 'configuration-not-found' ||
        msg.contains('configuration_not_found')) {
      return 'Firebase Auth is not enabled yet for project aquamart-8d751. In Firebase Console, open Authentication → Get Started → Enable Email/Password.';
    }
    return switch (e.code) {
      'user-not-found' => 'No account found with this email.',
      'wrong-password' || 'invalid-credential' => 'Incorrect email or password.',
      'email-already-in-use' => 'An account with this email already exists.',
      'weak-password' => 'Password must be at least 6 characters.',
      'invalid-email' => 'Please enter a valid email address.',
      'operation-not-allowed' =>
        'Email/Password sign-in is disabled in Firebase Console → Authentication.',
      _ => e.message ?? 'Authentication failed. Please try again.',
    };
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
