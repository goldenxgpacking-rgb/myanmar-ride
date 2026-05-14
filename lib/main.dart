import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'providers/ride_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const YTSTaxiApp());
}

class YTSTaxiApp extends StatelessWidget {
  const YTSTaxiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RideProvider(),
      child: MaterialApp(
        title: 'YTS - Yangon Taxi Service',
        debugShowCheckedModeBanner: false,
        theme: YTSTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
