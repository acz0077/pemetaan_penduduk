import 'package:flutter/material.dart';
import 'package:pemetaan_kelurahan/phone_auth_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://fmbrzeormrowoeeoneie.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZtYnJ6ZW9ybXJvd29lZW9uZWllIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMyMzU5MTksImV4cCI6MjA3ODgxMTkxOX0._tur16NcmPEGEe6dlBwqIqafNApy4YpKpsKmutLbgvw',
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Phone OTP Auth',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: PhoneAuthScreen(),
    );
  }
}
