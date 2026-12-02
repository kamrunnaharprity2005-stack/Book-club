import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'data/books.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/login_screen.dart';
import 'screens/community_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  // Flutter initialization
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize notifications
  await NotificationService.initialize();

  // Load saved favorite books
  await favoriteBooks.loadFavorites();

  // Load saved user reviews
  await loadUserReviews();

  // Start app
  runApp(
    const BookClubApp(),
  );
}

// ======================================================
// BOOK CLUB APP
// ======================================================

class BookClubApp extends StatelessWidget {
  const BookClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Book Club',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFFFAF8FF),
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
    );
  }
}

// ======================================================
// WELCOME SCREEN
// ======================================================

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEDE7F6),
              Color(0xFFF3EAFB),
              Color(0xFFFCEEF7),
            ],
          ),
        ),
        child: Stack(
          children: [
            // ==================================================
            // DECORATIVE CIRCLE 1
            // ==================================================

            Positioned(
              top: -60,
              right: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // ==================================================
            // DECORATIVE CIRCLE 2
            // ==================================================

            Positioned(
              bottom: -70,
              left: -50,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.22),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // ==================================================
            // CONTENT
            // ==================================================

            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ==================================================
                      // BOOK ICON
                      // ==================================================

                      Container(
                        width: 145,
                        height: 145,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(35),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          size: 75,
                          color: Color(0xFF8B78C7),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // ==================================================
                      // TITLE
                      // ==================================================

                      const Text(
                        'Book Club',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF67558F),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ==================================================
                      // SUBTITLE
                      // ==================================================

                      const Text(
                        'Welcome, Book Lover! 📚',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF756A7E),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ==================================================
                      // DESCRIPTION
                      // ==================================================

                      const Text(
                        'Discover amazing books,\n'
                            'read reviews and share your thoughts.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: Color(0xFF756A7E),
                        ),
                      ),

                      const SizedBox(height: 35),

                      // ==================================================
                      // EXPLORE BUTTON
                      // ==================================================

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                const LoginScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                            const Color(0xFF8B78C7),
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(18),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              Text(
                                'Explore Books',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ==================================================
                      // BOTTOM TEXT
                      // ==================================================

                      const Text(
                        'Read • Review • Discover',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF756A7E),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// MAIN SCREEN
// ======================================================

class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // ==================================================
    // ALL MAIN SCREENS
    // ==================================================

    final List<Widget> screens = [
      const HomeScreen(),
      const SearchScreen(),
      const FavoritesScreen(),
      CommunityScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      // ==================================================
      // BODY
      // ==================================================

      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),

      // ==================================================
      // BOTTOM NAVIGATION
      // ==================================================

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        backgroundColor: Colors.white,

        indicatorColor: const Color(0xFFEDE7F6),

        elevation: 3,

        destinations: const [
          // ==================================================
          // HOME
          // ==================================================

          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
              color: Color(0xFF756A7E),
            ),
            selectedIcon: Icon(
              Icons.home,
              color: Color(0xFF8B78C7),
            ),
            label: 'Home',
          ),

          // ==================================================
          // SEARCH
          // ==================================================

          NavigationDestination(
            icon: Icon(
              Icons.search_outlined,
              color: Color(0xFF756A7E),
            ),
            selectedIcon: Icon(
              Icons.search,
              color: Color(0xFF8B78C7),
            ),
            label: 'Search',
          ),

          // ==================================================
          // FAVORITES
          // ==================================================

          NavigationDestination(
            icon: Icon(
              Icons.favorite_border,
              color: Color(0xFF756A7E),
            ),
            selectedIcon: Icon(
              Icons.favorite,
              color: Color(0xFFE58BA8),
            ),
            label: 'Favorites',
          ),

          // ==================================================
          // COMMUNITY
          // ==================================================

          NavigationDestination(
            icon: Icon(
              Icons.groups_outlined,
              color: Color(0xFF756A7E),
            ),
            selectedIcon: Icon(
              Icons.groups,
              color: Color(0xFF8B78C7),
            ),
            label: 'Community',
          ),

          // ==================================================
          // PROFILE
          // ==================================================

          NavigationDestination(
            icon: Icon(
              Icons.person_outline,
              color: Color(0xFF756A7E),
            ),
            selectedIcon: Icon(
              Icons.person,
              color: Color(0xFF8B78C7),
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}