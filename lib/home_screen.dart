import 'package:flutter/material.dart';
import 'package:pemetaan_kelurahan/phone_auth_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatelessWidget {
  final String userId;
  const HomeScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Screen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => PhoneAuthScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Center(child: Text('Welcome, User ID: $userId')),
    );
  }
}
