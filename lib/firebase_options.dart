
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
 show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDIdW0PPJ9w0BxKfLfA2ykbSoBYCz1sEI4',
    appId: '1:436369728912:web:ffcb16a228161fe6c8bf15',
    messagingSenderId: '436369728912',
    projectId: 'darshana-bdc7b',
    authDomain: 'darshana-bdc7b.firebaseapp.com',
    storageBucket: 'darshana-bdc7b.firebasestorage.app',
    measurementId: 'G-4H02NDF5S8',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBGfMJCNkxsjranUud1fzpeOwh0e1ffWzE',
    appId: '1:436369728912:android:42b2e019a8fa2f0cc8bf15',
    messagingSenderId: '436369728912',
    projectId: 'darshana-bdc7b',
    storageBucket: 'darshana-bdc7b.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAenrtWvqAWMe1tqqHMDHffDKo5Fk3JW9g',
    appId: '1:436369728912:ios:6e93c7d85950d1acc8bf15',
    messagingSenderId: '436369728912',
    projectId: 'darshana-bdc7b',
    storageBucket: 'darshana-bdc7b.firebasestorage.app',
    iosBundleId: 'com.example.customerGoldApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAenrtWvqAWMe1tqqHMDHffDKo5Fk3JW9g',
    appId: '1:436369728912:ios:6e93c7d85950d1acc8bf15',
    messagingSenderId: '436369728912',
    projectId: 'darshana-bdc7b',
    storageBucket: 'darshana-bdc7b.firebasestorage.app',
    iosBundleId: 'com.example.customerGoldApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDIdW0PPJ9w0BxKfLfA2ykbSoBYCz1sEI4',
    appId: '1:436369728912:web:59d9a250a3911f18c8bf15',
    messagingSenderId: '436369728912',
    projectId: 'darshana-bdc7b',
    authDomain: 'darshana-bdc7b.firebaseapp.com',
    storageBucket: 'darshana-bdc7b.firebasestorage.app',
    measurementId: 'G-Z99C2X27LP',
  );
}
