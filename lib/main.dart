import 'package:flutter/material.dart';
import 'presentation/screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: Uncomment after running flutterfire configure
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );

  runApp(const SmartBinsApp());
}

class SmartBinsApp extends StatelessWidget {
  const SmartBinsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Bins',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        // Enhanced Material 3 animations
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// import 'presentation/screens/home/home_screen.dart';

// // Google Maps Web plugin
// import 'package:google_maps_flutter_web/google_maps_flutter_web.dart';

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // Đăng ký plugin Google Maps khi chạy Web
//   if (kIsWeb) {
//     GoogleMapsFlutterWeb.registerWith();
//   }

//   // Khởi tạo Firebase (khi đã cấu hình)
//   // await Firebase.initializeApp(
//   //   options: DefaultFirebaseOptions.currentPlatform,
//   // );

//   runApp(const SmartBinsApp());
// }

// class SmartBinsApp extends StatelessWidget {
//   const SmartBinsApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Smart Bins',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: Colors.green,
//           brightness: Brightness.light,
//         ),
//         useMaterial3: true,
//         pageTransitionsTheme: const PageTransitionsTheme(
//           builders: {
//             TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
//             TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
//           },
//         ),
//       ),
//       home: const HomeScreen(),
//     );
//   }
// }

