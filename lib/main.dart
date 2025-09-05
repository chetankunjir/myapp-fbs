import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/mobile_number_login_screen.dart';
import 'screens/auth/otp_verification_screen.dart';
import 'screens/auth/complete_profile_screen.dart';
import 'screens/auth/permission_request_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/map/map_view_screen.dart';
import 'screens/profile/profile_page.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/posting/property_posting_choice_screen.dart';
import 'screens/posting/plot_posting_form.dart';
import 'screens/posting/jv_posting_form.dart';
import 'screens/property_details_screen.dart';
import 'package:myapp/models/user_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const PropertyGuruApp(),
    ),
  );
}

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setSystemTheme() {
    _themeMode = ThemeMode.system;
    notifyListeners();
  }
}

final GoRouter _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const SplashScreen();
      },
    ),
    GoRoute(
      path: '/login',
      builder: (BuildContext context, GoRouterState state) {
        return const MobileNumberLoginScreen();
      },
    ),
    GoRoute(
      path: '/otp_verification',
      builder: (BuildContext context, GoRouterState state) {
        final String verificationId = state.extra as String;
        final String phoneNumber = state.uri.queryParameters['phoneNumber']!;
        return OtpVerificationScreen(
          verificationId: verificationId,
          phoneNumber: phoneNumber,
        );
      },
    ),
    GoRoute(
      path: '/complete_profile',
      builder: (BuildContext context, GoRouterState state) {
        return const CompleteProfileScreen();
      },
    ),
    GoRoute(
      path: '/request_permissions',
      builder: (BuildContext context, GoRouterState state) {
        return const PermissionRequestScreen();
      },
    ),
    GoRoute(
      path: '/home',
      builder: (BuildContext context, GoRouterState state) {
        return const HomeScreen();
      },
    ),
    GoRoute(
      path: '/home/map',
      builder: (BuildContext context, GoRouterState state) {
        return const MapViewScreen();
      },
    ),
    GoRoute(
      path: '/profile',
      builder: (BuildContext context, GoRouterState state) {
        return const ProfilePage();
      },
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (BuildContext context, GoRouterState state) {
        final UserProfile userProfile = state.extra as UserProfile;
        return EditProfileScreen(userProfile: userProfile);
      },
    ),
    GoRoute(
      path: '/post_property_choice',
      builder: (BuildContext context, GoRouterState state) {
        return const PropertyPostingChoiceScreen();
      },
    ),
    GoRoute(
      path: '/post_property/plot',
      builder: (BuildContext context, GoRouterState state) {
        return const PlotPostingForm();
      },
    ),
    GoRoute(
      path: '/post_property/jv',
      builder: (BuildContext context, GoRouterState state) {
        return const JVPostingForm();
      },
    ),
    GoRoute(
      path: '/property_details',
      builder: (BuildContext context, GoRouterState state) {
        final Map<String, dynamic> args = state.extra as Map<String, dynamic>;
        final String propertyId = args['propertyId'];
        final PropertyType propertyType = PropertyType.values.byName(args['propertyType'] as String);
        return PropertyDetailsScreen(
          propertyId: propertyId,
          propertyType: propertyType,
        );
      },
    ),
  ],
);

class PropertyGuruApp extends StatelessWidget {
  const PropertyGuruApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primarySeedColor = Color(0xFF4CAF50);

    final TextTheme appTextTheme = TextTheme(
      displayLarge: GoogleFonts.poppins(fontSize: 57, fontWeight: FontWeight.bold, color: Colors.black87),
      titleLarge: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black87),
      bodyMedium: GoogleFonts.openSans(fontSize: 14, color: Colors.black87),
      labelLarge: GoogleFonts.openSans(fontSize: 14, fontWeight: FontWeight.w600),
    );

    final ThemeData lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySeedColor,
        brightness: Brightness.light,
      ),
      textTheme: appTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        titleTextStyle: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
        elevation: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: primarySeedColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData( // Changed CardTheme to CardThemeData
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        shadowColor: Colors.grey.withAlpha(50),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        hintStyle: GoogleFonts.openSans(color: Colors.grey[600]),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primarySeedColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );

    final ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySeedColor,
        brightness: Brightness.dark,
      ),
      textTheme: appTextTheme.apply(bodyColor: Colors.white70, displayColor: Colors.white),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[900],
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        elevation: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.black,
          backgroundColor: primarySeedColor.withAlpha((255 * 0.8).round()),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData( // Changed CardTheme to CardThemeData
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
        shadowColor: Colors.black.withAlpha(100),
        color: Colors.grey[850],
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[800],
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        hintStyle: GoogleFonts.openSans(color: Colors.grey[400]),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primarySeedColor.withAlpha((255 * 0.8).round()),
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp.router(
          title: 'PropertyGuru',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeProvider.themeMode,
          routerConfig: _router,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
