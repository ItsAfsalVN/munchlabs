import 'package:flutter/material.dart';
import 'package:munchlabs/screens/splash_screen.dart';

void main(List<String> args) {
  runApp(App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme(
          brightness: Brightness.dark,
          primary: const Color(0xff0a0a0c),
          onPrimary: Colors.white,
          secondary: const Color(0xff1D1D1D),
          onSecondary: Colors.white,
          tertiary: const Color(0xffDCB754),
          onTertiary: Colors.black,
          error: Colors.red,
          onError: Colors.white,
          surface: const Color(0xff1D1D1D),
          onSurface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xff0a0a0c),
      ),
      home: const SplashScreen(),
    );
  }
}
