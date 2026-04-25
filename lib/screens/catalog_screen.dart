import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui';
import '../movie_data.dart';
import '../models/watchlist_model.dart';
import '../providers/auth_provider.dart';
import '../providers/watchlist_provider.dart';
import 'detail_screen.dart';
import 'landing_screen.dart';
import 'home_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final Color primaryColor = const Color(0xFF020C1B);
  final Color secondaryColor = const Color(0xFFE61E25);
  final Color accentColor = const Color(0xFFFFC107);

  late List<Map<String, dynamic>> displayMovies;

  @override
  void initState() {
    super.initState();
    displayMovies = List<Map<String, dynamic>>.from(MovieData.movies);
    displayMovies.add({
      'id': '29',
      'title': "Detective Conan: Case 29 (Official Title TBA)",
      'year': 2026,
      'rating': 0.0,
      'bg':
          "https://images.unsplash.com/photo-1618519764620-7403abdbddd9?q=80&w=2000",
      'isComingSoon': true,
      'desc': 'CLASSIFIED: Detail kasus masih disegel oleh kepolisian pusat.',
    });

    // Coba ambil data watchlist terbaru jika user sudah login
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      if (token != null) {
        Provider.of<WatchlistProvider>(
          context,
          listen: false,
        ).fetchWatchlist(token);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredMovies = displayMovies.where((movie) {
      final title = movie['title'].toString().toLowerCase();
      final id = movie['id'].toString();
      final search = _searchQuery.toLowerCase();
      return title.contains(search) || id.contains(search);
    }).toList();

    // Panggil Provider di sini agar UI otomatis merespons perubahan
    final watchProvider = Provider.of<WatchlistProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        // Tombol Kiri: Kembali ke Landing Page
        leading: IconButton(
          icon: const Icon(Icons.home_outlined, color: Colors.white54),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LandingScreen()),
            );
          },
        ),
        // Tombol Kanan: Buka Watchlist (Home Screen)
        actions: [
          TextButton.icon(
            onPressed: () {
              // Cek apakah agen sudah login sebelum masuk ke markas Watchlist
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
            },
            icon: const Icon(Icons.radar, color: Color(0xFFFFC107), size: 16),
            label: const Text(
              'MY TRACKER',
              style: TextStyle(
                color: Color(0xFFFFC107),
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.03,
              child: GridPaper(
                color: Colors.white,
                divisions: 1,
                subdivisions: 1,
                interval: 30,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(width: 24, height: 4, color: secondaryColor),
                      const SizedBox(width: 12),
                      const Text(
                        'INTERNAL DATABASE',
                        style: TextStyle(
                          color: Color(0xFFFFC107),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'ARCHIVE ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -1,
                          ),
                        ),
                        TextSpan(
                          text: 'FILES',
                          style: TextStyle(
                            color: secondaryColor,
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search Case Number or Title...',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontStyle: FontStyle.italic,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.white.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.1),
                        ),
                        borderRadius: BorderRadius.zero,
                      ),
                      // PERBAIKAN BORDER ADA DI SINI YAA
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: secondaryColor,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.zero,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Expanded(
                    child: filteredMovies.isEmpty
                        ? _buildEmptyState()
                        : GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.55,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 24,
                                ),
                            itemCount: filteredMovies.length,
                            itemBuilder: (context, index) {
                              return _buildMovieCardPortrait(
                                filteredMovies[index],
                                watchProvider,
                                authProvider,
                              );
                            },
                          ),
                  ),
                  Container(
                    padding: const EdgeInsets.only(top: 16, bottom: 24),
                    width: double.infinity,
                    child: Column(
                      children: [
                        Container(
                          height: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.white.withOpacity(0.3),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'TOTAL CASES FOUND: ${filteredMovies.length} / ${displayMovies.length}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovieCardPortrait(
    Map<String, dynamic> movie,
    WatchlistProvider watchProvider,
    AuthProvider authProvider,
  ) {
    bool isComingSoon = movie['isComingSoon'] == true;

    // Cek apakah film ini sudah ada di dalam watchlist user
    bool isTracked = watchProvider.watchlist.any(
      (item) => item.movieId.toString() == movie['id'].toString(),
    );

    return GestureDetector(
      onTap: () {
        if (isComingSoon) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('AKSES DITOLAK: File Kasus Belum Dirilis!'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        final dummyKasus = WatchlistModel(
          id: 'catalog_view',
          movieId: movie['id'].toString(),
          status: 'untracked',
        );

        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(kasus: dummyKasus)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.02),
          border: Border.all(
            color: isTracked
                ? secondaryColor.withOpacity(0.5)
                : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    movie['bg'],
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, __, ___) =>
                        Container(color: Colors.black45),
                  ),
                  if (isComingSoon)
                    Container(
                      color: Colors.black.withOpacity(0.7),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          color: accentColor,
                          child: const Text(
                            'CLASSIFIED',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ),
                    ),

                  // --- TOMBOL ADD TO WATCHLIST (POJOK KANAN ATAS) ---
                  if (!isComingSoon)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () async {
                          // 1. Cek Login
                          if (authProvider.token == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'AKSES DITOLAK: Harap Authorize Access (Login) terlebih dahulu.',
                                ),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                            return;
                          }

                          // 2. Cek apakah sudah ditambahkan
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

                          // 3. Tambahkan ke server
                          bool success = await watchProvider.addCaseToWatchlist(
                            movie['id'].toString(),
                            authProvider.token!,
                          );

                          if (success && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'BERHASIL: Kasus ditambahkan ke radarmu!',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isTracked
                                    ? secondaryColor
                                    : Colors.black.withOpacity(0.5),
                                border: Border.all(
                                  color: isTracked
                                      ? secondaryColor
                                      : Colors.white.withOpacity(0.3),
                                ),
                              ),
                              child: Icon(
                                isTracked ? Icons.check : Icons.add,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CASE M-${movie['id']}',
                    style: TextStyle(
                      color: isTracked ? secondaryColor : accentColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    movie['title'].toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isComingSoon ? Colors.white54 : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        movie['year'].toString(),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 10,
                        ),
                      ),
                      if (!isComingSoon)
                        Row(
                          children: [
                            Icon(Icons.star, size: 10, color: accentColor),
                            const SizedBox(width: 4),
                            Text(
                              movie['rating'].toString(),
                              style: TextStyle(
                                color: accentColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 60,
            color: Colors.white.withOpacity(0.1),
          ),
          const SizedBox(height: 16),
          Text(
            'NO DOSSIERS MATCH YOUR QUERY.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}
