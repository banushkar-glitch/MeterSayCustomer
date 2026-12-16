import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'api_config.dart';
import 'auth_service.dart';

class ChatMessageModel {
  final int id;
  final int rideId;
  final int senderId;
  final String senderName;
  final String senderRole;
  final String content;
  final String status;
  final DateTime? createdAt;
  final DateTime? deliveredAt;
  final DateTime? readAt;

  const ChatMessageModel({
    required this.id,
    required this.rideId,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.content,
    required this.status,
    this.createdAt,
    this.deliveredAt,
    this.readAt,
  });

  bool get isFromCustomer => senderRole.trim().toUpperCase() == 'CUSTOMER';

  ChatMessageModel copyWith({
    String? status,
    DateTime? deliveredAt,
    DateTime? readAt,
  }) {
    return ChatMessageModel(
      id: id,
      rideId: rideId,
      senderId: senderId,
      senderName: senderName,
      senderRole: senderRole,
      content: content,
      status: status ?? this.status,
      createdAt: createdAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      readAt: readAt ?? this.readAt,
    );
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: _parseInt(json['id']) ?? 0,
      rideId: _parseInt(json['rideId']) ?? 0,
      senderId: _parseInt(json['senderId']) ?? 0,
      senderName: (json['senderName'] ?? '').toString(),
      senderRole: (json['senderRole'] ?? 'CUSTOMER').toString().toUpperCase(),
      content: (json['content'] ?? '').toString(),
      status: (json['status'] ?? 'SENT').toString().toUpperCase(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.tryParse(json['deliveredAt'].toString())
          : null,
      readAt: json['readAt'] != null
          ? DateTime.tryParse(json['readAt'].toString())
          : null,
    );
  }

  static int? _parseInt(dynamic val) {
    if (val == null) return null;
    if (val is int) return val;
    return int.tryParse(val.toString());
  }
}

class ChatService {
  final AuthService _authService;

  ChatService({AuthService? authService})
      : _authService = authService ?? AuthService();

  static Uri buildWebSocketUri(int rideId, String token, {String? baseUrl}) {
    final apiUri = Uri.parse(baseUrl ?? ApiConfig.baseUrl);
    final wsScheme = apiUri.scheme == 'https' ? 'wss' : 'ws';
    return Uri(
      scheme: wsScheme,
      host: apiUri.host,
      port: apiUri.hasPort ? apiUri.port : null,
      path: '/ws/chat',
      queryParameters: {
        'rideId': '$rideId',
        'token': token,
      },
    );
  }

  Future<String?> getToken() => _authService.getToken();

  Future<List<ChatMessageModel>> fetchMessages(int rideId) async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('User not logged in');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/rides/$rideId/chat/messages');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> decoded = jsonDecode(response.body);
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ChatMessageModel.fromJson)
          .toList();
    }

    String msg = 'Failed to load chat history (${response.statusCode})';
    try {
      final err = jsonDecode(response.body);
      if (err is Map && err['message'] != null) {
        msg = err['message'].toString();
      }
    } catch (_) {}
    throw Exception(msg);
  }

  Future<ChatMessageModel> sendMessageRest(int rideId, String content) async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('User not logged in');
    }

    final url = Uri.parse('${ApiConfig.baseUrl}/rides/$rideId/chat/messages');
    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'content': content.trim()}),
        )
        .timeout(const Duration(seconds: 8));

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ChatMessageModel.fromJson(decoded);
    }

    String msg = 'Failed to send message (${response.statusCode})';
    try {
      final err = jsonDecode(response.body);
      if (err is Map && err['message'] != null) {
        msg = err['message'].toString();
      }
    } catch (_) {}
    throw Exception(msg);
  }

  Future<void> markAsReadRest(int rideId) async {
    try {
      final token = await _authService.getToken();
      if (token == null || token.isEmpty) return;

      final url = Uri.parse('${ApiConfig.baseUrl}/rides/$rideId/chat/read');
      await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('ChatService markAsReadRest error: $e');
    }
  }

  WebSocketChannel connectWebSocket(int rideId, String token) {
    final uri = buildWebSocketUri(rideId, token);
    return WebSocketChannel.connect(uri);
  }

  void sendViaWebSocket(WebSocketChannel channel, String content) {
    channel.sink.add(jsonEncode({
      'action': 'SEND',
      'content': content.trim(),
    }));
  }

  void markReadViaWebSocket(WebSocketChannel channel) {
    channel.sink.add(jsonEncode({'action': 'READ'}));
  }
}
