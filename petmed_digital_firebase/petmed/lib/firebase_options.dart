// ⚠️  ESTE ARQUIVO É GERADO AUTOMATICAMENTE PELO COMANDO:
//     flutterfire configure
//
// NÃO edite manualmente. Rode o comando acima no terminal
// dentro da pasta do projeto após instalar o Firebase CLI.
//
// Passos:
//   1. npm install -g firebase-tools
//   2. dart pub global activate flutterfire_cli
//   3. firebase login
//   4. flutterfire configure
//
// O arquivo correto será gerado com suas chaves reais do Firebase Console.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Plataforma não suportada.');
    }
  }

  // ↓ Substitua pelos valores do seu Firebase Console
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'SUA_API_KEY',
    appId: 'SEU_APP_ID',
    messagingSenderId: 'SEU_SENDER_ID',
    projectId: 'SEU_PROJECT_ID',
    storageBucket: 'SEU_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'SUA_API_KEY_ANDROID',
    appId: 'SEU_APP_ID_ANDROID',
    messagingSenderId: 'SEU_SENDER_ID',
    projectId: 'SEU_PROJECT_ID',
    storageBucket: 'SEU_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'SUA_API_KEY_IOS',
    appId: 'SEU_APP_ID_IOS',
    messagingSenderId: 'SEU_SENDER_ID',
    projectId: 'SEU_PROJECT_ID',
    storageBucket: 'SEU_PROJECT_ID.appspot.com',
    iosClientId: 'SEU_IOS_CLIENT_ID',
    iosBundleId: 'com.petmed.digital',
  );
}
