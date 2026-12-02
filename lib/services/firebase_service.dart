import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // =========================================================
  // GET CURRENT USER NAME
  // =========================================================
  Future<String> getCurrentUserName() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User is not logged in.');

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    if (userDoc.exists) {
      final data = userDoc.data();
      final name = data?['name'];
      if (name != null && name.toString().trim().isNotEmpty) {
        return name.toString().trim();
      }
    }

    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }

    if (user.email != null && user.email!.trim().isNotEmpty) {
      return user.email!.split('@').first;
    }

    return 'Book Lover';
  }

  // =========================================================
  // GET ALL USERS (For Member List)
  // =========================================================
  Stream<QuerySnapshot<Map<String, dynamic>>> getAllUsers() {
    return _firestore.collection('users').snapshots();
  }

  // =========================================================
  // CREATE POST
  // =========================================================
  Future<void> createPost({required String text}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Please login first.');

    final userName = await getCurrentUserName();

    await _firestore.collection('posts').add({
      'userId': user.uid,
      'userName': userName,
      'userEmail': user.email ?? 'No Email',
      'text': text.trim(),
      'likes': 0,
      'likedBy': <String>[],
      'likedByNames': <String>[], // Store names for likes
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================================================
  // GET ALL POSTS
  // =========================================================
  Stream<QuerySnapshot<Map<String, dynamic>>> getPosts() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // =========================================================
  // DELETE POST
  // =========================================================
  Future<void> deletePost(String postId) async {
    await _firestore.collection('posts').doc(postId).delete();
  }

  // =========================================================
  // LIKE / UNLIKE
  // =========================================================
  Future<void> toggleLike({required String postId}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Please login first.');

    final userName = await getCurrentUserName();
    final postRef = _firestore.collection('posts').doc(postId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(postRef);
      if (!snapshot.exists) throw Exception('Post not found.');

      final data = snapshot.data() as Map<String, dynamic>;
      final List<dynamic> likedBy = List<dynamic>.from(data['likedBy'] ?? []);
      final List<dynamic> likedByNames = List<dynamic>.from(data['likedByNames'] ?? []);
      int likes = (data['likes'] ?? 0) as int;

      if (likedBy.contains(user.uid)) {
        // Unlike
        likedBy.remove(user.uid);
        likedByNames.remove(userName);
        if (likes > 0) likes--;
      } else {
        // Like
        likedBy.add(user.uid);
        likedByNames.add(userName);
        likes++;
      }

      transaction.update(postRef, {
        'likes': likes,
        'likedBy': likedBy,
        'likedByNames': likedByNames,
      });
    });
  }

  // =========================================================
  // ADD REPLY
  // =========================================================
  Future<void> addReply({required String postId, required String text}) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Please login first.');

    final userName = await getCurrentUserName();

    await _firestore.collection('posts').doc(postId).collection('replies').add({
      'userId': user.uid,
      'userName': userName,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // =========================================================
  // DELETE REPLY
  // =========================================================
  Future<void> deleteReply(String postId, String replyId) async {
    await _firestore
        .collection('posts')
        .doc(postId)
        .collection('replies')
        .doc(replyId)
        .delete();
  }

  // =========================================================
  // GET REPLIES
  // =========================================================
  Stream<QuerySnapshot<Map<String, dynamic>>> getReplies(String postId) {
    return _firestore
        .collection('posts')
        .doc(postId)
        .collection('replies')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }
}