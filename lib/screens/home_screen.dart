import 'package:flutter/material.dart';
import '../data/books.dart';
import 'book_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFEDE7F6),
        title: const Text(
          'Book Club 📚',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF4527A0),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ================= AVAILABLE BOOKS BOX =================
            _buildBox(
              context,
              icon: Icons.menu_book_rounded,
              title: 'Available Books',
              subtitle: '${books.length} books available',
              color: const Color(0xFFE3F2FD),
              iconColor: const Color(0xFF1976D2),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AvailableBooksScreen(),
                  ),
                ).then((_) {
                  // যখন ফিরে আসবে, তখন স্টেট আপডেট করবে
                  setState(() {});
                });
              },
            ),

            const SizedBox(height: 25),

            // ================= FAVOURITE BOOKS BOX =================
            _buildBox(
              context,
              icon: Icons.favorite_rounded,
              title: 'Favourite Books',
              subtitle: 'View your favourite books',
              color: const Color(0xFFFCE4EC),
              iconColor: const Color(0xFFE91E63),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FavouriteBooksScreen(),
                  ),
                ).then((_) {
                  // যখন ফিরে আসবে, তখন স্টেট আপডেট করবে
                  setState(() {});
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBox(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required Color color,
        required Color iconColor,
        required VoidCallback onTap,
      }) {
    return InkWell(
      borderRadius: BorderRadius.circular(25),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.18),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 38,
                color: iconColor,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: iconColor,
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// AVAILABLE BOOKS SCREEN
// ======================================================

class AvailableBooksScreen extends StatefulWidget {
  const AvailableBooksScreen({super.key});

  @override
  State<AvailableBooksScreen> createState() => _AvailableBooksScreenState();
}

class _AvailableBooksScreenState extends State<AvailableBooksScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Available Books',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFE3F2FD),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: books.length,
        itemBuilder: (context, index) {
          final book = books[index];
          return _bookCard(context, book);
        },
      ),
    );
  }
}

// ======================================================
// FAVOURITE BOOKS SCREEN
// ======================================================

class FavouriteBooksScreen extends StatefulWidget {
  const FavouriteBooksScreen({super.key});

  @override
  State<FavouriteBooksScreen> createState() => _FavouriteBooksScreenState();
}

class _FavouriteBooksScreenState extends State<FavouriteBooksScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favourite Books',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFCE4EC),
      ),
      body: favoriteBooks.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 80,
              color: Colors.pink,
            ),
            SizedBox(height: 15),
            Text(
              'No Favourite Books',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Add books to your favourites ❤️',
              style: TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: favoriteBooks.length,
        itemBuilder: (context, index) {
          final book = favoriteBooks[index];
          return _bookCard(context, book);
        },
      ),
    );
  }
}

// ======================================================
// BOOK CARD
// ======================================================

Widget _bookCard(BuildContext context, dynamic book) {
  return Container(
    margin: const EdgeInsets.only(bottom: 15),
    decoration: BoxDecoration(
      color: const Color(0xFFF8F0FC),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: Colors.deepPurple.withValues(alpha: 0.15),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withValues(alpha: 0.1),
          blurRadius: 7,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookDetailsScreen(book: book),
          ),
        ).then((_) {
          // ডিটেইলস থেকে ফিরে আসলে স্টেট আপডেট
          (context as Element).markNeedsBuild();
        });
      },
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // ================= BOOK COVER =================
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                book.cover,
                width: 80,
                height: 105,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80,
                    height: 105,
                    color: const Color(0xFFD1C4E9),
                    child: const Icon(
                      Icons.menu_book,
                      size: 40,
                      color: Colors.deepPurple,
                    ),
                  );
                },
              ),
            ),
            // ==============================================

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    book.author,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 21,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        book.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 20,
            ),
          ],
        ),
      ),
    ),
  );
}