import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // check login user

import 'login_page.dart';
import 'dashboard_page.dart';

class AuthChecker extends StatelessWidget {
  const AuthChecker({super.key});

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser; // ambil data user yang sedang login di firebase

    //jika user sudah login
    if (user != null) {
      return const DashboardPage(); //  diarahkan ke dashboard
    } else { // jika user blm login
      return const LoginPage(); // di arahkan ke hal login
    }
  }
}
