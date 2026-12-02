import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/storage_service.dart';

// ======================================================
// FAVORITE BOOK LIST
// ======================================================

class FavoriteBookList extends ListBase<Book> {
  final List<Book> _items = [];

  final ValueNotifier<int> version = ValueNotifier<int>(0);

  void _notifyChange() {
    version.value++;
  }

  @override
  int get length => _items.length;

  @override
  set length(int newLength) {
    _items.length = newLength;

    _notifyChange();

    _saveFavorites();
  }

  @override
  Book operator [](int index) {
    return _items[index];
  }

  @override
  void operator []=(int index, Book value) {
    _items[index] = value;

    _notifyChange();

    _saveFavorites();
  }

  @override
  void add(Book book) {
    if (_items.contains(book)) {
      return;
    }

    _items.add(book);

    _notifyChange();

    _saveFavorites();
  }

  @override
  void addAll(Iterable<Book> booksToAdd) {
    bool changed = false;

    for (final book in booksToAdd) {
      if (!_items.contains(book)) {
        _items.add(book);
        changed = true;
      }
    }

    if (changed) {
      _notifyChange();

      _saveFavorites();
    }
  }

  @override
  bool remove(Object? book) {
    final removed = _items.remove(book);

    if (removed) {
      _notifyChange();

      _saveFavorites();
    }

    return removed;
  }

  @override
  void clear() {
    if (_items.isNotEmpty) {
      _items.clear();

      _notifyChange();

      _saveFavorites();
    }
  }

  Future<void> _saveFavorites() async {
    await StorageService.saveFavorites(
      _items.map((book) => book.title).toList(),
    );
  }

  Future<void> loadFavorites() async {
    final savedTitles = await StorageService.getFavorites();

    _items.clear();

    for (final book in books) {
      if (savedTitles.contains(book.title)) {
        _items.add(book);
      }
    }

    _notifyChange();
  }
}

// Global favorite list
final FavoriteBookList favoriteBooks = FavoriteBookList();

// ======================================================
// USER REVIEW STORAGE
// ======================================================

Future<void> saveUserReviews() async {
  final List<UserReview> allReviews = [];

  for (final book in books) {
    allReviews.addAll(book.userReviews);
  }

  await StorageService.saveUserReviews(allReviews);
}

Future<void> loadUserReviews() async {
  final savedReviews = await StorageService.getUserReviews();

  // Reset user reviews and ratings
  for (final book in books) {
    book.userReviews.clear();

    book.ratings
      ..clear()
      ..add(book.initialRating);
  }

  // Load saved reviews
  for (final review in savedReviews) {
    for (final book in books) {
      if (book.title == review.bookTitle) {
        book.addUserReview(review);
        break;
      }
    }
  }
}

// ======================================================
// BOOK LIST
// ======================================================

final List<Book> books = [
  Book(
    title: 'Bidrohi',
    author: 'Kazi Nazrul Islam',
    cover: 'assets/covers/Bidrohi.png',
    description:
    'Bidrohi is one of the most famous revolutionary poems by Kazi Nazrul Islam. The poem expresses freedom, courage, rebellion and the power of the human spirit.',
    rating: 4.8,
    reviews: [
      'A powerful and inspiring poem.',
      'One of the greatest works of Bengali literature.',
    ],
  ),

  Book(
    title: 'Agnibeena',
    author: 'Kazi Nazrul Islam',
    cover: 'assets/covers/Agnibeena.png',
    description:
    'Agnibeena is a famous collection of poems by Kazi Nazrul Islam. It represents rebellion, love, humanity and social awareness.',
    rating: 4.7,
    reviews: [
      'Very powerful collection of poems.',
      'Nazrul’s revolutionary spirit is beautifully expressed.',
    ],
  ),

  Book(
    title: 'Gitanjali',
    author: 'Rabindranath Tagore',
    cover: 'assets/covers/Gitanjali.png',
    description:
    'Gitanjali is a famous collection of poems by Rabindranath Tagore. It explores spirituality, nature, love and the relationship between humans and the divine.',
    rating: 4.9,
    reviews: [
      'Beautiful and deeply emotional.',
      'A timeless masterpiece.',
    ],
  ),

  Book(
    title: 'Shesher Kobita',
    author: 'Rabindranath Tagore',
    cover: 'assets/covers/Shesher_kobita.png',
    description:
    'Shesher Kobita is a romantic Bengali novel that tells the story of Amit and Labanya and explores love, relationships and individuality.',
    rating: 4.8,
    reviews: [
      'A beautiful romantic story.',
      'The characters are very memorable.',
    ],
  ),

  Book(
    title: 'Pather Panchali',
    author: 'Bibhutibhushan Bandyopadhyay',
    cover: 'assets/covers/Pather_panchali.png',
    description:
    'Pather Panchali portrays rural Bengali life through the experiences of Apu and Durga and their family.',
    rating: 4.9,
    reviews: [
      'A deeply touching story.',
      'The description of village life is wonderful.',
    ],
  ),

  Book(
    title: 'Devdas',
    author: 'Sarat Chandra Chattopadhyay',
    cover: 'assets/covers/Devdas.png',
    description:
    'Devdas is a tragic love story about Devdas, Paro and Chandramukhi. It explores love, separation and social barriers.',
    rating: 4.6,
    reviews: [
      'A very emotional story.',
      'The characters are unforgettable.',
    ],
  ),

  Book(
    title: 'Lalsalu',
    author: 'Syed Waliullah',
    cover: 'assets/covers/Lalshalu.png',
    description:
    'Lalsalu explores rural society, religion, power and manipulation through the story of Majid.',
    rating: 4.5,
    reviews: [
      'A thought-provoking novel.',
      'The social message is very strong.',
    ],
  ),

  Book(
    title: 'Hajar Bachhar Dhore',
    author: 'Zahir Raihan',
    cover: 'assets/covers/Hajar_bachhar_dhore.png',
    description:
    'Hajar Bachhar Dhore portrays the lives, struggles and traditions of rural Bengali people over generations.',
    rating: 4.7,
    reviews: [
      'A meaningful and realistic novel.',
      'Very interesting portrayal of village life.',
    ],
  ),

  Book(
    title: 'Aparajito',
    author: 'Bibhutibhushan Bandyopadhyay',
    cover: 'assets/covers/Aparajito.png',
    description:
    'Aparajito continues the journey of Apu as he grows up and experiences education, family, loss and dreams.',
    rating: 4.8,
    reviews: [
      'A beautiful continuation of Apu’s journey.',
      'Very emotional and inspiring.',
    ],
  ),

  Book(
    title: 'Aranyak',
    author: 'Bibhutibhushan Bandyopadhyay',
    cover: 'assets/covers/Aranyak.png',
    description:
    'Aranyak describes the beauty of forests and the complex relationship between humans and nature.',
    rating: 4.7,
    reviews: [
      'Beautiful description of nature.',
      'A unique and memorable novel.',
    ],
  ),
];