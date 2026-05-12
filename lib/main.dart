import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'database/database_helper.dart';
import 'screens/login_screen.dart';

/// Entry point aplikasi.
///
/// - Mengaktifkan binding Flutter (wajib untuk init async sebelum runApp)
/// - Inisialisasi locale tanggal Indonesia (id_ID)
/// - Inisialisasi database SQLite
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supaya DateFormat(locale: 'id_ID') bisa digunakan.
  await initializeDateFormatting('id_ID', null);

  // Pastikan DB sudah siap sebelum UI jalan.
  await DatabaseHelper.instance.initDb();

  runApp(const NusaScheduleApp());
}

/// Root widget aplikasi.
class NusaScheduleApp extends StatelessWidget {
  const NusaScheduleApp({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF00897B);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NusaSchedule',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          surfaceTintColor: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
      ),
      // Halaman pertama: Login.
      home: const LoginScreen(),
    );
  }
}
