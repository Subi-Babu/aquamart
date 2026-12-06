import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for project `aquamart-8d751`.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCf7tBR37CuzBdrxP8M_RoAt19R_r4xlCo',
    appId: '1:285897219328:android:5b9ed79b85094f5d7727e5',
    messagingSenderId: '285897219328',
    projectId: 'aquamart-8d751',
    storageBucket: 'aquamart-8d751.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCf7tBR37CuzBdrxP8M_RoAt19R_r4xlCo',
    appId: '1:285897219328:android:5b9ed79b85094f5d7727e5',
    messagingSenderId: '285897219328',
    projectId: 'aquamart-8d751',
    storageBucket: 'aquamart-8d751.firebasestorage.app',
    iosBundleId: 'com.aqua.aquamart',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCf7tBR37CuzBdrxP8M_RoAt19R_r4xlCo',
    appId: '1:285897219328:android:5b9ed79b85094f5d7727e5',
    messagingSenderId: '285897219328',
    projectId: 'aquamart-8d751',
    authDomain: 'aquamart-8d751.firebaseapp.com',
    storageBucket: 'aquamart-8d751.firebasestorage.app',
  );
}
