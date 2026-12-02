import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/firebase_service.dart';
import 'create_post_screen.dart';
import 'discussion_screen.dart';

class CommunityScreen extends StatelessWidget {
  CommunityScreen({super.key});

  final FirebaseService _service = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Book Club Community',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          // ================= MEMBER LIST ICON =================
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                ),
                builder: (context) {
                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: _service.getAllUsers(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(child: Text('No members found.'));
                      }

                      // ================= DUPLICATE FILTER LOGIC =================
                      // Ekjon member ke ekbar dekhate email diye filter kora hocche
                      final allUsers = snapshot.data!.docs;
                      final Map<String, Map<String, dynamic>> uniqueUsers = {};

                      for (var doc in allUsers) {
                        final data = doc.data();
                        final email = data['email'] ?? '';
                        if (email.isNotEmpty && !uniqueUsers.containsKey(email)) {
                          uniqueUsers[email] = data;
                        }
                      }

                      final users = uniqueUsers.values.toList();
                      // ==========================================================

                      return Column(
                        children: [
                          // ================= TOTAL MEMBER COUNT =================
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF3EAFB),
                              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
                            ),
                            child: Text(
                              'Total Members: ${users.length}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF67558F),
                              ),
                            ),
                          ),
                          // ======================================================

                          Expanded(
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: users.length,
                              itemBuilder: (context, index) {
                                final data = users[index];
                                final name = data['name'] ?? 'Book Lover';
                                final email = data['email'] ?? 'No Email';

                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFFEDE7F6),
                                    child: Text(
                                      name[0].toUpperCase(),
                                      style: const TextStyle(
                                        color: Color(0xFF67558F),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(name),
                                  subtitle: Text(email),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
            icon: const Icon(Icons.group),
            tooltip: 'View Members',
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreatePostScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Start Discussion'),
      ),

      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _service.getPosts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Unable to load discussions.\n\n${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.groups_outlined, size: 80),
                    const SizedBox(height: 20),
                    const Text(
                      'No discussions yet',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    const Text('Be the first member to start a book discussion!', textAlign: TextAlign.center),
                    const SizedBox(height: 25),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CreatePostScreen()),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Start Discussion'),
                    ),
                  ],
                ),
              ),
            );
          }

          final posts = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final post = posts[index];
              final data = post.data();

              final String userName = data['userName'] ?? 'Book Lover';
              final String text = data['text'] ?? '';
              final int likes = data['likes'] ?? 0;
              final List<dynamic> likedBy = List<dynamic>.from(data['likedBy'] ?? []);
              final List<dynamic> likedByNames = List<dynamic>.from(data['likedByNames'] ?? []);

              final bool isLiked = currentUser != null && likedBy.contains(currentUser.uid);
              final bool isOwner = currentUser != null && data['userId'] == currentUser.uid;

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DiscussionScreen(
                          postId: post.id,
                          userName: userName,
                          text: text,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // USER ROW + DELETE BUTTON
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: const Color(0xFFEDE7F6),
                              child: Text(
                                userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                                style: const TextStyle(
                                  color: Color(0xFF67558F),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                userName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            // Delete Button (Only for Owner)
                            if (isOwner)
                              IconButton(
                                onPressed: () async {
                                  bool confirm = await showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Delete Post?'),
                                      content: const Text('Are you sure you want to delete this post?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(context, true),
                                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm) {
                                    await _service.deletePost(post.id);
                                  }
                                },
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                tooltip: 'Delete Post',
                              ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // POST TEXT
                        Text(
                          text,
                          style: const TextStyle(fontSize: 16, height: 1.4),
                        ),

                        const SizedBox(height: 15),

                        // LIKE + LIKED BY NAMES + REPLY
                        Row(
                          children: [
                            Icon(
                              isLiked ? Icons.favorite : Icons.favorite_border,
                              color: isLiked ? Colors.red : Colors.grey,
                              size: 22,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$likes',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 25),
                            const Icon(Icons.comment_outlined, size: 21, color: Colors.grey),
                            const SizedBox(width: 6),
                            const Text('Discussion', style: TextStyle(color: Colors.grey)),
                            const Spacer(),
                            const Icon(Icons.arrow_forward_ios, size: 15),
                          ],
                        ),

                        // LIKED BY NAMES
                        if (likedByNames.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Liked by: ${likedByNames.join(", ")}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}