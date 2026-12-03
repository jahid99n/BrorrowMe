import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

/// Chat tab: list of conversations.
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final owners = app.chats.keys.toList();
          return MaxWidth(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('Chats', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: owners.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, indent: 76),
                  itemBuilder: (context, i) {
                    final o = owners[i];
                    final msgs = app.chats[o]!;
                    final last = msgs.isEmpty ? null : msgs.last;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: Avatar(image: app.chatAvatars[o], name: o, size: 48),
                      title: Text(o, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        last == null ? 'Say hi 👋' : '${last.me ? 'You: ' : ''}${last.text}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: last == null
                          ? null
                          : Text(fmtTime(last.time), style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                      onTap: () => Navigator.push(
                          context, MaterialPageRoute(builder: (_) => ChatScreen(owner: o))),
                    );
                  },
                ),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.owner});
  final String owner;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return;
    app.sendMessage(widget.owner, t);
    _ctrl.clear();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = app.chatItems[widget.owner];
    return Scaffold(
      appBar: AppBar(
        leading: const BackCircle(),
        titleSpacing: 0,
        title: Row(children: [
          Avatar(image: app.chatAvatars[widget.owner], name: widget.owner, size: 38),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.owner, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const Text('Online now', style: TextStyle(fontSize: 12, color: AppColors.teal)),
          ]),
        ]),
      ),
      body: ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final msgs = app.chats[widget.owner] ?? [];
          _scrollDown();
          return Column(children: [
            if (item != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: AppColors.bg,
                child: Row(children: [
                  SizedBox(width: 44, height: 44, child: ItemImage(item.image, radius: 8)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('${item.priceLabel} · ${item.condition}',
                          style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                    ]),
                  ),
                  typeTag(item),
                ]),
              ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                itemCount: msgs.length,
                itemBuilder: (context, i) {
                  final m = msgs[i];
                  return Align(
                    alignment: m.me ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: m.me ? AppColors.darkTeal : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(m.me ? 16 : 4),
                          bottomRight: Radius.circular(m.me ? 4 : 16),
                        ),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(m.text, style: TextStyle(color: m.me ? Colors.white : AppColors.text)),
                        const SizedBox(height: 2),
                        Text(fmtTime(m.time),
                            style: TextStyle(fontSize: 10.5, color: m.me ? Colors.white70 : AppColors.grey)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Write a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: AppColors.darkTeal,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _send,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.send, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
