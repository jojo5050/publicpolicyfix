import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../l10n/app_localizations.dart';

class CountryChatScreen extends StatefulWidget {
  final String userCountry; // e.g., "Nigeria" or "Ghana"
  final String userName;

  const CountryChatScreen({
    super.key,
    required this.userCountry,
    required this.userName,
  });

  @override
  State<CountryChatScreen> createState() => _CountryChatScreenState();
}

class _CountryChatScreenState extends State<CountryChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;


  String get _cleanCountry =>
      widget.userCountry.trim().isEmpty ? 'Nigeria' : widget.userCountry.trim();

  String get _countryNameOnly {
    final stripped = _cleanCountry
        .replaceAll(RegExp(r'[^\p{L}\s\-\.\(\)]', unicode: true), '')
        .trim();
    return stripped.isEmpty ? 'Nigeria' : stripped;
  }

  String get _roomId =>
      'country_${_cleanCountry.toLowerCase().replaceAll(' ', '_')}';

  CollectionReference get _messagesRef =>
      FirebaseFirestore.instance
          .collection('policy_chats')
          .doc(_roomId)
          .collection('messages');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showCountryNoticeDialog();
    });
  }

  void _showCountryNoticeDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF162C46),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFF39C12), width: 1),
        ),
        title: Row(
          children: [
            const Icon(Icons.verified_user_rounded, color: Color(0xFFF39C12)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$_cleanCountry Citizens Room',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Welcome to the $_countryNameOnly Policy Discussion Room.\n\n'
              'For focused national dialogue, this room is strictly restricted to registered members from $_countryNameOnly. '
              'Only citizens in $_countryNameOnly can read or send messages here.',
          style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF39C12),
              foregroundColor: const Color(0xFF0F2137),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'I Understand',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session expired. Please sign in again.')),
      );
      return;
    }

    setState(() => _isSending = true);
    _messageController.clear();

    try {
      await _messagesRef.add({
        'sender_id': currentUser.uid,
        'sender_name': widget.userName,
        'sender_country': _cleanCountry,
        'text': text,
        'platform': 'mobile',
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint(' Failed to send message: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to send message: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Sending...';
    final dt = timestamp.toDate();
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF0F2137),
      appBar: AppBar(
        backgroundColor: const Color(0xFF162C46),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$_cleanCountry Chat Room',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
             Text(
              AppLocalizations.of(context)!.country_restricted_forum,
              style: TextStyle(color: Color(0xFFF39C12), fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.group_rounded, color: Colors.white),
            tooltip: AppLocalizations.of(context)!.room_members,
            onPressed: _showCountryMembersSheet,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: Color(0xFFF39C12)),
            tooltip: AppLocalizations.of(context)!.room_rules,
            onPressed: _showCountryNoticeDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Persistent Top Notice Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF39C12).withOpacity(0.12),
              border: const Border(
                bottom: BorderSide(color: Color(0xFFF39C12), width: 0.6),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  color: Color(0xFFF39C12),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Strictly for $_countryNameOnly Members only",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Real-Time Country Messages Stream
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
            stream: _messagesRef
                .orderBy('created_at', descending: true)
                .limit(50)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Access restricted or error loading messages:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFF39C12)),
                );
              }

              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                     "No messages in the $_cleanCountry Room yet.\nBe the first to start the conversation!",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                );
              }

              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>? ?? {};
                  final isMe = data['sender_id'] == currentUid;
                  final senderName = data['sender_name'] ?? 'Member';
                  final text = data['text'] ?? '';
                  final timestamp = data['created_at'] as Timestamp?;

                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isMe
                            ? const Color(0xFFF39C12)
                            : const Color(0xFF162C46),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isMe ? 16 : 4),
                          bottomRight: Radius.circular(isMe ? 4 : 16),
                        ),
                        border: isMe
                            ? null
                            : Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isMe)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                senderName,
                                style: const TextStyle(
                                  color: Color(0xFFF39C12),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          Text(
                            text,
                            style: TextStyle(
                              color: isMe ? const Color(0xFF0F2137) : Colors.white,
                              fontSize: 14,
                              fontWeight: isMe ? FontWeight.w500 : FontWeight.normal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Text(
                              _formatTimestamp(timestamp),
                              style: TextStyle(
                                color: isMe
                                    ? const Color(0xFF0F2137).withOpacity(0.7)
                                    : Colors.white54,
                                fontSize: 10,
                              ),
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
          ),

          // Message Input Bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFF162C46),
                border: Border(top: BorderSide(color: Colors.white12)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white),
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.type_a_message,
                        hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                        filled: true,
                        fillColor: const Color(0xFF0F2137),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFFF39C12),
                    radius: 22,
                    child: IconButton(
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Color(0xFF0F2137),
                        size: 20,
                      ),
                      onPressed: _isSending ? null : _sendMessage,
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

  void _showCountryMembersSheet() {
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF162C46),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Column(
              children: [
                // Drag Handle & Header
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$_cleanCountry Room Members',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white70),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),

                // Real-Time Filtered List of Users in This Country
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .where('country', isEqualTo: _cleanCountry)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error loading members: ${snapshot.error}',
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Color(0xFFF39C12)),
                      );
                    }

                    final members = snapshot.data?.docs ?? [];
                    if (members.isEmpty) {
                      return Center(
                        child: Text(
                          'No members found in $_cleanCountry yet.',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      );
                    }

                    return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: members.length,
                      separatorBuilder: (_, __) =>
                      const Divider(color: Colors.white10, height: 1),
                      itemBuilder: (context, index) {
                        final userData = members[index].data() as Map<String, dynamic>? ?? {};
                        final name = (userData['name'] ?? 'Member').toString();
                        final state = (userData['state'] ?? '').toString();
                        final avatarUrl = (userData['avatar'] ?? '').toString();
                        final isMe = userData['uid'] == currentUid;

                        // Generate initials fallback if no avatar URL is stored
                        final initials = name.trim().isNotEmpty
                            ? name.trim()[0].toUpperCase()
                            : 'M';

                        return ListTile(
                          onTap: isMe
                            ? null
                            : () {
                          Navigator.of(ctx).pop(); // Close the bottom sheet
                          showDialog(
                            context: context,
                            builder: (dialogCtx) => AlertDialog(
                              backgroundColor: const Color(0xFF162C46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: const BorderSide(color: Color(0xFFF39C12), width: 0.8),
                              ),
                              title: Text(
                                name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              content: Text(
                                'Location: ${[userData['city'], state].where((e) => (e ?? '').toString().isNotEmpty).join(', ')}',
                                style: const TextStyle(color: Colors.white70, fontSize: 14),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(dialogCtx).pop(),
                                  child: const Text('Close', style: TextStyle(color: Colors.white60)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF39C12),
                                    foregroundColor: const Color(0xFF0F2137),
                                  ),
                                  onPressed: () {
                                    Navigator.of(dialogCtx).pop();
                                    final currentText = _messageController.text;
                                    _messageController.text = '$currentText@$name ';
                                    _messageController.selection = TextSelection.fromPosition(
                                      TextPosition(offset: _messageController.text.length),
                                    );
                                  },
                                  child: const Text('Mention in Chat', style: TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        },
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor:
                            const Color(0xFFF39C12).withOpacity(0.2),
                            backgroundImage: avatarUrl.isNotEmpty
                                ? NetworkImage(avatarUrl)
                                : null,
                            child: avatarUrl.isEmpty
                                ? Text(
                              initials,
                              style: const TextStyle(
                                color: Color(0xFFF39C12),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            )
                                : null,
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isMe)
                                Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF39C12)
                                        .withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'You',
                                    style: TextStyle(
                                      color: Color(0xFFF39C12),
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Text(
                             state,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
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
  }
}