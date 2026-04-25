import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../models/watchlist_model.dart';
import '../movie_data.dart';
import '../providers/auth_provider.dart';
import '../providers/watchlist_provider.dart';

class DetailScreen extends StatefulWidget {
  final WatchlistModel kasus;

  const DetailScreen({super.key, required this.kasus});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // State untuk form review (Threat Level)
  String _selectedRank = '5';
  final _reviewController = TextEditingController();

  // Tema Warna
  final Color primaryColor = const Color(0xFF020C1B);
  final Color secondaryColor = const Color(0xFFE61E25);
  final Color accentColor = const Color(0xFFFFC107);

  @override
  Widget build(BuildContext context) {
    // Memanggil Provider untuk mengecek status login & watchlist
    final authProvider = Provider.of<AuthProvider>(context);
    final watchProvider = Provider.of<WatchlistProvider>(context);

    // Mengecek apakah film ini sudah ada di radarmu
    bool isTracked = watchProvider.watchlist.any(
      (item) => item.movieId.toString() == widget.kasus.movieId.toString(),
    );

    // Mengambil metadata dari arsip lokal
    final movieMetadata = MovieData.getMovieById(
      widget.kasus.movieId.toString(),
    );
    final String movieTitle = movieMetadata?['title'] ?? 'UNKNOWN CASE FILE';
    final String movieBg =
        movieMetadata?['bg'] ??
        'https://api.dicebear.com/7.x/initials/svg?seed=${widget.kasus.movieId}';
    final String movieDesc =
        movieMetadata?['desc'] ??
        'Data sinopsis terenkripsi atau tidak ditemukan di database pusat.';
    final String movieYear = movieMetadata?['year']?.toString() ?? '????';
    final String movieRating = movieMetadata?['rating']?.toString() ?? '0.0';

    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: primaryColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- 1. HERO BANNER SECTION ---
            SizedBox(
              height:
                  size.height * 0.68, // Sedikit ditinggikan untuk ruang tombol
              width: double.infinity,
              child: Stack(
                children: [
                  // Background Image
                  Positioned.fill(
                    child: Image.network(
                      movieBg,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  // Gradient Overlay Bottom
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            primaryColor,
                            primaryColor.withOpacity(0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Gradient Overlay Right
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerRight,
                          end: Alignment.centerLeft,
                          colors: [
                            primaryColor.withOpacity(0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Hero Content
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 16.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Back Button
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back,
                                  color: Colors.white.withOpacity(0.6),
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'BACK TO ARCHIVE',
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
                          const Spacer(),

                          // Movie Identifiers
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                color: secondaryColor,
                                child: Text(
                                  'CASE FILE M-${widget.kasus.movieId}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                movieYear,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Title
                          Text(
                            movieTitle.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              height: 1.1,
                              letterSpacing: -1,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Rating & Reviews Count
                          Row(
                            children: [
                              Icon(Icons.star, color: accentColor, size: 20),
                              const SizedBox(width: 8),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: movieRating,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    TextSpan(
                                      text: ' / 5.0',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.4),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                width: 1,
                                height: 20,
                                color: Colors.white.withOpacity(0.2),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                'INTEL REPORTS',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.6),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // --- TOMBOL ADD TO TRACKER ---
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isTracked
                                    ? Colors.white.withOpacity(0.05)
                                    : secondaryColor,
                                foregroundColor: Colors.white,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.zero,
                                ),
                                side: BorderSide(
                                  color: isTracked
                                      ? secondaryColor.withOpacity(0.5)
                                      : Colors.transparent,
                                ),
                              ),
                              onPressed: () async {
                                if (authProvider.token == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'AKSES DITOLAK: Harap Login terlebih dahulu.',
                                      ),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                  return;
                                }

                                if (isTracked) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Kasus ini sudah ada di dalam radarmu!',
                                      ),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                  return;
                                }

                                bool success = await watchProvider.addCaseToWatchlist(
                                  widget.kasus.movieId.toString(),
                                  authProvider.token!,
                                );

                                if (mounted) {
                                  if (success) {
                                    // Jika berhasil
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('BERHASIL: Kasus ditambahkan ke radarmu!'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  } else {
                                    // PERBAIKAN: Tampilkan pesan error jika gagal
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('GAGAL MENYAMBUNG: ${watchProvider.errorMessage}'),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: Icon(
                                isTracked
                                    ? Icons.radar
                                    : Icons.add_circle_outline,
                                size: 18,
                                color: isTracked
                                    ? secondaryColor
                                    : Colors.white,
                              ),
                              label: Text(
                                isTracked
                                    ? 'TRACKING ACTIVE'
                                    : 'ADD TO TRACKER',
                                style: TextStyle(
                                  color: isTracked
                                      ? secondaryColor
                                      : Colors.white,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // --- 2. BODY CONTENT SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- CASE SYNOPSIS ---
                  ClipRRect(
                    borderRadius: BorderRadius.zero,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 20,
                                  color: secondaryColor,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'CASE SYNOPSIS',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '"$movieDesc"',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                                height: 1.6,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- SUBMIT INTELLIGENCE FORM ---
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SUBMIT INTELLIGENCE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'STATUS: ',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.4),
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                            const Text(
                              'AUTHORIZED_PERSONNEL',
                              style: TextStyle(
                                color: Color(0xFFE61E25),
                                fontSize: 10,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Threat Level Assessment (Rank Selection)
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE61E25),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'THREAT LEVEL ASSESSMENT',
                              style: TextStyle(
                                color: Color(0xFFE61E25),
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Rank Grid
                        GridView.count(
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          childAspectRatio: 2.0,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          children: [
                            _buildRankButton('5', 'RANK S', 'Masterpiece'),
                            _buildRankButton('4', 'RANK A', 'Great Case'),
                            _buildRankButton('3', 'RANK B', 'Decent'),
                            _buildRankButton('2', 'RANK C', 'Mediocre'),
                            _buildRankButton('1', 'RANK D', 'Poor'),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Text Area
                        TextField(
                          controller: _reviewController,
                          maxLines: 4,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'Analyze the plot, characters, and deductions here...',
                            hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                            ),
                            filled: true,
                            fillColor: primaryColor.withOpacity(0.5),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.white.withOpacity(0.1),
                              ),
                              borderRadius: BorderRadius.zero,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: secondaryColor),
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentColor,
                              foregroundColor: primaryColor,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'INTELLIGENCE DISPATCHED: Fitur API Review sedang dalam tahap pengembangan.',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              _reviewController.clear();
                            },
                            child: const Text(
                              'DISPATCH REPORT',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 3,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- INTELLIGENCE FEED (Empty State) ---
                  Row(
                    children: [
                      const Text(
                        'INTELLIGENCE FEED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.feed_outlined,
                          color: Colors.white.withOpacity(0.1),
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'NO ACTIVE INTEL FOR THIS CASE FILE.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 10,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET: Tombol Rank S-D
  Widget _buildRankButton(String value, String label, String desc) {
    final bool isSelected = _selectedRank == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedRank = value),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? secondaryColor.withOpacity(0.1)
              : Colors.white.withOpacity(0.05),
          border: Border.all(
            color: isSelected ? secondaryColor : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? secondaryColor
                    : Colors.white.withOpacity(0.4),
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              desc.toUpperCase(),
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : Colors.white.withOpacity(0.2),
                fontSize: 7,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
