import 'package:flutter/material.dart';
import 'dart:ui'; // Wajib di-import untuk efek blur kaca (BackdropFilter)
import 'login_screen.dart';
import 'catalog_screen.dart'; // Tambahan import untuk halaman Katalog

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020C1B),
      body: Stack(
        children: [
          // 1. BACKGROUND IMAGE (Langsung dari URL Web aslimu)
          Positioned.fill(
            child: Image.network(
              'https://i.pinimg.com/1200x/54/a8/6a/54a86a4580f44aefb4e887ddb53f92b6.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          // 2. OVERLAY LAYERS (Gradasi gelap agar teks terbaca)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.2),
            ), // bg-black/20
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    const Color(
                      0xFF020C1B,
                    ).withOpacity(0.95), // from-primary/95
                    const Color(0xFF020C1B).withOpacity(0.4), // via-primary/40
                    Colors.transparent, // to-transparent
                  ],
                ),
              ),
            ),
          ),

          // 3. KONTEN UTAMA
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 20.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  // Label "Classified Information" dengan efek Kaca Blur
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          border: const Border(
                            left: BorderSide(
                              color: Color(0xFFE61E25),
                              width: 2,
                            ),
                          ),
                        ),
                        child: const Text(
                          'CLASSIFIED INFORMATION',
                          style: TextStyle(
                            color: Color(0xFFE61E25),
                            fontSize: 10,
                            letterSpacing: 4,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Judul Section
                  const Text(
                    'THE TRUTH IS ALWAYS ONE',
                    style: TextStyle(
                      color: Color(0xFFE61E25), // text-accent
                      fontSize: 12,
                      letterSpacing: 4,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'TRACE THE\nUNSOLVED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 46,
                      fontWeight: FontWeight.w900, // font-black
                      height: 1.0,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Kutipan Section
                  Container(
                    padding: const EdgeInsets.only(left: 16),
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(color: Color(0xFFE61E25), width: 2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '"Dalam setiap misteri, terdapat detail yang terabaikan. Di sini, kita tidak hanya menonton; kita mengobservasi."',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '— CONANWATCH DATABASE',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Tombol Section
                  Column(
                    children: [
                      // Tombol 1: Mulai Investigasi (Ke Login)
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE61E25),
                            foregroundColor: Colors.white,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ), // Sudut kotak tajam
                          ),
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.movie_filter, size: 20),
                          label: const Text(
                            'MULAI INVESTIGASI',
                            style: TextStyle(
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Tombol 2: Arsip Kasus (Ke Catalog)
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withOpacity(0.2),
                            ),
                            backgroundColor: Colors.white.withOpacity(0.05),
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                          onPressed: () {
                            // DIUBAH: Sekarang mengarah ke CatalogScreen dengan Navigator.push
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CatalogScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.east,
                            size: 16,
                            color: Colors.white54,
                          ),
                          label: const Text(
                            'ARSIP KASUS',
                            style: TextStyle(
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),

          // 4. IDENTIFICATION CODE (Pojok Kanan Bawah)
          Positioned(
            bottom: 30,
            right: 24,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    border: const Border(
                      right: BorderSide(color: Color(0xFFE61E25), width: 2),
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'IDENTIFICATION',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          letterSpacing: 4,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'APTX4869 - 1412',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          letterSpacing: -1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
