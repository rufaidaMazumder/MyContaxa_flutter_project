import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'pages/splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zvfwpuwyflrxfjcrcnlu.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp2ZndwdXd5ZmxyeGZqY3Jjbmx1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTczNTk0MTMsImV4cCI6MjA3MjkzNTQxM30.5ZXlOFHQ7rfl_7XvfZP-o5Kt_bxW6P-st-IhY18Noho',
  );

  runApp(const MyConnexa());
}

class MyConnexa extends StatelessWidget {
  const MyConnexa({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyConnexa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const SplashScreen(),
    );
  }
}
