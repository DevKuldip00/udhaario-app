import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAbKLTJoal_z1hkYuWh56e6LsSPQ1uKLwQ',
    appId: '1:684802478130:android:2fb848a7977501fab32c2b',
    messagingSenderId: '684802478130',
    projectId: 'udhaario-466d7',
    storageBucket: 'udhaario-466d7.firebasestorage.app',
  );
}