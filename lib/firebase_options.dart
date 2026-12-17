import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.iOS:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        throw UnsupportedError(
          'Firebase is configured for the web app. Run FlutterFire CLI '
          'again to add this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDjSf7OJAco64NdT4mq8QY5q2n9f-Ldm1I',
    appId: '1:669931794765:web:3f5a3fbb830682c5fb0704',
    messagingSenderId: '669931794765',
    projectId: 'hospital-management-syst-8a839',
    authDomain: 'hospital-management-syst-8a839.firebaseapp.com',
    storageBucket: 'hospital-management-syst-8a839.firebasestorage.app',
    measurementId: 'G-7KMFR53KJD',
  );
}
