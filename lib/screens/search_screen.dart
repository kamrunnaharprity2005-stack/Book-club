import 'package:flutter/material.dart';

import '../data/books.dart';
import '../models/book.dart';
import 'book_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController =
  TextEditingController();

  List<Book> searchResults = books;

  void searchBooks(String query) {
    setState(() {
      if (query.trim().isEmpty) {
        searchResults = books;
      } else {
        searchResults = books.where((book) {
          final title = book.title.toLowerCase();
          final author = book.author.toLowerCase();
          final searchText = query.toLowerCase();

          return title.contains(searchText) ||
              author.contains(searchText);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FF),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF3EAFB),
        elevation: 0,
        centerTitle: true,

        title: const Text(
          'Search Books 🔍',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF67558F),
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // ==================================================
            // SEARCH FIELD
            // ==================================================

            TextField(
              controller: searchController,

              onChanged: searchBooks,

              decoration: InputDecoration(
                hintText: 'Search by title or author',

                hintStyle: const TextStyle(
                  color: Color(0xFF9A8FA8),
                ),

                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF8B78C7),
                ),

                suffixIcon:
                searchController.text.isNotEmpty
                    ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    searchBooks('');
                  },

                  icon: const Icon(
                    Icons.clear,
                    color: Color(0xFF8B78C7),
                  ),
                )
                    : null,

                filled: true,

                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(18),

                  borderSide: BorderSide.none,
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(18),

                  borderSide: const BorderSide(
                    color: Color(0xFFE8DDF4),
                    width: 1.2,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(18),

                  borderSide: const BorderSide(
                    color: Color(0xFFB8A9E8),
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // ==================================================
            // RESULT COUNT
            // ==================================================

            Align(
              alignment: Alignment.centerLeft,

              child: Text(
                '${searchResults.length} books found',

                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF776D85),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ==================================================
            // SEARCH RESULTS
            // ==================================================

            Expanded(
              child: searchResults.isEmpty
                  ? _noResults()
                  : ListView.builder(
                itemCount:
                searchResults.length,

                itemBuilder:
                    (context, index) {
                  final book =
                  searchResults[index];

                  return _bookCard(
                    context,
                    book,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // NO RESULTS
  // ==========================================================

  Widget _noResults() {
    return Center(
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [
          Container(
            width: 120,
            height: 120,

            decoration: BoxDecoration(
              color: const Color(0xFFF3EAFB),
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.menu_book_rounded,
              size: 60,
              color: Color(0xFFB8A9E8),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'No books found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF67558F),
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Try another title or author name.',
            style: TextStyle(
              color: Color(0xFF8A8195),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // BOOK CARD
  // ==========================================================

  Widget _bookCard(
      BuildContext context,
      Book book,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
        BorderRadius.circular(18),

        border: Border.all(
          color: const Color(0xFFE8DDF4),
          width: 1.2,
        ),

        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B78C7)
                .withValues(alpha: 0.08),

            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: InkWell(
        borderRadius:
        BorderRadius.circular(18),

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
          padding: const EdgeInsets.all(10),

          child: Row(
            children: [
              // ==================================================
              // LOCAL BOOK COVER
              // ==================================================

              ClipRRect(
                borderRadius:
                BorderRadius.circular(10),

                child: Image.asset(
                  book.cover,

                  width: 60,
                  height: 82,

                  fit: BoxFit.cover,

                  errorBuilder:
                      (context,
                      error,
                      stackTrace) {
                    return Container(
                      width: 60,
                      height: 82,

                      color:
                      const Color(0xFFEDE7F6),

                      child: const Icon(
                        Icons.menu_book_rounded,
                        color:
                        Color(0xFF8B78C7),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(width: 14),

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
                        fontWeight:
                        FontWeight.bold,

                        fontSize: 16,

                        color:
                        Color(0xFF4F4568),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      book.author,

                      maxLines: 1,

                      overflow:
                      TextOverflow.ellipsis,

                      style: const TextStyle(
                        color:
                        Color(0xFF8A8195),
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color:
                          Color(0xFFFFC857),
                        ),

                        const SizedBox(width: 4),

                        Text(
                          book.rating
                              .toStringAsFixed(1),

                          style:
                          const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                            color:
                            Color(0xFF665B78),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios,
                size: 17,
                color: Color(0xFF9A8FA8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}