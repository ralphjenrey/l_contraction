import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'bloc/contraction_bloc.dart';
import 'bloc/contraction_event.dart';
import 'repository/contraction_repository.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'services/update_service.dart';
import 'services/admob_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  // Initialize AdMob
  await AdMobService.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AdMobService _adMobService = AdMobService();

  @override
  void initState() {
    super.initState();
    // Check for updates when app starts
    _checkForUpdates();
    // Load first interstitial ad
    _adMobService.loadInterstitialAd();
  }

  Future<void> _checkForUpdates() async {
    // Small delay to ensure app is fully initialized
    await Future.delayed(const Duration(seconds: 2));
    await UpdateService.checkForUpdate();
  }

  @override
  void dispose() {
    _adMobService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ContractionBloc(ContractionRepository())..add(const LoadContractions()),
      child: MaterialApp(
        title: 'Contraction Timer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
