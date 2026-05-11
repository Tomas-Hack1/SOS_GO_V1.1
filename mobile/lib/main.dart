import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/auth_paramedico_provider.dart';
import 'core/providers/solicitud_provider.dart';
import 'core/providers/paramedico_solicitud_provider.dart';
import 'widgets/sos_logo.dart';
import 'core/storage/app_storage.dart';
import 'features/auth/role_selection_screen.dart';
import 'features/home/home_screen.dart';
import 'features/paramedico/home_paramedico_screen.dart';
import 'core/constants/globals.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");
  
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
        ChangeNotifierProvider(create: (_) => AuthParamedicoProvider()),
        ChangeNotifierProvider(create: (_) => SolicitudProvider()),
        ChangeNotifierProvider(create: (_) => ParamedicoSolicitudProvider()),
      ],
      child: MaterialApp(
        navigatorKey             : navigatorKey,
        title                    : 'SOS Go',
        debugShowCheckedModeBanner: false,
        theme                    : _buildTheme(),
        home                     : const _SplashRouter(),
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
      border      : OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2)),
    ),
  );
}

class _SplashRouter extends StatefulWidget {
  const _SplashRouter();

  @override
  State<_SplashRouter> createState() => _SplashRouterState();
}

class _SplashRouterState extends State<_SplashRouter> {
  bool _loading = true;
  Widget? _destination;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveSession());
  }

  Future<void> _resolveSession() async {
    // Leer providers antes de cualquier await para evitar uso de context tras gap asíncrono
    final paramAuth   = context.read<AuthParamedicoProvider>();
    final usuarioAuth = context.read<AuthProvider>();

    final loggedIn = await AppStorage.isLoggedIn();

    if (!loggedIn) {
      setState(() {
        _destination = const RoleSelectionScreen();
        _loading     = false;
      });
      return;
    }

    final userType = await AppStorage.getUserType();

    if (userType == 'paramedico') {
      await paramAuth.verificarSesion();
      if (!mounted) return;
      setState(() {
        _destination = paramAuth.status == ParamedicoAuthStatus.authenticated
            ? const HomeParamedicoScreen()
            : const RoleSelectionScreen();
        _loading = false;
      });
    } else {
      await usuarioAuth.verificarSesion();
      if (!mounted) return;
      setState(() {
        _destination = usuarioAuth.status == AuthStatus.authenticated
            ? const HomeScreen()
            : const RoleSelectionScreen();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const _SplashScreen();
    return _destination!;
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
          SosLogo(size: 100),
          SizedBox(height: 20),
          Text('SOS Go',
            style: TextStyle(
              fontFamily  : 'Poppins',
              color       : Colors.white,
              fontSize    : 36,
              fontWeight  : FontWeight.w900,
              letterSpacing: 2,
            )),
          SizedBox(height: 32),
          CircularProgressIndicator(color: Colors.white70, strokeWidth: 2),
        ]),
      ),
    );
  }
}
