import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/item.dart';
import '../models/message.dart';
import '../services/messages_service.dart';
import '../services/socket_service.dart';
import '../services/cache_service.dart';

class ChatPage extends StatefulWidget {
  final Item item;
  final String sellerName;
  final dynamic sellerId;

  const ChatPage({
    super.key,
    required this.item,
    required this.sellerName,
    required this.sellerId,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];
  bool _isLoading = true;
  String? _authToken;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _initializeSocket();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    // Clean up socket listeners
    SocketService.removeAllListeners();
    SocketService.leaveConversation(widget.sellerId);
    super.dispose();
  }

  // Silent refresh method - refreshes messages without showing loading indicators
  Future<void> _silentRefreshMessages() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.user?.userId;

      if (currentUserId != null && widget.sellerId != null && widget.sellerId is int) {
        final messages = await MessagesService.getConversationMessages(widget.sellerId);

        if (mounted) {
          setState(() {
            _messages = messages;
          });
        }
      }
    } catch (e) {
      debugPrint('Silent refresh failed: $e');
      // Don't show error to user for silent refresh
    }
  }

  // Initialize socket connection and listeners
  Future<void> _initializeSocket() async {
    try {
      // Get token from cache service
      _authToken = await CacheService.getCachedAuthToken();

      if (_authToken != null && widget.sellerId != null && widget.sellerId is int) {
        // Initialize socket connection
        await SocketService.initSocket(_authToken!);

        // Join conversation
        SocketService.joinConversation(widget.sellerId);

        // Listen for new messages
        SocketService.onNewMessage((Message message) {
          if (mounted && (message.senderId == widget.sellerId || message.receiverId == widget.sellerId)) {
            setState(() {
              _messages.add(message);
            });
            _scrollToBottom();
          }
        });

        // Listen for typing indicators
        SocketService.onTyping((int senderId, bool isTyping) {
          if (mounted && senderId == widget.sellerId) {
            setState(() {
              _isTyping = isTyping;
            });
          }
        });
      }
    } catch (e) {
      debugPrint('Failed to initialize socket connection: $e');
    }
  }

  // Handle typing events
  void _onTypingChanged(String text) {
    if (widget.sellerId != null && widget.sellerId is int) {
      final isCurrentlyTyping = text.isNotEmpty;
      if (isCurrentlyTyping != _isTyping) {
        setState(() {
          _isTyping = isCurrentlyTyping;
        });
        SocketService.sendTyping(widget.sellerId, isCurrentlyTyping);
      }
    }
  }

  // Manual refresh messages with loading indicator
  Future<void> _refreshMessages() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.user?.userId;

      if (currentUserId != null && widget.sellerId != null && widget.sellerId is int) {
        final messages = await MessagesService.getConversationMessages(widget.sellerId);

        if (mounted) {
          setState(() {
            _messages = messages;
          });

          // Scroll to bottom after refresh
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom();
          });

          // Show success feedback only for manual refresh (not pull-to-refresh)
          if (!_isLoading) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Messages refreshed'),
                duration: Duration(seconds: 1),
              ),
            );
          }
        }
      } else {
        if (mounted && !_isLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unable to refresh: Invalid user data')),
          );
        }
      }
    } catch (e) {
      if (mounted && !_isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to refresh messages: $e')),
        );
      }
    }
  }

  // Manual refresh with loading indicator (for button press)
  void _manualRefresh() {
    setState(() => _isLoading = true);
    _refreshMessages().then((_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.user?.userId;

      if (currentUserId != null && widget.sellerId != null && widget.sellerId is int) {
        final messages = await MessagesService.getConversationMessages(widget.sellerId);

        setState(() {
          _messages = messages;
          _isLoading = false;
        });

        // Scroll to bottom after loading messages
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unable to load messages: Invalid user data')),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load messages: $e')),
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    final messageText = _messageController.text.trim();
    debugPrint('ChatPage: _sendMessage called with text: "$messageText"');

    if (messageText.isEmpty) {
      debugPrint('ChatPage: Message text is empty, returning');
      return;
    }

    // Silent send - no loading indicators
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final currentUserId = authProvider.user?.userId;
      debugPrint('ChatPage: Current user ID: $currentUserId');
      debugPrint('ChatPage: Widget seller ID: ${widget.sellerId} (type: ${widget.sellerId.runtimeType})');
      debugPrint('ChatPage: Item ID: ${widget.item.item_id}');

      if (currentUserId != null && widget.sellerId != null && widget.sellerId is int) {
        debugPrint('ChatPage: All validation passed, attempting to send message');

        // Send via socket for real-time delivery
        SocketService.sendMessage(
          receiverId: widget.sellerId,
          messageBody: messageText,
        );

        // Also send via HTTP API for persistence
        await MessagesService.sendMessage(
          senderId: currentUserId,
          receiverId: widget.sellerId,
          messageBody: messageText,
          itemId: widget.item.item_id,
        );
        debugPrint('ChatPage: Message sent successfully via service');

        // Add message to local list immediately for instant UI feedback
        final newMessage = Message(
          messageId: DateTime.now().millisecondsSinceEpoch, // Temporary ID
          senderId: currentUserId,
          receiverId: widget.sellerId,
          messageBody: messageText,
          sentAt: DateTime.now(),
          itemId: widget.item.item_id!,
        );
        debugPrint('ChatPage: Created local message object');

        setState(() {
          _messages.add(newMessage);
          _messageController.clear();
        });
        debugPrint('ChatPage: Updated local state and cleared controller');

        _scrollToBottom();
        debugPrint('ChatPage: Scrolled to bottom');

        // Silent refresh from database after a short delay to sync with server
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            _silentRefreshMessages();
          }
        });
      } else {
        debugPrint('ChatPage: Validation failed:');
        debugPrint('  - currentUserId: $currentUserId (null: ${currentUserId == null})');
        debugPrint('  - widget.sellerId: ${widget.sellerId} (null: ${widget.sellerId == null})');
        debugPrint('  - widget.sellerId is int: ${widget.sellerId is int}');

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unable to send message: Invalid user data')),
          );
        }
      }
    } catch (e) {
      debugPrint('ChatPage: Exception occurred: $e');
      debugPrint('ChatPage: Exception type: ${e.runtimeType}');
      debugPrint('ChatPage: Exception stack trace: ${e.toString()}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
        );
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUserId = authProvider.user?.userId;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF264653),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(
                widget.sellerName.isNotEmpty ? widget.sellerName[0].toUpperCase() : 'S',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.sellerName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    widget.item.item_name ?? 'Item',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _manualRefresh,
            tooltip: 'Refresh Messages',
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'info') {
                // Show item details
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(widget.item.item_name ?? 'Item Details'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price: ${widget.item.formattedPrice}'),
                        Text('Condition: ${widget.item.condition ?? 'N/A'}'),
                        if (widget.item.description != null)
                          Text('Description: ${widget.item.description}'),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'info',
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 20),
                    SizedBox(width: 8),
                    Text('Item Info'),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.more_vert),
            tooltip: 'More options',
          ),
        ],
      ),
      body: Column(
        children: [
          // Item Preview Banner
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                  ),
                  child: widget.item.image_url != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            widget.item.image_url!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.inventory_2, size: 20);
                            },
                          ),
                        )
                      : const Icon(Icons.inventory_2, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.item_name ?? 'Unknown Item',
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        widget.item.formattedPrice,
                        style: const TextStyle(
                          color: Color(0xFF264653),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Messages List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Refreshing messages...',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : _messages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.chat_bubble_outline,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No messages yet',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start a conversation about this item',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _manualRefresh,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF264653),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: _refreshMessages,
                              color: const Color(0xFF264653),
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(16),
                                itemCount: _messages.length,
                                itemBuilder: (context, index) {
                                  final message = _messages[index];
                                  final isCurrentUser = message.senderId == currentUserId;

                                  return _MessageBubble(
                                    message: message,
                                    isCurrentUser: isCurrentUser,
                                  );
                                },
                              ),
                            ),
                          ),
                          // Typing indicator
                          if (_isTyping)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: Row(
                                children: [
                                  Text(
                                    '${widget.sellerName} is typing...',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[400]!),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
          ),

          // Message Input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onChanged: _onTypingChanged,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF264653),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: Colors.white,
                    ),
                    tooltip: 'Send Message',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;
  final bool isCurrentUser;

  const _MessageBubble({
    required this.message,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isCurrentUser
              ? const Color(0xFF264653)
              : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isCurrentUser ? const Radius.circular(16) : const Radius.circular(4),
            bottomRight: isCurrentUser ? const Radius.circular(4) : const Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.messageBody ?? 'Message',
              style: TextStyle(
                color: isCurrentUser ? Colors.white : Colors.black87,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.sentAt ?? DateTime.now()),
              style: TextStyle(
                color: isCurrentUser ? Colors.white70 : Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
