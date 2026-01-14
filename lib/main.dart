import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'l10n/app_localizations.dart';
import 'models/water_intake.dart';
import 'models/daily_record.dart';
import 'models/user_settings.dart';
import 'providers/water_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/main_screen.dart';
import 'utils/app_theme.dart';
import 'services/notification_service.dart';
import 'services/ad_service.dart';
import 'services/purchase_service.dart';

late SettingsProvider settingsProvider;
late WaterProvider waterProvider;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive Adapters
  Hive.registerAdapter(WaterTypeAdapter());
  Hive.registerAdapter(WaterIntakeAdapter());
  Hive.registerAdapter(DailyRecordAdapter());
  Hive.registerAdapter(WaterUnitAdapter());
  Hive.registerAdapter(UserSettingsAdapter());

  // Initialize notification service
  await NotificationService().init();

  // Initialize AdMob
  await AdService().init();

  // Initialize In-App Purchase
  await PurchaseService().init();

  // Initialize providers
  settingsProvider = SettingsProvider();
  await settingsProvider.init();

  // Set premium status in AdService based on saved settings
  AdService().setPremiumStatus(settingsProvider.isPremium);

  // Listen for purchase status changes
  PurchaseService().premiumStatusStream.listen((isPremium) {
    settingsProvider.setPremium(isPremium);
    AdService().setPremiumStatus(isPremium);
  });

  waterProvider = WaterProvider();
  await waterProvider.init();
  waterProvider.setDailyGoal(settingsProvider.dailyGoal);

  // Add demo data for screenshots - REMOVE AFTER SCREENSHOTS
  await waterProvider.addDemoData();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Force dark status bar icons for light background (screenshots)
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // Dark icons for light background
    statusBarBrightness: Brightness.light, // iOS: light background = dark icons
  ));

  runApp(const HydroReminderApp());
}

class HydroReminderApp extends StatefulWidget {
  const HydroReminderApp({super.key});

  @override
  State<HydroReminderApp> createState() => _HydroReminderAppState();
}

class _HydroReminderAppState extends State<HydroReminderApp> {
  @override
  void initState() {
    super.initState();
    // Request ATT after the first frame is rendered (Apple requirement)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAttAndAds();
    });
  }

  Future<void> _initializeAttAndAds() async {
    // Wait for UI to be fully visible before showing ATT dialog
    await Future.delayed(const Duration(milliseconds: 500));
    await AdService().requestAttAndLoadAds();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: waterProvider),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'Hydro Reminder',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light, // Force light mode for screenshots
            locale: settings.appLocale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}
