import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'app/bindings/app_binding.dart';
import 'app/theme/app_theme.dart';
import 'app/views/calculator_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait only for clean mobile feel
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Full immersive — hide status + nav bar for calculator feel
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0C0C18),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TI84 Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialBinding: AppBinding(),
      home: const CalculatorView(),
    );
  }
}
