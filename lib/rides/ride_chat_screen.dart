import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:metersay_app/l10n/app_localizations.dart';
import 'package:metersay_app/services/chat_service.dart';
import 'package:metersay_app/widgets/profile_avatar.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class RideChatScreen extends StatefulWidget {
  final int rideId;
  final String? driverName;
  final String? driverPhotoUrl;
  final String? autoNumber;
  final ChatService? chatService;

  const RideChatScreen({
    super.key,
    required this.rideId,
    this.driverName,
    this.driverPhotoUrl,
    this.autoNumber,
    this.chatService,
  });

  @override
  State<RideChatScreen> createState() => _RideChatScreenState();
}

class _RideChatScreenState extends State<RideChatScreen> {
  static const Color yellow = Color(0xFFFFD329);
  static const Color dark = Color(0xFF3C3A3A);

  late final ChatService _chatService;
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessageModel> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;

  WebSocketChannel? _channel;
  StreamSubscription? _wsSubscription;
  Timer? _reconnectTimer;
  Timer? _heartbeatTimer;
  bool _wsConnected = false;

  @override
  void initState() {
    super.initState();
    _chatService = widget.chatService ?? ChatService();
    _loadHistoryAndConnect();
  }

  @override
  void dispose() {
    _reconnectTimer?.cancel();
    _heartbeatTimer?.cancel();
    _wsSubscription?.cancel();
    _channel?.sink.close();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadHistoryAndConnect() async {
    await _loadHistory();
    await _connectWebSocket();
  }

  Future<void> _loadHistory() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final fetched = await _chatService.fetchMessages(widget.rideId);
      if (!mounted) return;
      setState(() {
        _messages = fetched;
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _connectWebSocket() async {
    if (!mounted) return;
    _wsSubscription?.cancel();
    _channel?.sink.close();
    _heartbeatTimer?.cancel();

    try {
      final token = await _chatService.getToken();
      if (!mounted || token == null || token.isEmpty) return;

      final channel = _chatService.connectWebSocket(widget.rideId, token);
      _channel = channel;

      _wsSubscription = channel.stream.listen(
        (raw) => _handleWebSocketEvent(raw),
        onError: (_) => _scheduleReconnect(),
        onDone: () => _scheduleReconnect(),
        cancelOnError: true,
      );

      await channel.ready;
      if (!mounted) return;
      _wsConnected = true;

      _heartbeatTimer = Timer.periodic(const Duration(seconds: 25), (_) {
        if (_wsConnected && _channel != null) {
          try {
            _channel!.sink.add(jsonEncode({'action': 'PING'}));
          } catch (_) {}
        }
      });

      // Acknowledge read on connect if there are driver messages
      if (_messages.any((m) => !m.isFromCustomer && m.status != 'READ')) {
        _chatService.markReadViaWebSocket(channel);
      }
    } catch (e) {
      debugPrint('RideChatScreen WebSocket connect error: $e');
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (!mounted) return;
    _wsConnected = false;
    _heartbeatTimer?.cancel();
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 4), () async {
      if (!mounted) return;
      try {
        final refreshed = await _chatService.fetchMessages(widget.rideId);
        if (mounted) {
          setState(() {
            _messages = refreshed;
          });
        }
      } catch (_) {}
      await _connectWebSocket();
    });
  }

  void _handleWebSocketEvent(dynamic raw) {
    if (!mounted) return;
    try {
      final Map<String, dynamic> data =
          raw is String ? jsonDecode(raw) : Map<String, dynamic>.from(raw);
      final String event = (data['event'] ?? '').toString().toUpperCase();

      if (event == 'MESSAGE' && data['message'] is Map<String, dynamic>) {
        final incoming = ChatMessageModel.fromJson(
          data['message'] as Map<String, dynamic>,
        );
        setState(() {
          final existingIdx = _messages.indexWhere((m) => m.id == incoming.id);
          if (existingIdx >= 0) {
            _messages[existingIdx] = incoming;
          } else {
            _messages = [..._messages, incoming];
          }
        });
        _scrollToBottom();

        if (!incoming.isFromCustomer && _channel != null && _wsConnected) {
          _chatService.markReadViaWebSocket(_channel!);
        }
      } else if (event == 'STATUS_UPDATE' && data['messageIds'] is List) {
        final String newStatus = (data['status'] ?? '').toString().toUpperCase();
        final Set<int> ids = (data['messageIds'] as List)
            .map((e) => e is int ? e : int.tryParse(e.toString()) ?? -1)
            .where((id) => id > 0)
            .toSet();
        if (ids.isEmpty || newStatus.isEmpty) return;

        setState(() {
          _messages = _messages.map((m) {
            if (!ids.contains(m.id)) return m;
            return m.copyWith(status: newStatus);
          }).toList();
        });
      } else if (event == 'ERROR' && data['message'] != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'].toString()),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      debugPrint('RideChatScreen parse event error: $e');
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _isSending = true;
    });
    _messageController.clear();

    try {
      if (_wsConnected && _channel != null) {
        _chatService.sendViaWebSocket(_channel!, text);
      } else {
        final saved = await _chatService.sendMessageRest(widget.rideId, text);
        if (mounted) {
          setState(() {
            if (!_messages.any((m) => m.id == saved.id)) {
              _messages = [..._messages, saved];
            }
          });
          _scrollToBottom();
        }
      }
    } catch (e) {
      // Fallback to REST if WebSocket sink failed mid-flight
      try {
        final saved = await _chatService.sendMessageRest(widget.rideId, text);
        if (mounted) {
          setState(() {
            if (!_messages.any((m) => m.id == saved.id)) {
              _messages = [..._messages, saved];
            }
          });
          _scrollToBottom();
        }
      } catch (restErr) {
        if (mounted) {
          _messageController.text = text;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(restErr.toString().replaceFirst('Exception: ', '')),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  String _formatTimestamp(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    final hour = local.hour > 12
        ? local.hour - 12
        : (local.hour == 0 ? 12 : local.hour);
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  Widget _buildStatusIcon(String status) {
    switch (status.toUpperCase()) {
      case 'READ':
        return const Icon(Icons.done_all, size: 15, color: Colors.blue);
      case 'DELIVERED':
        return const Icon(Icons.done_all, size: 15, color: Colors.black54);
      case 'SENT':
      default:
        return const Icon(Icons.done, size: 15, color: Colors.black54);
    }
  }

  @override
  Widget build(BuildContext context) {
    final driverDisplayName = (widget.driverName?.trim().isNotEmpty ?? false)
        ? widget.driverName!.trim()
        : context.tr('Driver');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 76,
              width: double.infinity,
              color: yellow,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.black, size: 26),
                  ),
                  ProfileAvatar(
                    photoUrl: widget.driverPhotoUrl,
                    width: 44,
                    height: 44,
                    isCircle: true,
                    backgroundColor: Colors.white,
                    placeholder: const Icon(
                      Icons.person,
                      size: 26,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driverDisplayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Geologica',
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        if (widget.autoNumber != null &&
                            widget.autoNumber!.trim().isNotEmpty)
                          Text(
                            widget.autoNumber!.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Inria Serif',
                              fontSize: 12,
                              color: Colors.black87,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Messages area
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: yellow),
                    )
                  : _errorMessage != null && _messages.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontFamily: 'Inria Serif',
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _loadHistoryAndConnect,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: yellow,
                                    foregroundColor: Colors.black,
                                  ),
                                  child: Text(context.tr('Retry')),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _messages.isEmpty
                          ? Center(
                              child: Text(
                                context.tr('No messages yet. Start chatting with your driver.'),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Inria Serif',
                                  fontSize: 15,
                                  color: Colors.grey[600],
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              itemCount: _messages.length,
                              itemBuilder: (context, index) {
                                final msg = _messages[index];
                                final bool isCustomer = msg.isFromCustomer;

                                return Align(
                                  alignment: isCustomer
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width * 0.75,
                                    ),
                                    margin: const EdgeInsets.symmetric(vertical: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isCustomer
                                          ? yellow
                                          : const Color(0xFFF1F1F1),
                                      borderRadius: BorderRadius.only(
                                        topLeft: const Radius.circular(16),
                                        topRight: const Radius.circular(16),
                                        bottomLeft: Radius.circular(
                                            isCustomer ? 16 : 4),
                                        bottomRight: Radius.circular(
                                            isCustomer ? 4 : 16),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            msg.content,
                                            style: const TextStyle(
                                              fontFamily: 'Inria Serif',
                                              fontSize: 15,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              _formatTimestamp(msg.createdAt),
                                              style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.black54,
                                              ),
                                            ),
                                            if (isCustomer) ...[
                                              const SizedBox(width: 4),
                                              _buildStatusIcon(msg.status),
                                            ],
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
            ),

            // Message input composer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE0E0E0)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F3F3),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _messageController,
                        textInputAction: TextInputAction.send,
                        maxLines: 3,
                        minLines: 1,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          hintText: context.tr('Type a message...'),
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(
                          fontFamily: 'Inria Serif',
                          fontSize: 15,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: dark,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _isSending ? null : _sendMessage,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(
                          Icons.send,
                          color: yellow,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
