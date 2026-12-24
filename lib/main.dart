import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/color_constants.dart';
import 'core/di/injector.dart';
import 'presentation/splash/splash_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: ColorConstants.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  await initializeDependencies();
  runApp(const DaakBeeApp());
}

class DaakBeeApp extends StatelessWidget {
  const DaakBeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppConstants.globalNavKey,
      scaffoldMessengerKey: AppConstants.scaffoldMessengerKey,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: ColorConstants.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: SafeArea(
          left: false,
          right: false,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      debugShowCheckedModeBanner: false,
      title: 'DaakBee',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: ColorConstants.dootxOrange,
        scaffoldBackgroundColor: ColorConstants.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ColorConstants.dootxOrange,
          primary: ColorConstants.dootxOrange,
        ),
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: ColorConstants.dootxOrange,
        ),
        textTheme: GoogleFonts.albertSansTextTheme(),
        fontFamily: GoogleFonts.albertSans().fontFamily,
      ),
      home: const SplashView(),
    );
  }
}
