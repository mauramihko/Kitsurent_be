import 'package:flutter/material.dart';
import 'registerpage.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Palet warna Cream & Cokelat Hangat (Aesthetic Kitsune)
    const Color creamBackground = Color(0xFFFDF8F0);
    const Color darkBrownText = Color(0xFF3E2723);
    const Color accentTerracotta = Color(0xFFD96B43);

    return Scaffold(
      backgroundColor: creamBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 1. Foto Gede di Tengah (Ambil dari assets YAML)
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    // Efek bayangan lembut biar fotonya kelihatan timbul
                    boxShadow: [
                      BoxShadow(
                        color: darkBrownText.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.asset(
                      'assets/images/image1.png', // Path sesuai pubspec.yaml
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // 2. Tulisan KitsuRent di Bawah Foto
                const Text(
                  'KitsuRent',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: darkBrownText,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 8),

                // Subjudul singkat biar makin manis
                Text(
                  'Sewa Kostum Cosplay & Adat Jadi Lebih Mudah',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: darkBrownText.withOpacity(0.7),
                  ),
                ),

                const SizedBox(height: 48),

                // 3. Tombol Masuk (Opsional, buat pindah ke halaman Login/Home)
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterPage(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentTerracotta,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      'Mulai Jelajahi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}