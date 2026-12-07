import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'messaging_backend.dart';
import 'printing.dart';
import 'ui.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({
    super.key,
    required this.controller,
    required this.onBack,
    this.onPickFile,
    this.liveMessages,
    this.onRetry,
    this.onSend,
    this.onSignOut,
    this.title = 'MMR Printing',
    this.subtitle = 'Campus tee · MMR-0241',
    this.asAdmin = false,
  });

  final TextEditingController controller;
  final VoidCallback onBack;
  final Future<PrintDesign?> Function()? onPickFile;
  final Stream<List<ShopMessage>>? liveMessages;
  final VoidCallback? onRetry;
  final Future<void> Function(String text, String requestId)? onSend;
  final VoidCallback? onSignOut;
  final String title;
  final String subtitle;
  final bool asAdmin;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _scroll = ScrollController();
  final _draftMessages = <_Message>[];
  PrintDesign? _attachment;
  bool _sending = false;
  String? _sendError;
  ({String text, String requestId})? _pendingSend;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    final file = await widget.onPickFile?.call();
    if (mounted && file != null) setState(() => _attachment = file);
  }

  Future<void> _addMessage() async {
    final text = widget.controller.text.trim();
    if (_sending || (text.isEmpty && _attachment == null)) return;
    if (widget.onSend case final send?) {
      if (text.runes.length > 2000) {
        setState(
          () => _sendError = 'Messages can contain up to 2,000 characters.',
        );
        return;
      }
      final pending = _pendingSend;
      final requestId = pending?.text == text
          ? pending!.requestId
          : _newRequestId();
      _pendingSend = (text: text, requestId: requestId);
      setState(() {
        _sending = true;
        _sendError = null;
      });
      try {
        await send(text, requestId);
        if (!mounted) return;
        _pendingSend = null;
        if (widget.controller.text.trim() == text) widget.controller.clear();
      } on Exception {
        if (mounted) {
          setState(
            () => _sendError = 'Couldn’t send your message. Tap send to retry.',
          );
        }
      } finally {
        if (mounted) setState(() => _sending = false);
      }
      return;
    }
    setState(() {
      _draftMessages.add(
        _Message(
          text,
          'Local draft',
          outgoing: true,
          attachment: _attachment?.name,
        ),
      );
      _attachment = null;
    });
    widget.controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _newRequestId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Widget _liveConversation() => StreamBuilder<List<ShopMessage>>(
    stream: widget.liveMessages,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Couldn’t load messages.'),
              TextButton(
                onPressed: widget.onRetry,
                child: const Text('Try again'),
              ),
            ],
          ),
        );
      }
      final messages = snapshot.data;
      if (messages == null) {
        return const Center(child: CircularProgressIndicator());
      }
      if (messages.isEmpty) {
        return const Center(
          child: Text('Send a message to start the conversation.'),
        );
      }

      final localizations = MaterialLocalizations.of(context);
      return ListView.separated(
        reverse: true,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        itemCount: messages.length + (messages.length == 100 ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == messages.length) {
            return const Center(
              child: Text('Showing the latest 100 messages.'),
            );
          }
          final message = messages[index];
          final date = localizations.formatShortDate(message.sentAt);
          final time = localizations.formatTimeOfDay(
            TimeOfDay.fromDateTime(message.sentAt),
          );
          return _Bubble(
            message: _Message(
              message.body,
              '$date · $time',
              outgoing: message.fromAdmin == widget.asAdmin,
            ),
          );
        },
      );
    },
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Column(
          children: [
            Row(
              children: [
                CircleIcon(
                  Icons.arrow_back_rounded,
                  color: const Color(0xFFF3EEFB),
                  label: 'Go back',
                  onPressed: widget.onBack,
                ),
                const SizedBox(width: 9),
                const BrandMark(),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type(15, weight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(widget.subtitle, style: type(11, color: quietColor)),
                    ],
                  ),
                ),
                if (widget.onSignOut case final signOut?)
                  IconButton(
                    tooltip: 'Sign out',
                    onPressed: signOut,
                    icon: const Icon(Icons.logout_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: borderColor),
          ],
        ),
      ),
      Expanded(
        child: widget.liveMessages != null
            ? _liveConversation()
            : ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                children: [
                  Center(
                    child: Text(
                      'Today',
                      style: type(
                        11,
                        weight: FontWeight.w600,
                        color: quietColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _Bubble(
                    message: _Message(
                      'Hi Michael! We adjusted the front print for your black tee. Here’s the updated proof.',
                      '10:42 AM',
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _ProofCard(),
                  const SizedBox(height: 10),
                  const _Bubble(
                    message: _Message(
                      'Looks good! Can I pick up in Apokon on Saturday?',
                      '10:46 AM',
                      outgoing: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _Bubble(
                    message: _Message(
                      'Yes. We’ll confirm the pickup time once your order is scheduled.',
                      '10:48 AM',
                    ),
                  ),
                  for (final message in _draftMessages) ...[
                    const SizedBox(height: 10),
                    _Bubble(message: message),
                  ],
                ],
              ),
      ),
      DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: borderColor)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_sendError case final error?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(error, style: type(12, color: quietColor)),
                  ),
                ),
              if (_attachment case final attachment?)
                Row(
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      color: purple,
                      size: 17,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        attachment.name,
                        style: type(12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove attachment',
                      onPressed: () => setState(() => _attachment = null),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (widget.onPickFile != null) ...[
                    CircleIcon(
                      Icons.attach_file_rounded,
                      size: 36,
                      color: const Color(0xFFF3EEFB),
                      label: 'Attach a file',
                      onPressed: _attach,
                    ),
                    const SizedBox(width: 7),
                  ],
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      style: type(12),
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 3,
                      maxLength: widget.onSend == null ? null : 2000,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: widget.asAdmin
                            ? 'Write a reply'
                            : 'Message MMR Printing',
                        hintStyle: type(12, color: quietColor),
                        isDense: true,
                        filled: true,
                        fillColor: const Color(0xFFF3EEFB),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  CircleIcon(
                    Icons.near_me_outlined,
                    size: 36,
                    color: lime,
                    iconColor: inkColor,
                    label: widget.onSend == null
                        ? 'Add message to local draft'
                        : 'Send message',
                    onPressed: _sending ? null : _addMessage,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Message {
  const _Message(
    this.text,
    this.time, {
    this.outgoing = false,
    this.attachment,
  });

  final String text;
  final String time;
  final bool outgoing;
  final String? attachment;
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final _Message message;

  @override
  Widget build(BuildContext context) {
    final outgoing = message.outgoing;
    return Align(
      alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: .70,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: outgoing ? purple : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(outgoing ? 16 : 7),
              topRight: Radius.circular(outgoing ? 7 : 16),
              bottomLeft: const Radius.circular(16),
              bottomRight: const Radius.circular(16),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (message.text.isNotEmpty)
                  Text(
                    message.text,
                    style: type(13, color: outgoing ? Colors.white : inkColor),
                  ),
                if (message.attachment case final attachment?) ...[
                  const SizedBox(height: 5),
                  Text(
                    attachment,
                    style: type(
                      12,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                Text(
                  message.time,
                  style: type(10, color: outgoing ? lavender : quietColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProofCard extends StatelessWidget {
  const _ProofCard();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: .70,
      child: CardSurface(
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Campus tee · Proof v2'),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductImage(
                  service: PrintService.shirt,
                  height: 200,
                  fit: BoxFit.contain,
                ),
                SizedBox(height: 12),
                Text('Front print · Black tee'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
        radius: 15,
        child: Column(
          children: [
            const ProductImage(
              service: PrintService.shirt,
              height: 132,
              fit: BoxFit.contain,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    color: purple,
                    size: 19,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Campus tee · Proof v2',
                          style: type(13, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Front print · Black tee',
                          style: type(11, color: quietColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
