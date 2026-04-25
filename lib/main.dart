import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/watchlist_provider.dart';
import 'providers/review_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/landing_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WatchlistProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()), // <-- TAMBAHAN BARU
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ConanWatch Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A192F), // Biru Navy Gelap khas ConanWatch
          brightness: Brightness.dark,
          primary: const Color(0xFF64FFDA), // Aksen Toska untuk tombol
        ),
        scaffoldBackgroundColor: const Color(
          0xFF020C1B,
        ), // Background lebih gelap
      ),
      // FutureBuilder bertugas mengecek apakah token login masih ada di memori HP
      home: FutureBuilder(
        future: Provider.of<AuthProvider>(
          context,
          listen: false,
        ).checkLoginStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return Consumer<AuthProvider>(
            builder: (context, auth, _) {
              // Jika token ada, langsung ke Home.
              // Jika tidak, ke LandingScreen (Dashboard) dulu!
              return const LandingScreen();
            },
          );
        },
      ),
    );
  }
}
