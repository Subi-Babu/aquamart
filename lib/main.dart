import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'models/app_user.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/order_provider.dart';
import 'providers/service_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/dealer_pending_screen.dart';
import 'screens/auth/unified_auth_screen.dart';
import 'screens/customer/customer_shell.dart';
import 'screens/dealer/dealer_shell.dart';
import 'screens/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final themeProvider = ThemeProvider();
  await themeProvider.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => CatalogProvider()..init()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
      ],
      child: const AquaMartApp(),
    ),
  );
}

class AquaMartApp extends StatelessWidget {
  const AquaMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProv = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final isDealer = auth.user?.isDealer ?? false;

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, _) {
        return MaterialApp(
          title: 'AquaMart',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(isDealer: isDealer),
          darkTheme: AppTheme.darkTheme(isDealer: isDealer),
          themeMode: themeProv.themeMode,
          home: const _RoleRouter(),
        );
      },
    );
  }
}

class _RoleRouter extends StatelessWidget {
  const _RoleRouter();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    // Bind Firestore orders & service bookings whenever logged-in user changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      context.read<OrderProvider>().bindUser(user?.uid);
      context.read<ServiceProvider>().bindUser(user?.uid);
    });

    if (auth.isBootstrapping) {
      return const SplashScreen();
    }

    if (user == null) {
      return const UnifiedAuthScreen();
    }

    if (user.role == UserRole.dealer) {
      if (user.dealerStatus != DealerStatus.approved) {
        return DealerPendingScreen(user: user);
      }
      return const DealerShell();
    }

    return const CustomerShell();
  }
}
