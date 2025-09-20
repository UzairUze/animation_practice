// main.dart
import 'package:animation_practice/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // iPhone X design size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Animated Auth',
          theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Segoe UI'),
          home: AnimatedLoginScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
