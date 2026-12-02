class UserReview {
  final String bookTitle;
  final double rating;
  final String review;

  UserReview({
    required this.bookTitle,
    required this.rating,
    required this.review,
  });

  Map<String, dynamic> toJson() {
    return {
      'bookTitle': bookTitle,
      'rating': rating,
      'review': review,
    };
  }

  factory UserReview.fromJson(Map<String, dynamic> json) {
    return UserReview(
      bookTitle: json['bookTitle'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      review: json['review'] ?? '',
    );
  }
}

class Book {
  final String title;
  final String author;
  final String cover;
  final String description;

  // Initial rating
  final double initialRating;

  // All ratings = initial rating + user ratings
  final List<double> ratings;

  // Initial/public reviews
  final List<String> reviews;

  // ONLY user's reviews
  final List<UserReview> userReviews;

  Book({
    required this.title,
    required this.author,
    required this.cover,
    required this.description,
    required double rating,
    required this.reviews,
    List<UserReview>? userReviews,
  })  : initialRating = rating,
        ratings = [rating],
        userReviews = userReviews ?? [];

  // Average rating
  double get rating {
    if (ratings.isEmpty) {
      return 0;
    }

    double total = 0;

    for (double value in ratings) {
      total += value;
    }

    return total / ratings.length;
  }

  // Add user's rating + review
  void addUserReview(UserReview newReview) {
    userReviews.add(newReview);
    ratings.add(newReview.rating);
  }
}