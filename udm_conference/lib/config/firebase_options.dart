// lib/config/firebase_options.dart
// ============================================================
// CE FICHIER EST UN PLACEHOLDER
// Il sera automatiquement genere par la commande :
//   flutterfire configure --project=udm-conference
// ============================================================

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Plateforme non supportee');
    }
  }

  // REMPLACEZ CES VALEURS par celles generees par FlutterFire CLI
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'VOTRE_API_KEY',
    appId: 'VOTRE_APP_ID',
    messagingSenderId: 'VOTRE_SENDER_ID',
    projectId: 'udm-conference',
    storageBucket: 'udm-conference.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'VOTRE_API_KEY_IOS',
    appId: 'VOTRE_APP_ID_IOS',
    messagingSenderId: 'VOTRE_SENDER_ID',
    projectId: 'udm-conference',
    storageBucket: 'udm-conference.appspot.com',
    iosBundleId: 'com.udm.conference',
  );
}
