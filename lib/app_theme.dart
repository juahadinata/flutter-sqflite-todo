// lib/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._(); // Konstruktor privat untuk mencegah instansiasi

  static const _seedColor = Color(0xFF1D9E75);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    // useMaterail3 adalah flag yang mengaktifkan penggunaan Material Design 3 di seluruh aplikasi.
    // Dengan mengatur useMaterial3 ke true, kita bisa memanfaatkan fitur-fitur baru dan gaya desain yang diperkenalkan dalam Material Design 3,
    // seperti warna yang lebih dinamis, bentuk yang lebih modern, dan komponen yang diperbarui.
    // Ini membantu kita untuk memberikan tampilan yang lebih segar dan konsisten dengan tren desain terbaru di aplikasi kita.
    colorScheme: ColorScheme.fromSeed(
      // colorScheme adalah bagian penting dari tema yang menentukan palet warna utama yang digunakan di seluruh aplikasi.
      // Dengan menggunakan ColorScheme.fromSeed, kita bisa menghasilkan skema warna yang konsisten dan harmonis berdasarkan satu warna utama (seed color).
      // Ini memudahkan kita untuk menciptakan tampilan yang kohesif dan menarik secara visual,
      // karena semua warna dalam aplikasi akan dihasilkan dari satu sumber warna utama, sehingga menjaga keselarasan desain.
      seedColor: _seedColor,
      brightness: Brightness.light,
    ),
    cardTheme: CardThemeData(
      // cardTheme digunakan untuk mengatur tampilan default dari widget Card di seluruh aplikasi.
      // Dengan mengatur elevation ke 0, kita memberikan tampilan yang lebih datar dan modern pada kartu,
      // tanpa bayangan yang biasanya terkait dengan elevation yang lebih tinggi.
      // Kita juga mengatur shape untuk memberikan border radius yang lebih lembut
      // dan menambahkan border dengan warna abu-abu muda untuk memberikan sedikit definisi pada
      // kartu tanpa membuatnya terlalu mencolok.
      // Dengan cara ini, kita bisa menciptakan tampilan kartu yang bersih, modern,
      // dan sesuai dengan estetika Material Design 3.
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      // inputDecorationTheme digunakan untuk mengatur tampilan default dari widget InputDecoration di seluruh aplikasi.
      // Dengan mengatur border ke OutlineInputBorder, kita memberikan tampilan yang lebih modern pada kotak input,
      // dengan sudut yang melengkung dan border dengan warna abu-abu muda.
      // Kita juga mengatur filled ke true untuk memberikan warna latar belakang pada kotak input,
      // dan fillColor untuk menentukan warna latar belakang tersebut.
      // Dengan cara ini, kita bisa menciptakan tampilan kotak input yang konsisten
      // dan menarik secara visual, sesuai dengan estetika Material Design 3.
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    chipTheme: const ChipThemeData(
      // chipTheme digunakan untuk mengatur tampilan default dari widget Chip di seluruh aplikasi.
      // Dengan mengatur showCheckmark ke false, kita menonaktifkan tampilan tanda centang pada chip yang dipilih,
      // memberikan tampilan yang lebih sederhana dan bersih.
      // Kita juga mengatur padding untuk memberikan ruang yang cukup di dalam chip,
      // sehingga teks atau konten di dalamnya tidak terlalu rapat dengan tepi chip.
      // Dengan cara ini, kita bisa menciptakan tampilan chip yang lebih modern
      // dan sesuai dengan estetika Material Design 3.
      showCheckmark: false,
      padding: EdgeInsets.symmetric(horizontal: 4),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      // floatingActionButtonTheme digunakan untuk mengatur tampilan default dari widget FloatingActionButton di seluruh aplikasi.
      // Dengan mengatur backgroundColor ke warna utama (seed color), kita memberikan tampilan yang konsisten
      // dan mencolok pada tombol aksi mengambang, sehingga mudah dikenali oleh
      // pengguna sebagai elemen interaktif utama.
      // Kita juga mengatur foregroundColor ke putih untuk memastikan bahwa ikon
      // atau teks di dalam tombol memiliki kontras yang baik dengan latar belakang, sehingga mudah dibaca dan dikenali.
      // Selain itu, kita mengatur shape dengan RoundedRectangleBorder dan borderRadius yang cukup besar
      // untuk memberikan tampilan yang lebih modern dan berbeda dari tombol aksi mengambang tradisional
      // yang biasanya berbentuk lingkaran. Dengan cara ini,
      // kita bisa menciptakan tampilan tombol aksi mengambang yang lebih unik dan sesuai dengan estetika Material Design 3.
      backgroundColor: _seedColor,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFF2A2A2A)),
      ),
    ),
    scaffoldBackgroundColor: const Color(0xFF111111),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF2E2E2E)),
      ),
      filled: true,
      fillColor: const Color(0xFF1A1A1A),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    chipTheme: const ChipThemeData(
      showCheckmark: false,
      padding: EdgeInsets.symmetric(horizontal: 4),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _seedColor,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  );
}
