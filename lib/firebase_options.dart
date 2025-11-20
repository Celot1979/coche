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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAyUEZG1Yy3YPGE1-q3fGrPPnJ3KiaQdV8',
    appId: '1:864065256195:web:XXXXXXXXXXXXX',
    messagingSenderId: '864065256195',
    projectId: 'coche-app-maintenance',
    authDomain: 'coche-app-maintenance.firebaseapp.com',
    storageBucket: 'coche-app-maintenance.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAyUEZG1Yy3YPGE1-q3fGrPPnJ3KiaQdV8',
    appId: '1:864065256195:android:1eb471f9c1aa7e3b224736',
    messagingSenderId: '864065256195',
    projectId: 'coche-app-maintenance',
    storageBucket: 'coche-app-maintenance.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAyUEZG1Yy3YPGE1-q3fGrPPnJ3KiaQdV8',
    appId: '1:864065256195:ios:XXXXXXXXXXXXX',
    messagingSenderId: '864065256195',
    projectId: 'coche-app-maintenance',
    storageBucket: 'coche-app-maintenance.appspot.com',
  );
}

<uses-permission android:name="android.permission.INTERNET"/>

<application
    android:name="io.flutter.app.FlutterApplication"
    ...>
    <!-- ...otros componentes... -->

    <!-- Servicio para Android Auto -->
    <service
        android:name=".MyCarAppService"
        android:exported="true"
        android:permission="android.permission.BIND_CAR_APP">
        <intent-filter>
            <action android:name="androidx.car.app.CarAppService" />
        </intent-filter>
        <meta-data
            android:name="androidx.car.app.minCarApiLevel"
            android:value="1" />
        <meta-data
            android:name="androidx.car.app.host"
            android:value="true" />
    </service>
</application>