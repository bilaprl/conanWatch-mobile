import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/watchlist_provider.dart';
import '../movie_data.dart';
import 'login_screen.dart';
import 'detail_screen.dart';
import 'landing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _activeTab = 'pending';

  @override
  void initState() {
    super.initState();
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

  final Color primaryColor = const Color(0xFF020C1B);
  final Color secondaryColor = const Color(0xFFE61E25);
  final Color accentColor = const Color(0xFFFFC107);

  @override
  Widget build(BuildContext context) {
    final watchProvider = Provider.of<WatchlistProvider>(context);

    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        // <-- TAMBAHKAN TOMBOL KEMBALI INI
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white54),
          onPressed: () => Navigator.pop(context),
        ),
        // ---------------------------------
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white54),
            onPressed: () => _handleLogout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _buildBody(watchProvider),
    );
  }

  Widget _buildBody(WatchlistProvider provider) {
    if (provider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Color(0xFFE61E25)),
            const SizedBox(height: 16),
            Text(
              'Scanning database...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontStyle: FontStyle.italic,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    if (provider.isError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'SYSTEM FAILURE:\n${provider.errorMessage}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
    }

    final filteredList = provider.watchlist
        .where((item) => item.status == _activeTab)
        .toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER SECTION ---
            Container(
              padding: const EdgeInsets.only(left: 16),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: secondaryColor, width: 4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'INVESTIGATION\n',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            color: Colors.white,
                            letterSpacing: -1,
                            height: 1.1,
                          ),
                        ),
                        TextSpan(
                          text: 'TRACKER',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            color: secondaryColor,
                            letterSpacing: -1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'MONITORING ACTIVE DOSSIERS',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // --- TAB BUTTONS ---
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  _buildTabButton('pending', 'PENDING'),
                  _buildTabButton('solved', 'SOLVED'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // --- KONTEN LIST ---
            if (filteredList.isEmpty)
              _buildEmptyState()
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  final item = filteredList[index];

                  final movieMetadata = MovieData.getMovieById(
                    item.movieId.toString(),
                  );
                  final String movieTitle =
                      movieMetadata?['title'] ?? 'UNKNOWN CASE ${item.movieId}';
                  final String imageUrl =
                      movieMetadata?['bg'] ??
                      'https://api.dicebear.com/7.x/initials/svg?seed=${item.movieId}';
                  final String movieYear =
                      movieMetadata?['year']?.toString() ?? '????';

                  return _buildMovieCard(item, movieTitle, imageUrl, movieYear);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String tabValue, String label) {
    final isActive = _activeTab == tabValue;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = tabValue),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 16),
          color: isActive ? secondaryColor : Colors.transparent,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? Colors.white : Colors.white.withOpacity(0.4),
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 60,
            color: Colors.white.withOpacity(0.1),
          ),
          const SizedBox(height: 16),
          Text(
            'NO DOSSIERS FOUND IN THIS SECTOR.',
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

  Widget _buildMovieCard(
    dynamic item,
    String title,
    String imageUrl,
    String year,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(kasus: item)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poster Film
            SizedBox(
              height: 200,
              width: double.infinity,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.black26,
                  child: const Icon(Icons.movie, color: Colors.white24),
                ),
              ),
            ),

            // Konten Card
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'CASE M-${item.movieId}',
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          fontStyle: FontStyle.italic,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        year,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.2),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        // --- FUNGSI KLIK MARK AS SOLVED DITAMBAHKAN DI SINI ---
                        child: GestureDetector(
                          onTap: () async {
                            if (item.status != 'solved') {
                              // Ambil token dari AuthProvider
                              final token = Provider.of<AuthProvider>(
                                context,
                                listen: false,
                              ).token;
                              // Panggil fungsi di WatchlistProvider
                              bool success =
                                  await Provider.of<WatchlistProvider>(
                                    context,
                                    listen: false,
                                  ).markAsSolved(
                                    item.id,
                                    token!,
                                  ); // Pastikan menggunakan item.id (id dari MongoDB)

                              if (success && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'KASUS SELESAI! Laporan diarsipkan.',
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: item.status == 'solved'
                                  ? accentColor.withOpacity(0.1)
                                  : secondaryColor,
                              border: Border.all(
                                color: item.status == 'solved'
                                    ? accentColor.withOpacity(0.2)
                                    : secondaryColor,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              item.status == 'solved'
                                  ? 'CASE SOLVED'
                                  : 'MARK AS SOLVED',
                              style: TextStyle(
                                color: item.status == 'solved'
                                    ? accentColor
                                    : Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white54,
                          size: 20,
                        ),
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

  void _handleLogout(BuildContext context) async {
    await Provider.of<AuthProvider>(context, listen: false).logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LandingScreen()),
      );
    }
  }
}
