import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:petcare/screens/services/chat_service.dart';
import 'package:petcare/utils/app_colors.dart';

const String _agoraAppId = '57092bdc2ca74bb1b11ab2dd17af6ebb';
const String _backendBase = 'http://192.168.1.13:5000';

class VideoCallScreen extends StatefulWidget {
  final int    appointmentId;
  final String channelName;
  final int    myUserId;

  const VideoCallScreen({
    super.key,
    required this.appointmentId,
    required this.channelName,
    required this.myUserId,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  RtcEngine?  _engine;
  int?        _remoteUid;
  bool        _localVideoOn = true;
  bool        _micOn        = true;
  bool        _speakerOn    = true;
  bool        _joined       = false;
  String?     _errorMsg;
  Timer?      _joinTimeout;

  @override
  void initState() {
    super.initState();
    _initAgora();
    // Timeout: if we haven't joined within 20s show a useful error
    _joinTimeout = Timer(const Duration(seconds: 20), () {
      if (mounted && !_joined) {
        setState(() => _errorMsg =
            'Could not connect to the video call. Check your network and try again.');
      }
    });
  }

  Future<void> _initAgora() async {
    try {
      // 1. Request permissions — only on Android & iOS
      bool permissionsGranted = true;
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final cameraStatus = await Permission.camera.request();
        final micStatus    = await Permission.microphone.request();
        if (cameraStatus.isDenied || micStatus.isDenied) {
          permissionsGranted = false;
        }
      }

      if (!permissionsGranted) {
        if (mounted) {
          setState(() => _errorMsg = 'Camera and microphone permissions are required for video calls.');
        }
        return;
      }

      // 2. Fetch token from backend
      final token = await _fetchToken(widget.channelName, widget.myUserId);

      // 3. Register heartbeat so the server can detect abrupt disconnects
      ChatService.startCallHeartbeat(widget.appointmentId);

      // 3. Listen for the other party ending the call
      ChatService.onCallEnded(() {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Call ended by the other participant'),
            behavior: SnackBarBehavior.floating,
          ));
          _endCall(notifyOtherParty: false); // already ended — no need to re-signal
        }
      });

      // 4. Create and initialise Agora engine
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(RtcEngineContext(appId: _agoraAppId));

      // 5. Register event handlers
      _engine!.registerEventHandler(RtcEngineEventHandler(
        onError: (err, msg) {
          debugPrint('Agora error $err: $msg');
          if (mounted) {
            setState(() => _errorMsg = 'Video call error ($err). Please go back and try again.');
          }
        },
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint('Joined channel: ${connection.channelId}');
          _joinTimeout?.cancel();
          if (mounted) setState(() => _joined = true);
          // Enable speaker AFTER joining — calling before join corrupts
          // Android audio state and blocks onJoinChannelSuccess.
          _engine?.setEnableSpeakerphone(true);
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          debugPrint('Remote user joined: $remoteUid');
          if (mounted) setState(() => _remoteUid = remoteUid);
        },
        onUserOffline: (connection, remoteUid, reason) {
          debugPrint('Remote user left: $remoteUid');
          if (mounted) setState(() => _remoteUid = null);
        },
      ));

      // 6. Enable video and start local preview
      await _engine!.enableVideo();
      await _engine!.startPreview();

      // 7. Join the channel with the fetched token
      await _engine!.joinChannel(
        token:     token,
        channelId: widget.channelName,
        uid:       widget.myUserId,
        options:   const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
        ),
      );
    } catch (e) {
      debugPrint('_initAgora error: $e');
      if (mounted) {
        setState(() => _errorMsg = 'Failed to start video call: $e');
      }
    }
  }

  /// Fetches a short-lived Agora RTC token from our backend.
  Future<String> _fetchToken(String channelName, int uid) async {
    final base = kIsWeb
        ? 'http://192.168.1.13:5000'
        : _backendBase;
    try {
      final response = await http.post(
        Uri.parse('$base/api/agora/token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'channelName': channelName, 'uid': uid}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['token'] as String;
      } else {
        debugPrint('Token fetch failed: ${response.body}');
        return ''; // fallback to no-token (will fail if cert enabled)
      }
    } catch (e) {
      debugPrint('Token fetch error: $e');
      return '';
    }
  }

  @override
  void dispose() {
    _joinTimeout?.cancel();
    ChatService.endCallHeartbeat();
    ChatService.offCallEnded();
    // Fire-and-forget: these are async native calls but dispose() MUST be
    // synchronous in Flutter — do NOT await here. Wrapped in try-catch to
    // ensure super.dispose() is always called even if native cleanup throws.
    try {
      _engine?.leaveChannel();
      _engine?.release();
    } catch (e) {
      debugPrint('Error during Agora cleanup: $e');
    }
    super.dispose();  // called synchronously as Flutter requires
  }

  // ── Controls ──────────────────────────────────────────────────────

  void _toggleMic() async {
    setState(() => _micOn = !_micOn);
    await _engine?.muteLocalAudioStream(!_micOn);
  }

  void _toggleCamera() async {
    setState(() => _localVideoOn = !_localVideoOn);
    await _engine?.muteLocalVideoStream(!_localVideoOn);
  }

  void _toggleSpeaker() async {
    setState(() => _speakerOn = !_speakerOn);
    await _engine?.setEnableSpeakerphone(_speakerOn);
  }

  void _switchCamera() async {
    await _engine?.switchCamera();
  }

  /// Ends the call.
  /// [notifyOtherParty] — set false when the other party already ended it
  /// (so we don't send a redundant end_call back).
  void _endCall({bool notifyOtherParty = true}) {
    if (notifyOtherParty) {
      ChatService.terminateCall(widget.appointmentId); // signals the other user
    }
    ChatService.endCallHeartbeat();
    ChatService.offCallEnded();
    if (mounted) Navigator.pop(context);
  }

  // ── Build ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // Error state
    if (_errorMsg != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent, size: 56),
                  const SizedBox(height: 16),
                  Text(
                    _errorMsg!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Remote video (full screen) ────────────────────────────
            _remoteUid != null
                ? AgoraVideoView(
                    controller: VideoViewController.remote(
                      rtcEngine:  _engine!,
                      canvas:     VideoCanvas(uid: _remoteUid),
                      connection: RtcConnection(channelId: widget.channelName),
                    ),
                  )
                : Container(
                    color: const Color(0xFF1A1A2E),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _joined
                              ? Column(
                                  children: [
                                    Icon(Icons.person_rounded, size: 72, color: Colors.white.withOpacity(0.3)),
                                    const SizedBox(height: 16),
                                    const Text('Waiting for the other person to join...',
                                        style: TextStyle(color: Colors.white60, fontSize: 14),
                                        textAlign: TextAlign.center),
                                  ],
                                )
                              : Column(
                                  children: [
                                    const CircularProgressIndicator(color: Colors.white),
                                    const SizedBox(height: 16),
                                    const Text('Connecting to video call...',
                                        style: TextStyle(color: Colors.white70)),
                                  ],
                                ),
                        ],
                      ),
                    ),
                  ),

            // ── Local video (corner PiP) ──────────────────────────────
            if (_joined)
              Positioned(
                top: 16, right: 16,
                child: GestureDetector(
                  onTap: _switchCamera,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 110, height: 150,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade900,
                        border: Border.all(color: AppColors.primary, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _localVideoOn
                          ? AgoraVideoView(
                              controller: VideoViewController(
                                rtcEngine: _engine!,
                                canvas:    const VideoCanvas(uid: 0),
                              ),
                            )
                          : const Center(
                              child: Icon(Icons.videocam_off, color: Colors.white54, size: 32),
                            ),
                    ),
                  ),
                ),
              ),

            // ── Controls bar ──────────────────────────────────────────
            Positioned(
              bottom: 40, left: 0, right: 0,
              child: Column(
                children: [
                  // Labels row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildLabel(_micOn ? 'Mute' : 'Unmute'),
                        const SizedBox(width: 42),
                        // _buildLabel(_speakerOn ? 'Speaker' : 'Earpiece'),
                        // const SizedBox(width: 52),
                        const SizedBox(width: 40),     // end call has no label
                        const SizedBox(width: 52),
                        _buildLabel(_localVideoOn ? 'Cam Off' : 'Cam On'),
                        // const SizedBox(width: 42),
                        // _buildLabel('Flip'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Buttons row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _CallButton(
                        icon:    _micOn ? Icons.mic_rounded : Icons.mic_off_rounded,
                        color:   _micOn ? Colors.white : Colors.orange,
                        bgColor: Colors.white24,
                        onTap:   _toggleMic,
                      ),
                      const SizedBox(width: 14),
                      // _CallButton(
                      //   icon:    _speakerOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                      //   color:   _speakerOn ? Colors.white : Colors.orange,
                      //   bgColor: Colors.white24,
                      //   onTap:   _toggleSpeaker,
                      // ),
                      const SizedBox(width: 14),
                      _CallButton(
                        icon:    Icons.call_end_rounded,
                        color:   Colors.white,
                        bgColor: Colors.red,
                        size:    66,
                        onTap:   () => _endCall(),
                      ),
                      const SizedBox(width: 14),
                      _CallButton(
                        icon:    _localVideoOn ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                        color:   _localVideoOn ? Colors.white : Colors.orange,
                        bgColor: Colors.white24,
                        onTap:   _toggleCamera,
                      ),
                      const SizedBox(width: 14),
                      // _CallButton(
                      //   icon:    Icons.switch_camera_rounded,
                      //   color:   Colors.white,
                      //   bgColor: Colors.white24,
                      //   onTap:   _switchCamera,
                      // ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Top bar ───────────────────────────────────────────────
            Positioned(
              top: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black54, Colors.transparent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8, height: 8,
                          decoration: BoxDecoration(
                            color: _joined ? Colors.greenAccent : Colors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'PetCare+ Video Call',
                          style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                        ),
                      ],
                    ),
                    Text(
                      _remoteUid != null ? 'In Call' : 'Connecting...',
                      style: TextStyle(
                        color: _remoteUid != null ? Colors.greenAccent : Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
    text,
    style: const TextStyle(color: Colors.white54, fontSize: 10),
  );
}

class _CallButton extends StatelessWidget {
  final IconData     icon;
  final Color        color;
  final Color        bgColor;
  final VoidCallback onTap;
  final double       size;

  const _CallButton({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.onTap,
    this.size = 54,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: size, height: size,
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: size * 0.45),
    ),
  );
}
