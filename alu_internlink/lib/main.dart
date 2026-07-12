import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
// Firebase imports — uncomment once google-services.json is added:
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';

import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/opportunity_provider.dart';
import 'providers/application_provider.dart';
import 'providers/bookmark_provider.dart';
import 'providers/startup_provider.dart';
import 'screens/splash/splash_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════
//  MAIN — Firebase initialization
//  ─────────────────────────────────────────────────────────────────────────
//  TO ENABLE LIVE FIREBASE:
//  1. Run: flutterfire configure   (installs firebase_options.dart)
//  2. Download google-services.json → android/app/
//  3. Uncomment the two Firebase import lines above
//  4. Uncomment WidgetsFlutterBinding.ensureInitialized() and
//     await Firebase.initializeApp(...) lines below
// ═══════════════════════════════════════════════════════════════════════════
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Firebase init (uncomment for live backend) ──────────────────────────
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  runApp(const ALUInternLinkApp());
}

class ALUInternLinkApp extends StatelessWidget {
  const ALUInternLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => OpportunityProvider()..init()),
        ChangeNotifierProvider(create: (_) => ApplicationProvider()),
        ChangeNotifierProvider(create: (_) => BookmarkProvider()),
        ChangeNotifierProvider(create: (_) => StartupProvider()),
      ],
      child: MaterialApp(
        title: 'ALU InternLink',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
