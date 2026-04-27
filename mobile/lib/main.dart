import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/solicitud_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const SosGoApp());
}

class SosGoApp extends StatelessWidget {
  const SosGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SolicitudProvider()),
      ],
      child: MaterialApp(
        title          : 'SOS Go',
        debugShowCheckedModeBanner: false,
        theme          : _buildTheme(),
        home           : const _SplashRouter(),
      ),
    );
  }

  ThemeData _buildTheme() => ThemeData(
    useMaterial3    : true,
    colorScheme     : ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    textTheme       : Typography.material2021().black.apply(fontFamily: 'Poppins'),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme     : const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation      : 0,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border           : OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder    : OutlineInputBorder(borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2)),
    ),
  );
}

// Decide si mostrar Login o Home segun la sesion guardada
class _SplashRouter extends StatefulWidget {
  const _SplashRouter();

  @override
  State<_SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<_SplashRouter> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().verificarSesion();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return switch (auth.status) {
      AuthStatus.unknown         => const _SplashScreen(),
      AuthStatus.authenticated   => const HomeScreen(),
      AuthStatus.unauthenticated => const LoginScreen(),
    };
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.emergency, color: Colors.white, size: 80),
          SizedBox(height: 16),
          Text('SOS Go',
            style: TextStyle(color: Colors.white, fontSize: 36,
              fontWeight: FontWeight.w900, letterSpacing: 2)),
          SizedBox(height: 32),
          CircularProgressIndicator(color: Colors.white70, strokeWidth: 2),
        ]),
      ),
    );
  }
}
