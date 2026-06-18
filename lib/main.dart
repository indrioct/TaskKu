import 'package:flutter/material.dart'; //UI Flutter(widget,button, dll)
import 'package:firebase_core/firebase_core.dart'; // Koneksi ke Firebase
import 'package:task_ku/splash_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart'; // konfigurasi firebase otomatis (hasil flutterfire CLI)

void main() async { //titik awal aplikasi
  WidgetsFlutterBinding.ensureInitialized(); // inisialisasi Flutter

  await Firebase.initializeApp( // inisialisasi firebase
    options: DefaultFirebaseOptions.currentPlatform, 
  );

  await initializeDateFormatting('id_ID', null); // set format tanggal indonesia

  runApp(const MyApp()); // menjalankan root widget aplikasi
}

class MyApp extends StatelessWidget { 
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) { //kerangka aplikasi
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskKu',
      home: const SplashScreen(),
    );
  }
}