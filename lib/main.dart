import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Firebase
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';

// Notifications
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:canteenapp/global/local_notifications.dart';

// Providers
import 'package:canteenapp/providers/auth_provider.dart';
import 'package:canteenapp/providers/cart_provider.dart';
import 'package:canteenapp/providers/food_provider.dart';
import 'package:canteenapp/providers/payment_provider.dart';

// Screens
import 'package:canteenapp/screens/auth/auth_screen.dart';
import 'package:canteenapp/screens/use/home_screen.dart';

// Styling
import 'package:canteenapp/utils/colors_app.dart';

/// ------------------------------------------------------------
///  UI Overlays
/// ------------------------------------------------------------
const darkOverlay = SystemUiOverlayStyle(
  statusBarColor: Colors.black,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.black,
  systemNavigationBarIconBrightness: Brightness.light,
);

/// ------------------------------------------------------------
///  BACKGROUND FCM HANDLER
/// ------------------------------------------------------------
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print("🔔 Background message: ${message.messageId}");
}

/// ------------------------------------------------------------
///  MAIN ENTRY
/// ------------------------------------------------------------
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment file
  await dotenv.load(fileName: ".env");

  // Correct Firebase initialization (iOS + Android)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Request permissions for iOS
  await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  // Background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Local Notifications Setup
  const AndroidInitializationSettings androidInit =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings iosInit = DarwinInitializationSettings();

  const InitializationSettings initSettings = InitializationSettings(
    android: androidInit,
    iOS: iosInit,
  );

  await localNoti.initialize(initSettings);

  // Future<void> _initializePhonePe() async {
  // bool ok = await PaymentService.initSDK(
  //   environment: "SANDBOX",
  //   merchantId: "M23ZYGA7QIB15",
  //   flowId:
  //       "flow_${DateTime.now().millisecondsSinceEpoch}", // ✅ interpolated properly
  //   enableLogging: true,
  // );

  await PhonePePaymentSdk.init(
    "PRODUCTION",
    "M23ZYGA7QIB15",
    "flow_${DateTime.now().millisecondsSinceEpoch}",
    true,
  );

  // setState(() {
  //   _status = ok ? 'SDK Initialized' : 'SDK Init Failed';
  // });
  // }

  runApp(const MyApp());
}

/// ------------------------------------------------------------
///  MAIN APP WIDGET
/// ------------------------------------------------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),

        ChangeNotifierProxyProvider<AuthProvider, FoodProvider>(
          create: (_) => FoodProvider(),
          update: (_, auth, old) {
            old?.update(auth);
            return old ?? FoodProvider();
          },
        ),

        ChangeNotifierProxyProvider2<AuthProvider, FoodProvider, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, auth, food, old) {
            old?.update(auth, food);
            return old ?? CartProvider();
          },
        ),

        ChangeNotifierProxyProvider3<
          AuthProvider,
          CartProvider,
          FoodProvider,
          PaymentProvider
        >(
          create: (_) =>
              PaymentProvider(AuthProvider(), CartProvider(), FoodProvider()),
          update: (_, auth, cart, food, old) {
            old?.update(auth, cart, food);
            return old ?? PaymentProvider(auth, cart, food);
          },
        ),
      ],
      child: MaterialApp(
        title: '80z',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          scaffoldBackgroundColor: AppColors.mainTheme,
        ),
        debugShowCheckedModeBanner: false,
        home: const AppEntryPoint(),
      ),
    );
  }
}

/// ------------------------------------------------------------
///  APP ENTRYPOINT (Splash + Auth Check)
/// ------------------------------------------------------------
class AppEntryPoint extends StatefulWidget {
  const AppEntryPoint({super.key});

  @override
  State<AppEntryPoint> createState() => _AppEntryPointState();
}

class _AppEntryPointState extends State<AppEntryPoint> {
  bool showSplash = true;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => showSplash = false);
    });
    // PhonePePaymentSdk.init();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(darkOverlay);

    if (showSplash) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF221F17), Color(0xFF1B1913)],
            ),
          ),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset("assets/image/image.png"),
            ),
          ),
        ),
      );
    }

    return Consumer<AuthProvider>(
      builder: (_, auth, __) {
        return auth.isAuthenticated ? MainScreen() : const AuthScreen();
      },
    );
  }
}
