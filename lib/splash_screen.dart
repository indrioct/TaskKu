import 'package:flutter/material.dart';
import 'dart:async'; //timer
import 'auth_checker.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() { //langsung jalan saat halaman dibuka
    super.initState();

    Timer(const Duration(seconds: 1), () {
      Navigator.pushReplacement( // pindah ke hal login, jd user tdk bisa back ke splash
        context,
        MaterialPageRoute(
          builder: (context) => const AuthChecker(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FF),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                  color: Colors.blue.withOpacity(0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.assignment_turned_in_rounded,
                color: Colors.blue,
                size: 70,
                ),
            ),
            const SizedBox(height: 25),
            const Text(
              'TaskKu',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Kelola Tugasmu Lebih Efektif',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
