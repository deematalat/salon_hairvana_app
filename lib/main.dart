import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/widgets/error_boundary.dart';
import 'core/services/theme_service.dart';
import 'core/services/auth_handler.dart';
import 'core/services/stripe_service.dart';
import 'core/services/firebase_messaging_service.dart';
import 'core/utils/crash_prevention.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'firebase_options.dart';


// Global providers
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, AppThemeMode>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<AppThemeMode> {
  ThemeModeNotifier() : super(AppThemeMode.system) {
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final savedMode = await ThemeService.loadThemeMode();
    state = savedMode;
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    await ThemeService.saveThemeMode(mode);
    state = mode;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Initialize Firebase Messaging
  await CrashPrevention.safeExecute(
    () => FirebaseMessagingService().initialize(),
    context: 'Firebase Messaging initialization',
    logErrors: true,
  );
  
  // Set up global error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    // Log to crash reporting service in production
    print('Flutter Error: ${details.exception}');
  };
  
  // Handle platform errors
  PlatformDispatcher.instance.onError = (error, stack) {
    print('Platform Error: $error');
    return true;
  };
  
  // Adjust image cache for smoother scrolling with many thumbnails
  PaintingBinding.instance.imageCache.maximumSize = 200;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 80 << 20; // ~80 MB
  
  // Initialize Stripe with error handling
  await CrashPrevention.safeExecute(
    () => StripeService.init(),
    context: 'Stripe initialization',
    logErrors: true,
  );
  
  runApp(
    const ProviderScope(
      child: HairvanaApp(),
    ),
  );
}

class HairvanaApp extends ConsumerWidget {
  const HairvanaApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    
    return ErrorBoundary(
      onError: () {
        // Log the error and potentially send to analytics
        // Error handling for production
      },
      child: MaterialApp(
        navigatorKey: AuthHandler.navigatorKey,
        title: 'Hairvana Salon Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _getThemeMode(themeMode, context),
        home: const SplashScreen(),
      ),
    );
  }

  ThemeMode _getThemeMode(AppThemeMode userThemeMode, BuildContext context) {
    if (userThemeMode == AppThemeMode.system) {
      return ThemeService.isSystemDarkMode(context) ? ThemeMode.dark : ThemeMode.light;
    }
    return userThemeMode == AppThemeMode.dark ? ThemeMode.dark : ThemeMode.light;
  }
}
