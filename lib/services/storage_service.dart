import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';

class StorageService {
  static const String nameKey = 'user_name';
  static const String emailKey = 'user_email';
  static const String imagePathKey = 'profile_image_path';

  static const String favoritesKey = 'favorite_books';
  static const String userReviewsKey = 'user_reviews';

  // =========================
  // NAME
  // =========================

  static Future<void> saveName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(nameKey, name);
  }

  static Future<String> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(nameKey) ?? 'Book Lover';
  }

  // =========================
  // EMAIL
  // =========================

  static Future<void> saveEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(emailKey, email);
  }

  static Future<String> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(emailKey) ?? 'booklover@example.com';
  }

  // =========================
  // PROFILE IMAGE
  // =========================

  static Future<void> saveImagePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(imagePathKey, path);
  }

  static Future<String?> getImagePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(imagePathKey);
  }

  // =========================
  // FAVORITES
  // =========================

  static Future<void> saveFavorites(
      List<String> favoriteTitles,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      favoritesKey,
      jsonEncode(favoriteTitles),
    );
  }

  static Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString(favoritesKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(data);

      return decoded
          .map((item) => item.toString())
          .toList();
    } catch (e) {
      return [];
    }
  }

  // =========================
  // USER REVIEWS
  // =========================

  static Future<void> saveUserReviews(
      List<UserReview> reviews,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    final List<Map<String, dynamic>> data =
    reviews.map((review) => review.toJson()).toList();

    await prefs.setString(
      userReviewsKey,
      jsonEncode(data),
    );
  }

  static Future<List<UserReview>> getUserReviews() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString(userReviewsKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(data);

      return decoded.map((item) {
        final Map<String, dynamic> map =
        Map<String, dynamic>.from(item as Map);

        return UserReview.fromJson(map);
      }).toList();
    } catch (e) {
      return [];
    }
  }
}