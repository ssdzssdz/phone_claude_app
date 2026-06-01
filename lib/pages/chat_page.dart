import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/message.dart';
import '../providers/chat_provider.dart';
import '../widgets/file_browser_sheet.dart';

class ChatPage extends ConsumerStatefulWidget {
  final String sessionId;
  const ChatPage({super.key, required this.sessionId});

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isStreaming = false;

  @override
  void initState() {
    super.initState();
    ref
        .read(chatProviderFamily(widget.sessionId).notifier)
        .connectAndListen();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    ref.read(chatProviderFamily(widget.sessionId).notifier).sendMessage(text);
    _scrollToBottom();
  }

  void _interrupt() {
    ref.read(chatProviderFamily(widget.sessionId).notifier).interrupt();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(chatProviderFamily(widget.sessionId));
    _isStreaming = messages.isNotEmpty && messages.last.isStreaming;

    return Scaffold(
      appBar: AppBar(
        title: Text('Session ${widget.sessionId}'),
        actions: [
          if (_isStreaming)
            IconButton(
              icon: const Icon(Icons.stop),
              onPressed: _interrupt,
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(messages[index], context);
              },
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(message, BuildContext context) {
    final isUser = message.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final block in message.blocks) _buildBlock(block, context),
            if (message.isStreaming)
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlock(block, BuildContext context) {
    switch (block.type) {
      case BlockType.markdown:
        return Text(block.content);
      case BlockType.code:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            block.content,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
        );
      case BlockType.error:
        return Text(block.content,
            style: const TextStyle(color: Colors.redAccent));
      case BlockType.thinking:
        return Row(children: [
          const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 8),
          Text(block.content,
              style: const TextStyle(fontStyle: FontStyle.italic)),
        ]);
      default:
        return Text(block.content);
    }
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.folder_open),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (ctx) => FileBrowserSheet(
                    onFileSelected: (path) {
                      final cursorPos = _textController.selection.baseOffset;
                      if (cursorPos >= 0) {
                        final text = _textController.text;
                        final before = text.substring(0, cursorPos);
                        final after = text.substring(cursorPos);
                        _textController.text = '$before@$path $after';
                        _textController.selection = TextSelection.collapsed(
                          offset: cursorPos + path.length + 2,
                        );
                      } else {
                        _textController.text =
                            '${_textController.text}@$path ';
                      }
                    },
                  ),
                );
              },
            ),
            Expanded(
              child: TextField(
                controller: _textController,
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                maxLines: 4,
                minLines: 1,
                textInputAction: TextInputAction.newline,
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              icon: Icon(_isStreaming ? Icons.stop : Icons.send),
              onPressed: _isStreaming ? _interrupt : _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
