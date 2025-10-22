// Placeholder DefaultFirebaseOptions. Replace with real values from Firebase console.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return FirebaseOptions(
        apiKey: 'AIzaSyCB_7mJjJxHWhTIcUIuNNxGbC5ZtsV2Xok',
        appId: '1:33020169379:web:00ceb7909f6b2431e84316',
        messagingSenderId: '33020169379',
        projectId: 'bagh-chal-ec760',
        authDomain: 'bagh-chal-ec760.firebaseapp.com',
        databaseURL: 'https://bagh-chal-ec760-default-rtdb.firebaseio.com',
        storageBucket: 'bagh-chal-ec760.firebasestorage.app',
        measurementId: 'G-VG34XW5KY1',
      );
    }

    // Android / iOS placeholders
    return FirebaseOptions(
      apiKey: 'AIzaSyAuV5LsNPI9EmJfhfI1_VIoMF6xOkjb1u4',
      appId: '1:33020169379:android:9c339888eb35e0f4e84316',
      messagingSenderId: '33020169379',
      projectId: 'bagh-chal-ec760',
      databaseURL: 'https://bagh-chal-ec760-default-rtdb.firebaseio.com',
      storageBucket: 'bagh-chal-ec760.firebasestorage.app',
    );
  }
}
