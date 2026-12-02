import 'package:flutter/material.dart';

import '../models/book.dart';
import '../data/books.dart';

class BookDetailsScreen extends StatefulWidget {
  final Book book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  State<BookDetailsScreen> createState() =>
      _BookDetailsScreenState();
}

class _BookDetailsScreenState
    extends State<BookDetailsScreen> {

  // ==========================================================
  // COLORS
  // ==========================================================

  static const Color primaryColor =
  Color(0xFF8B78C7);

  static const Color bgColor =
  Color(0xFFFAF7FF);

  static const Color borderColor =
  Color(0xFFE8DDF4);

  // ==========================================================
  // FAVORITE
  // ==========================================================

  bool get isFavorite =>
      favoriteBooks.contains(widget.book);

  void toggleFavorite() {
    setState(() {
      if (isFavorite) {
        favoriteBooks.remove(widget.book);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Removed from favorites',
            ),
          ),
        );
      } else {
        favoriteBooks.add(widget.book);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Added to favorites ❤️',
            ),
          ),
        );
      }
    });
  }

  // ==========================================================
  // WRITE REVIEW
  // ==========================================================

  void showReviewDialog() {
    double selectedRating = 5.0;

    final TextEditingController reviewController =
    TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (
              dialogContext,
              setDialogState,
              ) {
            return AlertDialog(
              backgroundColor:
              const Color(0xFFFFFBFF),

              title: const Text(
                'Write a Review',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF67558F),
                ),
              ),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    const Text(
                      'Rate this book',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // STAR RATING
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.center,

                      children: List.generate(
                        5,
                            (index) {
                          final int starNumber =
                              index + 1;

                          return IconButton(
                            onPressed: () {
                              setDialogState(() {
                                selectedRating =
                                    starNumber.toDouble();
                              });
                            },

                            icon: Icon(
                              starNumber <=
                                  selectedRating
                                  ? Icons.star
                                  : Icons.star_border,

                              color: Colors.amber,
                              size: 32,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      '${selectedRating.toInt()} / 5',

                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // REVIEW FIELD
                    TextField(
                      controller:
                      reviewController,

                      maxLines: 5,

                      decoration:
                      InputDecoration(
                        hintText:
                        'Write your review...',

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),

                        contentPadding:
                        const EdgeInsets.all(12),
                      ),
                    ),
                  ],
                ),
              ),

              actions: [

                // CANCEL
                TextButton(
                  onPressed: () {
                    Navigator.pop(
                      dialogContext,
                    );
                  },

                  child:
                  const Text('Cancel'),
                ),

                // SUBMIT
                ElevatedButton(
                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    primaryColor,

                    foregroundColor:
                    Colors.white,
                  ),

                  onPressed: () async {
                    final String review =
                    reviewController.text.trim();

                    if (review.isEmpty) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please write a review.',
                          ),
                        ),
                      );

                      return;
                    }

                    // ==========================================
                    // CREATE USER REVIEW
                    // ==========================================

                    final UserReview newReview =
                    UserReview(
                      bookTitle:
                      widget.book.title,

                      rating:
                      selectedRating,

                      review:
                      review,
                    );

                    // ==========================================
                    // ADD USER REVIEW
                    // ==========================================

                    setState(() {
                      widget.book.addUserReview(
                        newReview,
                      );
                    });

                    // Save permanently
                    await saveUserReviews();

                    if (!mounted) return;

                    Navigator.pop(
                      dialogContext,
                    );

                    Future.delayed(
                      const Duration(
                        milliseconds: 200,
                      ),
                          () {
                        if (!mounted) return;

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Review added successfully! ⭐',
                            ),
                          ),
                        );
                      },
                    );
                  },

                  child:
                  const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==========================================================
  // REVIEW CARD
  // ==========================================================

  Widget _reviewCard({
    required String review,
    double? rating,
    bool isUserReview = false,
  }) {
    return Container(
      width: double.infinity,

      margin:
      const EdgeInsets.only(bottom: 12),

      padding:
      const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
        BorderRadius.circular(18),

        border: Border.all(
          color:
          const Color(0xFFE8DDF4),
        ),
      ),

      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          CircleAvatar(
            radius: 24,

            backgroundColor:
            isUserReview
                ? const Color(0xFFEDE7F6)
                : const Color(0xFFF3EAFB),

            child: Icon(
              isUserReview
                  ? Icons.person
                  : Icons.person_outline,

              color:
              primaryColor,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                if (isUserReview)
                  const Text(
                    'You',
                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                      color:
                      primaryColor,
                      fontSize: 14,
                    ),
                  ),

                if (rating != null)
                  Padding(
                    padding:
                    const EdgeInsets.only(
                      top: 3,
                      bottom: 5,
                    ),
                    child: Row(
                      children: [
                        ...List.generate(
                          5,
                              (index) {
                            return Icon(
                              index <
                                  rating
                                      .round()
                                  ? Icons.star
                                  : Icons.star_border,
                              color:
                              Colors.amber,
                              size: 17,
                            );
                          },
                        ),

                        const SizedBox(
                          width: 5,
                        ),

                        Text(
                          '${rating.toStringAsFixed(1)}/5',
                          style:
                          const TextStyle(
                            fontSize: 12,
                            fontWeight:
                            FontWeight.w600,
                            color:
                            Color(0xFF756A7E),
                          ),
                        ),
                      ],
                    ),
                  ),

                Text(
                  review,

                  style:
                  const TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color:
                    Color(0xFF625A6E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final Book book = widget.book;

    return Scaffold(
      backgroundColor: bgColor,

      appBar: AppBar(
        backgroundColor:
        const Color(0xFFF3EAFB),

        foregroundColor:
        const Color(0xFF67558F),

        elevation: 0,

        centerTitle: true,

        title: Text(
          book.title,

          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            onPressed:
            toggleFavorite,

            icon: Icon(
              isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,

              color: isFavorite
                  ? const Color(0xFFE58BA8)
                  : const Color(0xFF67558F),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding:
        const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            // ==================================================
            // BOOK COVER
            // ==================================================

            Center(
              child: Container(
                padding:
                const EdgeInsets.all(6),

                decoration:
                BoxDecoration(
                  color: Colors.white,

                  borderRadius:
                  BorderRadius.circular(20),

                  boxShadow: [
                    BoxShadow(
                      color:
                      const Color(
                        0xFF8B78C7,
                      ).withValues(
                        alpha: 0.15,
                      ),

                      blurRadius: 15,

                      offset:
                      const Offset(0, 6),
                    ),
                  ],
                ),

                child: ClipRRect(
                  borderRadius:
                  BorderRadius.circular(15),

                  child: Image.asset(
                    book.cover,

                    width: 180,
                    height: 250,

                    fit: BoxFit.cover,

                    errorBuilder:
                        (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return Container(
                        width: 180,
                        height: 250,

                        color:
                        const Color(
                          0xFFEDE7F6,
                        ),

                        child:
                        const Icon(
                          Icons
                              .menu_book_rounded,

                          size: 70,

                          color:
                          Color(
                            0xFF8B78C7,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // ==================================================
            // TITLE
            // ==================================================

            Text(
              book.title,

              style: const TextStyle(
                fontSize: 30,
                fontWeight:
                FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'by ${book.author}',

              style: const TextStyle(
                fontSize: 17,
                color:
                Color(0xFF8A8195),
              ),
            ),

            const SizedBox(height: 15),

            // ==================================================
            // RATING
            // ==================================================

            Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 12,
              ),

              decoration:
              BoxDecoration(
                color: Colors.white,

                borderRadius:
                BorderRadius.circular(15),

                border: Border.all(
                  color: borderColor,
                ),
              ),

              child: Row(
                children: [

                  const Icon(
                    Icons.star_rounded,
                    color: Colors.amber,
                    size: 30,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    '${book.rating.toStringAsFixed(1)} / 5.0',

                    style:
                    const TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                      color:
                      Color(0xFF665B78),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Text(
                    '(${book.ratings.length} ratings)',

                    style:
                    const TextStyle(
                      color:
                      Color(0xFF8A8195),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ==================================================
            // ABOUT BOOK
            // ==================================================

            Container(
              width: double.infinity,

              padding:
              const EdgeInsets.all(20),

              decoration:
              BoxDecoration(
                color: Colors.white,

                borderRadius:
                BorderRadius.circular(20),

                border: Border.all(
                  color: borderColor,
                  width: 1.5,
                ),
              ),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(
                    'About This Book',

                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 24,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    book.description,

                    style:
                    const TextStyle(
                      fontSize: 16,
                      height: 1.8,
                      color:
                      Color(0xFF625A6E),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // READER REVIEWS
            // ==================================================

            const Text(
              'Reader Reviews',

              style: TextStyle(
                color: primaryColor,
                fontSize: 24,
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            // INITIAL REVIEWS
            ...book.reviews.map(
                  (review) {
                return _reviewCard(
                  review: review,
                );
              },
            ),

            // USER REVIEWS
            ...book.userReviews.map(
                  (userReview) {
                return _reviewCard(
                  review:
                  userReview.review,

                  rating:
                  userReview.rating,

                  isUserReview: true,
                );
              },
            ),

            const SizedBox(height: 10),

            // ==================================================
            // WRITE REVIEW BUTTON
            // ==================================================

            SizedBox(
              width: double.infinity,
              height: 52,

              child:
              ElevatedButton.icon(
                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  primaryColor,

                  foregroundColor:
                  Colors.white,

                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                      15,
                    ),
                  ),
                ),

                onPressed:
                showReviewDialog,

                icon: const Icon(
                  Icons.rate_review,
                ),

                label: const Text(
                  'Write a Review',

                  style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}