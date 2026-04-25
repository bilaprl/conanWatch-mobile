import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Mode toggle: true = Login, false = Register
  bool _isLogin = true;

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _submitAuth() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (_isLogin) {
      // --- PROSES LOGIN ---
      bool isSuccess = await authProvider.login(
        _emailController.text,
        _passwordController.text,
      );

      // Cari bagian ini di dalam _submitAuth (sekitar baris 33):
      if (isSuccess && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const CatalogScreen(),
          ), // <-- UBAH HomeScreen JADI CatalogScreen
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ACCESS DENIED: ${authProvider.errorMessage}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } else {
      // --- PROSES REGISTER ---
      if (_usernameController.text.isEmpty ||
          _emailController.text.isEmpty ||
          _passwordController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('DATA INCOMPLETE: Harap isi semua field.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      bool isSuccess = await authProvider.register(
        _usernameController.text,
        _emailController.text,
        _passwordController.text,
      );

      if (isSuccess && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'IDENTITY CREATED: Silakan Authorize Access (Login).',
            ),
            backgroundColor: Colors.green,
          ),
        );
        // Kembali ke mode login setelah berhasil mendaftar
        setState(() {
          _isLogin = true;
          _passwordController.clear(); // Hapus password demi keamanan
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('REGISTRATION FAILED: ${authProvider.errorMessage}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final size = MediaQuery.of(context).size;

    const Color accentColor = Color(0xFFFFC107);

    return Scaffold(
      backgroundColor: const Color(0xFF020C1B),
      body: Stack(
        children: [
          // 1. Dekorasi Background - Grid Lines
          Positioned.fill(
            child: Opacity(
              opacity: 0.03,
              child: GridPaper(
                color: Colors.white,
                divisions: 1,
                subdivisions: 1,
                interval: 40,
              ),
            ),
          ),

          // 2. Dekorasi Blur Glowing Orb (Kanan Atas)
          Positioned(
            top: size.height * 0.2,
            right: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withOpacity(0.05),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(0.1),
                    blurRadius: 80,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),

          // 3. Konten Utama
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 20.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- HEADER SECTION ---
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.1),
                            blurRadius: 40,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.fingerprint,
                        size: 48,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: _isLogin ? 'EXISTING ' : 'NEW ',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              letterSpacing: -1,
                            ),
                          ),
                          TextSpan(
                            text: _isLogin ? 'ACCESS' : 'IDENTITY',
                            style: const TextStyle(
                              color: accentColor,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              letterSpacing: -1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _isLogin
                          ? 'Identify your credentials to the agency'
                          : 'Register your identity to the database',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- FORM CONTAINER (Glassmorphism) ---
                    ClipRRect(
                      borderRadius: BorderRadius.zero,
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          padding: const EdgeInsets.all(24.0),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Corner Accents
                              Positioned(
                                top: 0,
                                left: 0,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: accentColor.withOpacity(0.5),
                                        width: 2,
                                      ),
                                      left: BorderSide(
                                        color: accentColor.withOpacity(0.5),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: accentColor.withOpacity(0.5),
                                        width: 2,
                                      ),
                                      right: BorderSide(
                                        color: accentColor.withOpacity(0.5),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // Form Inputs
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Username Field (Muncul saat Register)
                                  if (!_isLogin) ...[
                                    Text(
                                      'AGENT ALIAS',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.5),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 3,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    TextField(
                                      controller: _usernameController,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Code Name',
                                        hintStyle: TextStyle(
                                          color: Colors.white.withOpacity(0.1),
                                        ),
                                        filled: true,
                                        fillColor: const Color(
                                          0xFF020C1B,
                                        ).withOpacity(0.5),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.white.withOpacity(
                                              0.1,
                                            ),
                                          ),
                                          borderRadius: BorderRadius.zero,
                                        ),
                                        focusedBorder: const OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: accentColor,
                                          ),
                                          borderRadius: BorderRadius.zero,
                                        ),
                                        contentPadding: const EdgeInsets.all(
                                          16,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                  ],

                                  // Email Field
                                  Text(
                                    'REGISTERED EMAIL',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.5),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 3,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _emailController,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: 'detective@agency.com',
                                      hintStyle: TextStyle(
                                        color: Colors.white.withOpacity(0.1),
                                      ),
                                      filled: true,
                                      fillColor: const Color(
                                        0xFF020C1B,
                                      ).withOpacity(0.5),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Colors.white.withOpacity(0.1),
                                        ),
                                        borderRadius: BorderRadius.zero,
                                      ),
                                      focusedBorder: const OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: accentColor,
                                        ),
                                        borderRadius: BorderRadius.zero,
                                      ),
                                      contentPadding: const EdgeInsets.all(16),
                                    ),
                                  ),
                                  const SizedBox(height: 24),

                                  // Password Field
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'SECURITY ACCESS KEY',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.5),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 3,
                                        ),
                                      ),
                                      if (_isLogin) // Lupa password hanya muncul di mode login
                                        Text(
                                          'FORGOT KEY?',
                                          style: TextStyle(
                                            color: accentColor.withOpacity(0.6),
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 2,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _passwordController,
                                    obscureText: true,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: '••••••••',
                                      hintStyle: TextStyle(
                                        color: Colors.white.withOpacity(0.1),
                                      ),
                                      filled: true,
                                      fillColor: const Color(
                                        0xFF020C1B,
                                      ).withOpacity(0.5),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: Colors.white.withOpacity(0.1),
                                        ),
                                        borderRadius: BorderRadius.zero,
                                      ),
                                      focusedBorder: const OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: accentColor,
                                        ),
                                        borderRadius: BorderRadius.zero,
                                      ),
                                      contentPadding: const EdgeInsets.all(16),
                                    ),
                                  ),
                                  const SizedBox(height: 32),

                                  // Submit Button
                                  SizedBox(
                                    width: double.infinity,
                                    height: 55,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accentColor,
                                        foregroundColor: const Color(
                                          0xFF020C1B,
                                        ),
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.zero,
                                        ),
                                      ),
                                      onPressed: authProvider.isLoading
                                          ? null
                                          : _submitAuth,
                                      child: authProvider.isLoading
                                          ? const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                color: Color(0xFF020C1B),
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text(
                                              _isLogin
                                                  ? 'AUTHORIZE ACCESS'
                                                  : 'CREATE IDENTITY',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 2,
                                              ),
                                            ),
                                    ),
                                  ),

                                  // Toggle Login/Register Link
                                  const SizedBox(height: 24),
                                  const Divider(
                                    color: Colors.white12,
                                    height: 1,
                                  ),
                                  const SizedBox(height: 24),
                                  Center(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _isLogin = !_isLogin; // Ganti mode
                                        });
                                      },
                                      child: RichText(
                                        text: TextSpan(
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.3,
                                            ),
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 2,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: _isLogin
                                                  ? 'NEW DETECTIVE? '
                                                  : 'ALREADY AN AGENT? ',
                                            ),
                                            TextSpan(
                                              text: _isLogin
                                                  ? 'INITIALIZE IDENTITY'
                                                  : 'AUTHORIZE ACCESS',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                decoration:
                                                    TextDecoration.underline,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // --- BOTTOM BADGE ---
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.verified_user,
                          size: 14,
                          color: Colors.white.withOpacity(0.2),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'ENCRYPTED SESSION ACTIVE',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.2),
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
