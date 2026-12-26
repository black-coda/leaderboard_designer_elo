import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'walking_app/core/theme.dart';
import 'walking_app/demo_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    ),
  );
  runApp(const WalkingDemoApp());
}

class WalkingDemoApp extends StatelessWidget {
  const WalkingDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Walk Together',
      debugShowCheckedModeBanner: false,
      theme: buildWalkingTheme(),
      home: const DemoScreen(),
    );
  }
}
