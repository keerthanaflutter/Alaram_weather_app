import 'package:alaramapp/view_model/alaram_provider.dart';
import 'package:alaramapp/view_model/weather_provider.dart';
import 'package:alaramapp/view/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {

  runApp(
      MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (context) => WeatherProvider()),
            ChangeNotifierProvider(create: (_) => AlarmProvider()),
          ],
          child: const MyApp())
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      //title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home:  SplashScreen(),
    );
  }
}
