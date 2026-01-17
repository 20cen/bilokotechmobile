import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';

import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'services/deep_link_service.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Orientation portrait uniquement
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Couleur de la barre de statut
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  
  runApp(const BilokosApp());
}

class BilokosApp extends StatefulWidget {
  const BilokosApp({super.key});

  @override
  State<BilokosApp> createState() => _BilokosAppState();
}

class _BilokosAppState extends State<BilokosApp> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  
  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }
  
  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();
    
    // Récupérer le lien initial (app lancée via deep link)
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        DeepLinkService.handleDeepLink(initialLink.toString(), navigatorKey);
      }
    } catch (e) {
      print('Erreur lien initial: $e');
    }
    
    // Écouter les liens entrants (app déjà ouverte)
    _linkSubscription = _appLinks.uriLinkStream.listen((Uri uri) {
      DeepLinkService.handleDeepLink(uri.toString(), navigatorKey);
    }, onError: (err) {
      print('Erreur deep link: $err');
    });
  }
  
  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: ThemeData(
        primaryColor: AppConstants.primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppConstants.primaryColor,
          primary: AppConstants.primaryColor,
          secondary: AppConstants.accentColor,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}