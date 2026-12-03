import 'package:customer_gold_app/helper/logger.dart';
import 'package:customer_gold_app/theme/app_theme.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:customer_gold_app/screens/splach.dart';
import 'package:customer_gold_app/firebase_options.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:screen_protector/screen_protector.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'controller/full_view_controller.dart';

void main() async {
  Get.put(FullViewController());
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: NachiyarColors.navyDeep,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: NachiyarColors.navyDeep,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Protect sensitive financial screens from screenshots & app-switcher preview in release builds
  if (kReleaseMode) {
    try {
      await ScreenProtector.preventScreenshotOn();
      await ScreenProtector.protectDataLeakageOn();
    } catch (_) {
      logger.w('Screen protection initialization skipped');
    }
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  @override
  void initState() {
    super.initState();
    _initializeFCM();
    WidgetsBinding.instance.addPostFrameCallback((_) {});
  }

  Future<String?> generateFcmToken() async {
    try {
      String? fcmToken = await _firebaseMessaging.getToken();
      if (fcmToken != null) {
        logger.i("FCM token initialized");
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcmToken', fcmToken);
      } else {
        logger.w('FCM token is null');
      }
      return fcmToken;
    } catch (_) {
      logger.e('Error fetching FCM token');
      return null;
    }
  }

  Future<void> _initializeFCM() async {
    try {
      await generateFcmToken();

      _firebaseMessaging.onTokenRefresh
          .listen((newToken) async {
            SharedPreferences prefs = await SharedPreferences.getInstance();
            await prefs.setString('fcmToken', newToken);
            logger.i("FCM token refreshed");
          })
          .onError((_) {
            logger.e("Error refreshing FCM token");
          });
    } catch (_) {
      logger.e("Error initializing FCM");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return GetMaterialApp(
          initialBinding: BindingsBuilder(() {
            Get.put(FullViewController());
          }),
          title: 'Nachiyar',
          theme: NachiyarTheme.themeData,
          debugShowCheckedModeBanner: false,
          builder: BotToastInit(),
          navigatorObservers: [BotToastNavigatorObserver()],
          home: SplashScreen(),
        );
      },
    );
  }
}
