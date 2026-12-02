import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../services/firebase_service.dart';

class DiscussionScreen extends StatefulWidget {
  final String postId;
  final String userName;
  final String text;

  const DiscussionScreen({
    super.key,
    required this.postId,
    required this.userName,
    required this.text,
  });

  @override
  State<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends State<DiscussionScreen> {
  final FirebaseService _service = FirebaseService();
  final TextEditingController _replyController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first.')),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      await _service.addReply(postId: widget.postId, text: text);
      _replyController.clear();
      FocusScope.of(context).unfocus();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send reply.\n$e')),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _toggleLike() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first.')),
      );
      return;
    }

    try {
      await _service.toggleLike(postId: widget.postId);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update like.\n$e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Discussion')),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .doc(widget.postId)
                  .snapshots(),
              builder: (context, postSnapshot) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ================= POST CARD =================
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // USER + DELETE BUTTON
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: const Color(0xFFEDE7F6),
                                    child: Text(
                                      widget.userName.isNotEmpty
                                          ? widget.userName[0].toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        color: Color(0xFF67558F),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    widget.userName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                  const Spacer(),
                                  // DELETE POST (Only for Owner)
                                  if (postSnapshot.hasData && postSnapshot.data!.exists)
                                    if (postSnapshot.data!['userId'] == currentUser?.uid)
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
                                            await _service.deletePost(widget.postId);
                                            if (context.mounted) Navigator.pop(context);
                                          }
                                        },
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      ),
                                ],
                              ),

                              const SizedBox(height: 18),

                              // POST TEXT
                              Text(
                                widget.text,
                                style: const TextStyle(fontSize: 17, height: 1.5),
                              ),

                              const SizedBox(height: 15),

                              // LIKE BUTTON + LIKED BY NAMES
                              if (postSnapshot.hasData)
                                _buildLikeSection(postSnapshot.data!, currentUser),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      // ================= REPLIES TITLE =================
                      const Text(
                        'Replies',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),

                      // ================= REPLIES LIST =================
                      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                        stream: _service.getReplies(widget.postId),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.all(20),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          if (snapshot.hasError) {
                            return Text('Could not load replies.\n${snapshot.error}');
                          }
                          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 25),
                              child: Center(
                                child: Column(
                                  children: [
                                    Icon(Icons.chat_bubble_outline, size: 45, color: Colors.grey),
                                    SizedBox(height: 10),
                                    Text('No replies yet.', style: TextStyle(color: Colors.grey)),
                                    SizedBox(height: 5),
                                    Text('Be the first member to reply!', style: TextStyle(color: Colors.grey)),
                                  ],
                                ),
                              ),
                            );
                          }

                          final replies = snapshot.data!.docs;

                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: replies.length,
                            itemBuilder: (context, index) {
                              final replyDoc = replies[index];
                              final data = replyDoc.data();
                              final String userName = data['userName'] ?? 'Book Lover';
                              final String text = data['text'] ?? '';
                              final bool isReplyOwner = data['userId'] == currentUser?.uid;

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: const Color(0xFFF3EAFB),
                                        child: Text(
                                          userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                                          style: const TextStyle(
                                            color: Color(0xFF67558F),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  userName,
                                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                                ),
                                                const Spacer(),
                                                // DELETE REPLY (Only for Owner)
                                                if (isReplyOwner)
                                                  GestureDetector(
                                                    onTap: () async {
                                                      bool confirm = await showDialog(
                                                        context: context,
                                                        builder: (context) => AlertDialog(
                                                          title: const Text('Delete Reply?'),
                                                          content: const Text('Are you sure?'),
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
                                                        await _service.deleteReply(widget.postId, replyDoc.id);
                                                      }
                                                    },
                                                    child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(text, style: const TextStyle(height: 1.4)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // ================= REPLY BOX =================
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(blurRadius: 6, offset: Offset(0, -2), color: Colors.black12),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _replyController,
                      minLines: 1,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Write a reply...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFF8B78C7),
                    child: IconButton(
                      onPressed: _isSending ? null : _sendReply,
                      icon: _isSending
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= LIKE SECTION WIDGET =================
  Widget _buildLikeSection(DocumentSnapshot<Map<String, dynamic>> snapshot, User? currentUser) {
    final data = snapshot.data();
    if (data == null) return const SizedBox();

    final int likes = data['likes'] ?? 0;
    final List<dynamic> likedBy = List<dynamic>.from(data['likedBy'] ?? []);
    final List<dynamic> likedByNames = List<dynamic>.from(data['likedByNames'] ?? []);
    final bool isLiked = currentUser != null && likedBy.contains(currentUser.uid);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: _toggleLike,
              icon: Icon(
                isLiked ? Icons.favorite : Icons.favorite_border,
                color: isLiked ? Colors.red : Colors.grey,
                size: 28,
              ),
            ),
            Text(
              '$likes likes',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        if (likedByNames.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 8.0, top: 4),
            child: Text(
              'Liked by: ${likedByNames.join(", ")}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }
}