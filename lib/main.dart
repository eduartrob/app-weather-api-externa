import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodel/weather_viewmodel.dart';
import 'view/weather_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // ViewModel injection using Provider for MVVM pattern
      create: (_) => WeatherViewModel(),
      child: MaterialApp(
        title: 'Clima App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          fontFamily: 'Roboto',
        ),
        home: const WeatherView(),
      ),
    );
  }
}
