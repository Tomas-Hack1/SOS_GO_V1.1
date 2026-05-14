import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/paramedic_provider.dart';
import 'core/providers/solicitud_provider.dart';
import 'features/paramedic/paramedic_shell.dart';
import 'features/splash/profile_selection_screen.dart';
import 'features/user/user_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor         : Colors.transparent,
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
        ChangeNotifierProvider(create: (_) => ParamedicProvider()),
      ],
      child: MaterialApp(
        title                  : 'SOS Go',
        debugShowCheckedModeBanner: false,
        theme                  : _buildTheme(),
        home                   : const _SplashRouter(),
      ),
    );
  }

  ThemeData _buildTheme() => ThemeData(
    useMaterial3       : true,
    colorScheme        : ColorScheme.fromSeed(
      seedColor : AppColors.primary,
      brightness: Brightness.light,
    ),
    fontFamily         : 'Poppins',
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme        : const AppBarTheme(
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
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide  : const BorderSide(color: AppColors.primary, width: 2)),
    ),
  );
}

// ── Router inicial ────────────────────────────────────────────────────────────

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
      AuthStatus.unauthenticated => const ProfileSelectionScreen(),
      AuthStatus.authenticated   => _homeForRole(auth.usuario?.rol),
    };
  }

  /// Enruta al shell correcto según el rol del usuario
  Widget _homeForRole(String? rol) {
    if (rol == 'paramedico' || rol == 'paramédico') {
      return const ParamedicShell();
    }
    return const UserShell();
  }
}

// ── Pantalla de carga ─────────────────────────────────────────────────────────

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.medical_services, color: Color(0xFF9575CD), size: 72),
          SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('SOS',
              style: TextStyle(
                fontFamily: 'Poppins', fontSize: 40, fontWeight: FontWeight.w900,
                color: Colors.white, letterSpacing: 2)),
            Text('GO',
              style: TextStyle(
                fontFamily: 'Poppins', fontSize: 40, fontWeight: FontWeight.w900,
                color: Color(0xFF76C442), letterSpacing: 2)),
          ]),
          SizedBox(height: 32),
          CircularProgressIndicator(color: Colors.white54, strokeWidth: 2),
        ]),
      ),
    );
  }
}
