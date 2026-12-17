import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart' hide SearchController;
import 'package:living_way/controllers/controllers.dart';
import 'package:living_way/core/core.dart';
import 'package:living_way/screens/AuthScreens/Forms/forgot_password_form.dart';
import 'package:living_way/screens/screens.dart';
import 'package:provider/provider.dart';

class LivingWayApp extends StatefulWidget {
  const LivingWayApp({super.key});

  @override
  State<LivingWayApp> createState() => _LivingWayAppState();
}

class _LivingWayAppState extends State<LivingWayApp>
    with SingleTickerProviderStateMixin {
  late final LayoutController _layoutController;

  @override
  void initState() {
    super.initState();
    _layoutController = LayoutController(vsync: this);
  }

  @override
  void dispose() {
    _layoutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LocalizationController>(
          create: (_) => LocalizationController(),
        ),
        ChangeNotifierProvider<AuthController>(create: (_) => AuthController()),
        ChangeNotifierProvider<LayoutController>.value(
            value: _layoutController),
        ChangeNotifierProvider<ContentController>(
            create: (_) => ContentController()),
        ChangeNotifierProvider<ProfileController>(
            create: (_) => ProfileController()),
        ChangeNotifierProvider<ThemeController>(
            create: (_) => ThemeController()),
        ChangeNotifierProvider<NotificationController>(
            create: (_) => NotificationController()),
        ChangeNotifierProvider<ActivityController>(
            create: (_) => ActivityController()),
        ChangeNotifierProvider<DevotionController>(
            create: (_) => DevotionController()),
        ChangeNotifierProvider<BibleController>(
            create: (_) => BibleController()),
        ChangeNotifierProvider<TransactionController>(
          create: (_) => TransactionController(),
        ),
        ChangeNotifierProvider<SearchController>(
          create: (_) => SearchController(),
        )
      ],
      child: Consumer<LocalizationController>(
          builder: (context, localizationController, _) {
        return FutureBuilder(
            future: localizationController.isInitialized
                ? null
                : localizationController.init(),
            builder: (context, asyncSnapshot) {
              return EasyLocalization(
                supportedLocales: localizationController.supportedLocales,
                path: 'assets/translations',
                fallbackLocale: localizationController.supportedLocales.first,
                assetLoader: localizationController.loader,
                saveLocale: true,
                child: Consumer<AuthController>(
                    builder: (context, authController, _) {
                  final profileController =
                      Provider.of<ProfileController>(context);
                  final layoutController =
                      Provider.of<LayoutController>(context);
                  final themeController = Provider.of<ThemeController>(context);
                  final bibleController = Provider.of<BibleController>(context);
                  final devotionController =
                      Provider.of<DevotionController>(context);

                  layoutController.init(this, bibleController).then((_) {
                    // ignore: use_build_context_synchronously
                    devotionController.init();
                  });

                  Provider.of<ContentController>(context);
                  Provider.of<NotificationController>(context);
                  Provider.of<ActivityController>(context);
                  Provider.of<TransactionController>(context);

                  authController.setProfileController = profileController;
                  bibleController.setLayoutController = layoutController;

                  return !layoutController.showSplashScreen
                      ? MaterialApp(
                          navigatorKey: UIService.navigatorKey,
                          navigatorObservers: [
                            FirebaseAnalyticsObserver(
                                analytics: FirebaseAnalytics.instance)
                          ],
                          scaffoldMessengerKey: UIService.messengerKey,
                          debugShowCheckedModeBanner: false,
                          title: 'Living Way',
                          localizationsDelegates: context.localizationDelegates,
                          supportedLocales: context.supportedLocales,
                          locale: context.locale,
                          theme: ThemeData(
                              colorScheme: ColorScheme.fromSeed(
                                  seedColor:
                                      AppTheme(Brightness.light).primaryColor,
                                  brightness: Brightness.light),
                              useMaterial3: true),
                          darkTheme: ThemeData(
                              colorScheme: ColorScheme.fromSeed(
                                  seedColor:
                                      AppTheme(Brightness.dark).primaryColor,
                                  brightness: Brightness.dark),
                              useMaterial3: true),
                          themeMode: themeController.themeMode,
                          home: const HomeScreen(),
                          routes: {
                            '/intro': (context) => const IntroScreen(),
                            '/login': (context) => const LoginScreen(),
                            '/signup': (context) => const SignupScreen(),
                            '/home': (context) => const HomeScreen(),
                            '/search': (context) => const SearchScreen(),
                            '/settings': (context) =>
                                const GeneralSettingsScreen(),
                            '/profile': (context) =>
                                const ProfileSettingsScreen(),
                            '/contacts': (context) => const ContactsScreen(),
                            '/about': (context) => const AboutScreen(),
                            '/donation': (context) => const GiveScreen(),
                            '/notifications': (context) =>
                                const NotificationScreen(),
                            '/forgot-password': (context) =>
                                const ForgotPasswordForm(),
                            '/devotional-calendar': (context) =>
                                const DevotionalCalendarScreen(),
                          })
                      : MaterialApp(
                          debugShowCheckedModeBanner: false,
                          navigatorObservers: [
                            FirebaseAnalyticsObserver(
                                analytics: FirebaseAnalytics.instance)
                          ],
                          home: SplashScreen(context));
                }),
              );
            });
      }),
    );
  }
}
