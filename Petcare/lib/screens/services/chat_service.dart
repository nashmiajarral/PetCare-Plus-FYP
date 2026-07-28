import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:petcare/config/api_config.dart';
import 'package:petcare/screens/data/current_user.dart';

class ChatMessage {
  final int id;
  final int appointmentId;
  final int senderId;
  final String senderRole;
  final String message;
  final String createdAt;

  ChatMessage({
    required this.id,
    required this.appointmentId,
    required this.senderId,
    required this.senderRole,
    required this.message,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id:            json['id'] ?? 0,
        appointmentId: json['appointment_id'] ?? 0,
        senderId:      json['sender_id'] ?? 0,
        senderRole:    json['sender_role'] ?? '',
        message:       json['message'] ?? '',
        createdAt:     json['created_at'] ?? '',
      );
}

class ChatService {
  static IO.Socket? _socket;
  static const String _baseUrl = '${ApiConfig.serverBaseUrl}/api/chat';
  static const String _wsUrl   =  ApiConfig.serverBaseUrl;

  // ── Connect to Socket.io ──────────────────────────────────────────
  // Returns existing connected socket if available, otherwise creates a new one.
  static IO.Socket connect() {
    if (_socket != null && _socket!.connected) {
      return _socket!;
    }
    // Clean up any stale socket before creating a new one
    _socket?.dispose();
    _socket = null;

    _socket = IO.io(_wsUrl, IO.OptionBuilder()
        // Use both transports — polling first allows the server to upgrade
        // to WebSocket. Forcing websocket-only fails when there's a proxy.
        .setTransports(['polling', 'websocket'])
        .disableAutoConnect()
        .enableReconnection()
        .setReconnectionAttempts(10)
        .setReconnectionDelay(1500)
        .build());
    _socket!.connect();
    return _socket!;
  }

  static bool get isConnected => _socket?.connected ?? false;

  static void joinRoom(int appointmentId) {
    _socket?.emit('join_room', {'appointmentId': appointmentId});
  }

  // ── Send via socket (primary) ─────────────────────────────────────
  // The server's `send_message` handler saves to DB AND broadcasts
  // `receive_message` to all room members instantly — no HTTP round-trip.
  static void sendViaSocket({
    required int    appointmentId,
    required int    senderId,
    required String senderRole,
    required String message,
  }) {
    _socket?.emit('send_message', {
      'appointmentId': appointmentId,
      'senderId':      senderId,
      'senderRole':    senderRole,
      'message':       message,
    });
  }

  // ── Send via REST (fallback when socket is not connected) ─────────
  static Future<ChatMessage?> sendMessage({
    required int    appointmentId,
    required String message,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_baseUrl/$appointmentId'),
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type':  'application/json',
        },
        body: jsonEncode({'message': message}),
      );
      if (res.statusCode == 201) {
        return ChatMessage.fromJson(jsonDecode(res.body));
      }
      print('sendMessage HTTP ${res.statusCode}: ${res.body}');
    } catch (e) {
      print('sendMessage error: $e');
    }
    return null;
  }

  // ── Call signaling ────────────────────────────────────────────────
  static void initiateCall(int appointmentId, String callerName) {
    _socket?.emit('call_user', {
      'appointmentId': appointmentId,
      'callerName':    callerName,
    });
  }

  /// Signals the OTHER party that this user has ended the call.
  static void terminateCall(int appointmentId) {
    _socket?.emit('end_call', {
      'appointmentId': appointmentId,
    });
  }

  // ── Heartbeat (crash recovery) ────────────────────────────────────
  static void startCallHeartbeat(int appointmentId) {
    _socket?.emit('join_call', {
      'appointmentId': appointmentId,
    });
  }

  static void endCallHeartbeat() {
    _socket?.emit('leave_call');
  }

  // ── call_ended listener ───────────────────────────────────────────
  static void onCallEnded(Function callback) {
    _socket?.off('call_ended');          // remove previous before re-adding
    _socket?.on('call_ended', (_) => callback());
  }

  static void offCallEnded() {
    _socket?.off('call_ended');
  }

  // ── Cleanup ───────────────────────────────────────────────────────
  static void disconnect() {
    _socket?.dispose();
    _socket = null;
  }

  // ── Fetch message history (REST) ──────────────────────────────────
  static Future<List<ChatMessage>> getHistory(int appointmentId) async {
    try {
      final res = await http.get(
        Uri.parse('$_baseUrl/$appointmentId'),
        headers: {'Authorization': 'Bearer $authToken'},
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((j) => ChatMessage.fromJson(j)).toList();
      }
      print('getHistory HTTP ${res.statusCode}: ${res.body}');
    } catch (e) {
      print('getHistory error: $e');
    }
    return [];
  }
}
