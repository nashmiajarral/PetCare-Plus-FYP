import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:petcare/utils/app_colors.dart';
import 'package:petcare/screens/services/chat_service.dart';
import 'package:petcare/screens/chat/video_call_screen.dart';
import 'package:intl/intl.dart';
import 'dart:async';

class ChatScreen extends StatefulWidget {
  final int    appointmentId;
  final String otherPersonName;
  final String myRole;       // 'client' or 'doctor'
  final int    myUserId;
  final int    otherUserId;

  const ChatScreen({
    super.key,
    required this.appointmentId,
    required this.otherPersonName,
    required this.myRole,
    required this.myUserId,
    required this.otherUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> with WidgetsBindingObserver {
  final _ctrl   = TextEditingController();
  final _scroll = ScrollController();

  IO.Socket? _socket;
  List<ChatMessage> _messages = [];
  bool _loading     = true;
  bool _socketReady = false;    // true once onConnect fires
  Timer? _pollingTimer;

  // ── Polling fallback ──────────────────────────────────────────────
  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      final history = await ChatService.getHistory(widget.appointmentId);
      if (!mounted) return;
      bool updated = false;
      for (final msg in history) {
        if (!_messages.any((m) => m.id == msg.id)) {
          _messages.add(msg);
          updated = true;
        }
      }
      if (updated) {
        setState(() {});
        _scrollToBottom();
      }
    });
  }

  void _stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initChat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-join room if app comes back to foreground
    if (state == AppLifecycleState.resumed && _socketReady) {
      ChatService.joinRoom(widget.appointmentId);
    }
  }

  Future<void> _initChat() async {
    // 1. Load history first so user sees past messages immediately
    final history = await ChatService.getHistory(widget.appointmentId);
    if (!mounted) return;
    setState(() { _messages = history; _loading = false; });
    _scrollToBottom();

    // 2. Connect / reuse socket
    _socket = ChatService.connect();

    _socket!.onConnect((_) {
      debugPrint('[Socket] Connected! Joining room for appointment ${widget.appointmentId}');
      ChatService.joinRoom(widget.appointmentId);
      if (mounted) setState(() => _socketReady = true);
      _stopPolling(); // socket OK — no need to poll
    });

    _socket!.onDisconnect((data) {
      debugPrint('[Socket] Disconnected: $data');
      if (mounted) setState(() => _socketReady = false);
      _startPolling(); // fall back to polling while socket is down
    });

    _socket!.onConnectError((data) {
      debugPrint('[Socket] Connection Error: $data');
      if (mounted) setState(() => _socketReady = false);
      _startPolling();
    });

    _socket!.onError((data) {
      debugPrint('[Socket] Error: $data');
    });

    _socket!.on('receive_message', (data) {
      debugPrint('[Socket] Received message event: $data');
      try {
        final msg = ChatMessage.fromJson(Map<String, dynamic>.from(data));
        if (!mounted) return;
        setState(() {
          // Find matching optimistic message to replace in-place
          final optIndex = _messages.indexWhere((m) =>
              m.id < 0 &&
              m.senderId == msg.senderId &&
              m.message == msg.message);

          if (optIndex != -1) {
            _messages[optIndex] = msg;
          } else {
            if (!_messages.any((m) => m.id == msg.id)) {
              _messages.add(msg);
            }
          }
        });
        _scrollToBottom();
      } catch (e, stack) {
        debugPrint('[Socket] Error parsing receive_message: $e\n$stack');
      }
    });



    _socket!.on('incoming_call', (data) {
      debugPrint('[Socket] Incoming call: $data');
      final String callerName = data['callerName'] ?? 'Someone';
      _showIncomingCallDialog(callerName);
    });

    // If already connected (singleton reuse), join room right away
    if (_socket!.connected) {
      debugPrint('[Socket] Socket already connected, joining room immediately');
      ChatService.joinRoom(widget.appointmentId);
      setState(() => _socketReady = true);
      _stopPolling();
    } else {
      debugPrint('[Socket] Socket not connected yet, starting fallback polling');
      // Start polling now; will stop when socket connects
      _startPolling();
    }
  }

  void _sendMessage() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _ctrl.clear();

    // ── Optimistic UI: show bubble instantly ────────────────────────
    final tempId = -(DateTime.now().millisecondsSinceEpoch);
    final optimistic = ChatMessage(
      id:            tempId,
      appointmentId: widget.appointmentId,
      senderId:      widget.myUserId,
      senderRole:    widget.myRole,
      message:       text,
      createdAt:     DateTime.now().toUtc().toIso8601String(),
    );
    setState(() => _messages.add(optimistic));
    _scrollToBottom();

    if (_socketReady) {
      // Send via socket (instant real-time broadcast)
      ChatService.sendViaSocket(
        appointmentId: widget.appointmentId,
        senderId:      widget.myUserId,
        senderRole:    widget.myRole,
        message:       text,
      );
    } else {
      // Fallback: send via REST POST
      final newMsg = await ChatService.sendMessage(
        appointmentId: widget.appointmentId,
        message:       text,
      );
      if (!mounted) return;

      if (newMsg != null) {
        setState(() {
          _messages.removeWhere((m) => m.id == tempId);
          if (!_messages.any((m) => m.id == newMsg.id)) {
            _messages.add(newMsg);
          }
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopPolling();
    ChatService.disconnect();
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }



  // ── Incoming call dialog ──────────────────────────────────────────
  void _showIncomingCallDialog(String caller) {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.videocam_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            const Text('Incoming Call', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text('$caller is calling you. Would you like to join the video consultation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Decline', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _openVideoCall();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  void _openVideoCall() {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => VideoCallScreen(
        appointmentId: widget.appointmentId,
        channelName:   'appt_${widget.appointmentId}',
        myUserId:      widget.myUserId,
      ),
    )).then((_) {
      // Rejoin socket room when returning from video call (socket may have
      // been cleaned up by VideoCallScreen)
      if (mounted && ChatService.isConnected) {
        ChatService.joinRoom(widget.appointmentId);
      }
    });
  }

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return DateFormat('h:mm a').format(dt);
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: Text(
                widget.otherPersonName.isNotEmpty
                    ? widget.otherPersonName[0].toUpperCase()
                    : '?',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.otherPersonName,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Row(
                  children: [
                    Container(
                      width: 7, height: 7,
                      decoration: BoxDecoration(
                        color: _socketReady ? Colors.greenAccent : Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _socketReady ? 'Connected' : 'Connecting...',
                      style: const TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Video call button
          IconButton(
            icon: const Icon(Icons.videocam_rounded, size: 26),
            tooltip: 'Start Video Call',
            onPressed: () {
              ChatService.initiateCall(
                widget.appointmentId,
                widget.myRole == 'doctor' ? 'Doctor' : 'Patient',
              );
              _openVideoCall();
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ── Messages ─────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        itemCount: _messages.length,
                        itemBuilder: (_, i) => _buildBubble(_messages[i]),
                      ),
          ),

          // ── Input bar ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, -2))],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: const Color(0xFFF0F4F8),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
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

  Widget _buildBubble(ChatMessage msg) {
    final isMine = msg.senderId == widget.myUserId;
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        decoration: BoxDecoration(
          color: isMine ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft:     const Radius.circular(18),
            topRight:    const Radius.circular(18),
            bottomLeft:  Radius.circular(isMine ? 18 : 4),
            bottomRight: Radius.circular(isMine ? 4 : 18),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(msg.message,
                style: TextStyle(
                  color: isMine ? Colors.white : const Color(0xFF1E293B),
                  fontSize: 15,
                )),
            const SizedBox(height: 4),
            Text(_formatTime(msg.createdAt),
                style: TextStyle(
                  fontSize: 10,
                  color: isMine ? Colors.white60 : Colors.grey,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.chat_bubble_outline_rounded, size: 64, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        Text('No messages yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
        const SizedBox(height: 4),
        Text('Say hello to start the consultation!',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
      ],
    ),
  );
}
