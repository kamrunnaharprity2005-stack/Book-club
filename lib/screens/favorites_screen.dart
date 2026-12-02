import 'package:flutter/material.dart';

import '../data/books.dart';
import 'book_details_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() =>
      _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {

  @override
  void initState() {
    super.initState();

    // Listen for favorite list changes.
    favoriteBooks.version.addListener(_favoriteChanged);
  }

  @override
  void dispose() {
    favoriteBooks.version.removeListener(_favoriteChanged);
    super.dispose();
  }

  // ==========================================================
  // FAVORITE LIST CHANGED
  // ==========================================================

  void _favoriteChanged() {
    if (!mounted) return;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FF),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,

        backgroundColor: const Color(0xFFF3EAFB),

        title: const Text(
          'My Favorites ❤️',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF67558F),
          ),
        ),
      ),

      body: favoriteBooks.isEmpty
          ? _emptyFavorites()
          : ListView.builder(
        padding: const EdgeInsets.all(16),

        itemCount: favoriteBooks.length,

        itemBuilder: (context, index) {
          final book = favoriteBooks[index];

          return _favoriteBookCard(
            context,
            book,
          );
        },
      ),
    );
  }

  // ==========================================================
  // EMPTY FAVORITES
  // ==========================================================

  Widget _emptyFavorites() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              width: 130,
              height: 130,

              decoration: BoxDecoration(
                color: const Color(0xFFF3EAFB),

                shape: BoxShape.circle,

                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFB8A9E8)
                        .withValues(alpha: 0.20),

                    blurRadius: 20,

                    offset: const Offset(0, 8),
                  ),
                ],
              ),

              child: const Icon(
                Icons.favorite_rounded,
                size: 65,
                color: Color(0xFFE58BA8),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'No Favorite Books',

              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF67558F),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Your favorite books will appear here.',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF8A8195),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Tap ❤️ on a book to add it.',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF9A8FA8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // FAVORITE BOOK CARD
  // ==========================================================

  Widget _favoriteBookCard(
      BuildContext context,
      dynamic book,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(
          color: const Color(0xFFE8DDF4),
          width: 1.2,
        ),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B78C7)
                .withValues(alpha: 0.10),

            blurRadius: 12,

            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: InkWell(
        borderRadius: BorderRadius.circular(20),

        onTap: () {
          Navigator.push(
            context,

            MaterialPageRoute(
              builder: (context) =>
                  BookDetailsScreen(
                    book: book,
                  ),
            ),
          );
        },

        child: Padding(
          padding: const EdgeInsets.all(12),

          child: Row(
            children: [

              // ==================================================
              // BOOK COVER
              // ==================================================

              ClipRRect(
                borderRadius: BorderRadius.circular(12),

                child: Image.asset(
                  book.cover,

                  width: 65,
                  height: 90,

                  fit: BoxFit.cover,

                  errorBuilder: (
                      context,
                      error,
                      stackTrace,
                      ) {
                    return Container(
                      width: 65,
                      height: 90,

                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE7F6),

                        borderRadius:
                        BorderRadius.circular(12),
                      ),

                      child: const Icon(
                        Icons.menu_book_rounded,

                        size: 35,

                        color: Color(0xFF8B78C7),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 15),

              // ==================================================
              // BOOK INFORMATION
              // ==================================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Text(
                      book.title,

                      maxLines: 2,

                      overflow:
                      TextOverflow.ellipsis,

                      style: const TextStyle(
                        fontSize: 17,

                        fontWeight:
                        FontWeight.bold,

                        color: Color(0xFF4F4568),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      book.author,

                      maxLines: 1,

                      overflow:
                      TextOverflow.ellipsis,

                      style: const TextStyle(
                        fontSize: 14,

                        color: Color(0xFF8A8195),
                      ),
                    ),

                    const SizedBox(height: 9),

                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,

                          size: 19,

                          color: Color(0xFFFFC857),
                        ),

                        const SizedBox(width: 4),

                        Text(
                          book.rating.toStringAsFixed(1),

                          style: const TextStyle(
                            fontSize: 14,

                            fontWeight:
                            FontWeight.bold,

                            color: Color(0xFF665B78),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ==================================================
              // REMOVE FAVORITE
              // ==================================================

              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFFCEEF4),
                  shape: BoxShape.circle,
                ),

                child: IconButton(
                  onPressed: () {
                    favoriteBooks.remove(book);

                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      SnackBar(
                        content: Text(
                          '${book.title} removed from favorites',
                        ),
                      ),
                    );
                  },

                  icon: const Icon(
                    Icons.favorite_rounded,

                    color: Color(0xFFE58BA8),

                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}