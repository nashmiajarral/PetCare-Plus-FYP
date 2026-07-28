import 'package:flutter/material.dart';
import 'package:petcare/screens/models/chat_message.dart';
import 'package:petcare/screens/services/ai_service.dart';

// ─────────────────────────────────────────────────────────────
// MAIN FAB — shows two buttons stacked
// Usage in Scaffold:
//   floatingActionButton: const AIChatFAB(),               // user
//   floatingActionButton: const AIChatFAB(isAdmin: true),  // admin
// ─────────────────────────────────────────────────────────────
class AIChatFAB extends StatelessWidget {
  final bool isAdmin;
  const AIChatFAB({super.key, this.isAdmin = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!isAdmin) ...[
          _LabeledFAB(
            label: "Symptom Checker",
            icon: Icons.health_and_safety_outlined,
            color: Colors.green,
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const SymptomCheckerPanel(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        _LabeledFAB(
          label: "Support",
          icon: Icons.smart_toy_outlined,
          color: Colors.blue,
          onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => AIChatPanel(isAdmin: isAdmin),
          ),
        ),
      ],
    );
  }
}

class _LabeledFAB extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _LabeledFAB({required this.label, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))],
          ),
          child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
        ),
        const SizedBox(width: 8),
        FloatingActionButton(
          heroTag: label,
          mini: true,
          backgroundColor: color,
          onPressed: onTap,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// CUSTOMER SUPPORT PANEL → /chat
// ─────────────────────────────────────────────────────────────
class AIChatPanel extends StatefulWidget {
  final bool isAdmin;
  const AIChatPanel({super.key, this.isAdmin = false});

  @override
  State<AIChatPanel> createState() => _AIChatPanelState();
}

class _AIChatPanelState extends State<AIChatPanel> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _messages.add(ChatMessage(
      text: widget.isAdmin
          ? "Hi Admin! 👋 I can help you navigate the dashboard — managing appointments, doctors, users, products, or orders."
          : "Hi there! 👋 I'm the PetCare+ support assistant. I can help you navigate the app — adding pets, booking appointments, or browsing the marketplace.",
      isUser: false,
      timestamp: DateTime.now(),
    ));
  }

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _loading) return;
    setState(() { _messages.add(ChatMessage(text: text, isUser: true, timestamp: DateTime.now())); _loading = true; });
    _ctrl.clear();
    _scrollToBottom();
    try {
      final reply = await AIService.chat(text);
      setState(() { _messages.add(ChatMessage(text: reply, isUser: false, timestamp: DateTime.now())); });
    } catch (e) {
      setState(() { _messages.add(ChatMessage(text: "Sorry, couldn't reach support. Please try again.", isUser: false, timestamp: DateTime.now())); });
    } finally {
      setState(() => _loading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    return _BaseChatSheet(
      title: "Customer Support",
      subtitle: widget.isAdmin ? "Admin Assistant" : "App Navigator",
      headerColor: Colors.blue,
      headerIcon: Icons.smart_toy_outlined,
      hintText: "Ask anything about the app…",
      messages: _messages,
      loading: _loading,
      scroll: _scroll,
      onSend: _send,
      ctrl: _ctrl,
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SYMPTOM CHECKER PANEL → /predict-symptom
// ─────────────────────────────────────────────────────────────
class SymptomCheckerPanel extends StatefulWidget {
  const SymptomCheckerPanel({super.key});
  @override
  State<SymptomCheckerPanel> createState() => _SymptomCheckerPanelState();
}

class _SymptomEntry {
  final String query;
  final Map<String, dynamic>? result;
  const _SymptomEntry({required this.query, required this.result});
}

class _SymptomCheckerPanelState extends State<SymptomCheckerPanel> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<_SymptomEntry> _entries = [];
  bool _loading = false;

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }

  Future<void> _analyze() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _loading) return;
    setState(() { _entries.add(_SymptomEntry(query: text, result: null)); _loading = true; });
    _ctrl.clear();
    _scrollToBottom();
    try {
      final result = await AIService.predictSymptom(text);
      setState(() { _entries.last = _SymptomEntry(query: text, result: result); });
    } catch (e) {
      setState(() { _entries.last = _SymptomEntry(query: text, result: {'diagnosis': 'Could not reach symptom checker. Please try again.', 'urgency': 'low'}); });
    } finally {
      setState(() => _loading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      height: MediaQuery.of(context).size.height * 0.72 + bottomInset,
      decoration: const BoxDecoration(color: Color(0xffF5F6FA), borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
            child: Row(
              children: [
                const CircleAvatar(backgroundColor: Colors.green, radius: 18, child: Icon(Icons.health_and_safety_outlined, color: Colors.white, size: 20)),
                const SizedBox(width: 10),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Symptom Checker", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text("AI Veterinary Analysis", style: TextStyle(color: Colors.grey, fontSize: 12)),
                ]),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(height: 1),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.green.shade200)),
            child: const Row(children: [
              Icon(Icons.info_outline, color: Colors.green, size: 16),
              SizedBox(width: 8),
              Expanded(child: Text("Describe your pet's symptoms in detail for the best diagnosis.", style: TextStyle(color: Colors.green, fontSize: 12))),
            ]),
          ),
          Expanded(
            child: _entries.isEmpty
                ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.pets, size: 48, color: Colors.grey),
                    SizedBox(height: 12),
                    Text("Describe your pet's symptoms below", style: TextStyle(color: Colors.grey)),
                  ]))
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: _entries.length,
                    itemBuilder: (_, i) => _SymptomResultCard(entry: _entries[i]),
                  ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(left: 20, bottom: 4),
              child: Row(children: [
                _TypingDot(delay: 0), SizedBox(width: 4),
                _TypingDot(delay: 150), SizedBox(width: 4),
                _TypingDot(delay: 300), SizedBox(width: 8),
                Text("Analyzing symptoms…", style: TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
            ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottomInset),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _analyze(),
                    maxLines: 2, minLines: 1,
                    decoration: InputDecoration(
                      hintText: "e.g. My cat is vomiting and not eating…",
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true, fillColor: const Color(0xffF5F6FA),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _analyze,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 46, height: 46,
                    decoration: BoxDecoration(color: _loading ? Colors.grey.shade300 : Colors.green, shape: BoxShape.circle),
                    child: Icon(Icons.search_rounded, color: _loading ? Colors.grey : Colors.white, size: 20),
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

// ─────────────────────────────────────────────────────────────
// SYMPTOM RESULT CARD
// ─────────────────────────────────────────────────────────────
class _SymptomResultCard extends StatelessWidget {
  final _SymptomEntry entry;
  const _SymptomResultCard({required this.entry});

  Color _urgencyColor(String u) { switch (u.toLowerCase()) { case 'high': return Colors.red; case 'medium': return Colors.orange; default: return Colors.green; } }
  IconData _urgencyIcon(String u) { switch (u.toLowerCase()) { case 'high': return Icons.warning_rounded; case 'medium': return Icons.info_rounded; default: return Icons.check_circle_rounded; } }

  @override
  Widget build(BuildContext context) {
    final result = entry.result;
    final urgency = result?['urgency'] ?? 'low';
    final diagnosis = result?['diagnosis'] ?? 'Analyzing…';
    final color = _urgencyColor(urgency);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))),
          child: Row(children: [
            const Icon(Icons.pets, color: Colors.blueGrey, size: 16), const SizedBox(width: 8),
            Expanded(child: Text(entry.query, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87))),
          ]),
        ),
        if (result == null)
          const Padding(padding: EdgeInsets.all(14), child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.3))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(_urgencyIcon(urgency), color: color, size: 14), const SizedBox(width: 6),
                Text("${urgency.toUpperCase()} URGENCY", style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Text(diagnosis, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5)),
          ),
          if (urgency.toLowerCase() == 'high')
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.shade200)),
              child: const Row(children: [
                Icon(Icons.emergency, color: Colors.red, size: 16), SizedBox(width: 8),
                Expanded(child: Text("Please visit a veterinarian immediately.", style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 12))),
              ]),
            ),
        ],
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// SHARED BASE CHAT SHEET
// ─────────────────────────────────────────────────────────────
class _BaseChatSheet extends StatelessWidget {
  final String title, subtitle, hintText;
  final Color headerColor;
  final IconData headerIcon;
  final List<ChatMessage> messages;
  final bool loading;
  final ScrollController scroll;
  final VoidCallback onSend;
  final TextEditingController ctrl;

  const _BaseChatSheet({required this.title, required this.subtitle, required this.hintText, required this.headerColor, required this.headerIcon, required this.messages, required this.loading, required this.scroll, required this.onSend, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      height: MediaQuery.of(context).size.height * 0.72 + bottomInset,
      decoration: const BoxDecoration(color: Color(0xffF5F6FA), borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 16, 10),
            child: Row(children: [
              CircleAvatar(backgroundColor: headerColor, radius: 18, child: Icon(headerIcon, color: Colors.white, size: 20)),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: messages.length,
              itemBuilder: (_, i) => _MessageBubble(msg: messages[i]),
            ),
          ),
          if (loading)
            const Padding(
              padding: EdgeInsets.only(left: 20, bottom: 4),
              child: Row(children: [
                _TypingDot(delay: 0), SizedBox(width: 4),
                _TypingDot(delay: 150), SizedBox(width: 4),
                _TypingDot(delay: 300), SizedBox(width: 8),
                Text("AI is thinking…", style: TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
            ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottomInset),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: ctrl,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  decoration: InputDecoration(
                    hintText: hintText, hintStyle: const TextStyle(color: Colors.grey),
                    filled: true, fillColor: const Color(0xffF5F6FA),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: onSend,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 46, height: 46,
                  decoration: BoxDecoration(color: loading ? Colors.grey.shade300 : headerColor, shape: BoxShape.circle),
                  child: Icon(Icons.send_rounded, color: loading ? Colors.grey : Colors.white, size: 20),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// MESSAGE BUBBLE
// ─────────────────────────────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final ChatMessage msg;
  const _MessageBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            const CircleAvatar(radius: 14, backgroundColor: Colors.blue, child: Icon(Icons.smart_toy_outlined, color: Colors.white, size: 14)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser ? Colors.blue : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18), topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Text(msg.text, style: TextStyle(color: isUser ? Colors.white : Colors.black87, fontSize: 14, height: 1.4)),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 8),
            const CircleAvatar(radius: 14, backgroundColor: Color(0xffE3EDFF), child: Icon(Icons.person, color: Colors.blue, size: 16)),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// TYPING DOTS
// ─────────────────────────────────────────────────────────────
class _TypingDot extends StatefulWidget {
  final int delay;
  const _TypingDot({required this.delay});
  @override
  State<_TypingDot> createState() => _TypingDotState();
}

class _TypingDotState extends State<_TypingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    Future.delayed(Duration(milliseconds: widget.delay), () { if (mounted) _ctrl.repeat(reverse: true); });
    _anim = Tween(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(width: 7, height: 7, decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle)),
    );
  }
}
