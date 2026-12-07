import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'messages_screen.dart';
import 'messaging_backend.dart';
import 'ui.dart';

class ConnectedMessages extends StatefulWidget {
  const ConnectedMessages({
    super.key,
    required this.client,
    required this.draft,
    required this.onBack,
  });

  final SupabaseClient client;
  final TextEditingController draft;
  final VoidCallback onBack;

  @override
  State<ConnectedMessages> createState() => _ConnectedMessagesState();
}

class _ConnectedMessagesState extends State<ConnectedMessages> {
  late final _authState = widget.client.auth.onAuthStateChange;
  late final _backend = MessagingBackend(widget.client);

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: _authState,
    builder: (context, snapshot) {
      final auth = widget.client.auth;
      final user = auth.currentUser;
      if (user == null) {
        return _MessagingSignIn(auth: auth, onBack: widget.onBack);
      }

      return _SignedInInbox(
        key: ValueKey(user.id),
        user: user,
        backend: _backend,
        draft: widget.draft,
        onBack: widget.onBack,
      );
    },
  );
}

class _MessagingSignIn extends StatefulWidget {
  const _MessagingSignIn({required this.auth, required this.onBack});

  final GoTrueClient auth;
  final VoidCallback onBack;

  @override
  State<_MessagingSignIn> createState() => _MessagingSignInState();
}

class _MessagingSignInState extends State<_MessagingSignIn> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  String? _feedback;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      final email = _email.text.trim();
      final password = _password.text;
      if (_signUp) {
        final result = await widget.auth.signUp(
          email: email,
          password: password,
        );
        if (!mounted || result.session != null) return;
        _password.clear();
        setState(() {
          _signUp = false;
          _feedback = 'Check your email to confirm your account, then sign in.';
        });
      } else {
        await widget.auth.signInWithPassword(email: email, password: password);
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _feedback = error.message);
    } on Exception {
      if (mounted) {
        setState(
          () => _feedback = 'Couldn’t reach the sign-in service. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PageContent(
    children: [
      _InboxHeader('Messages', onBack: widget.onBack),
      const SizedBox(height: 24),
      SectionHeading(_signUp ? 'Create an account' : 'Sign in to message us'),
      Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (value) => (value ?? '').trim().contains('@')
                  ? null
                  : 'Enter your email address.',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: true,
              autofillHints: [
                _signUp ? AutofillHints.newPassword : AutofillHints.password,
              ],
              decoration: const InputDecoration(labelText: 'Password'),
              onFieldSubmitted: (_) => _submit(),
              validator: (value) =>
                  (value ?? '').isEmpty ? 'Enter your password.' : null,
            ),
            const SizedBox(height: 18),
            if (_feedback case final feedback?) ...[
              Text(feedback, style: type(13)),
              const SizedBox(height: 12),
            ],
            LimeButton(
              _busy ? 'Please wait…' : (_signUp ? 'Create account' : 'Sign in'),
              onPressed: _busy ? null : _submit,
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _signUp = !_signUp;
                      _feedback = null;
                    }),
              child: Text(
                _signUp ? 'I already have an account' : 'Create an account',
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SignedInInbox extends StatefulWidget {
  const _SignedInInbox({
    super.key,
    required this.user,
    required this.backend,
    required this.draft,
    required this.onBack,
  });

  final User user;
  final MessagingBackend backend;
  final TextEditingController draft;
  final VoidCallback onBack;

  @override
  State<_SignedInInbox> createState() => _SignedInInboxState();
}

class _SignedInInboxState extends State<_SignedInInbox> {
  late Future<bool> _access = widget.backend.isAdmin();
  late Stream<List<CustomerConversation>> _conversations = widget.backend
      .conversations();
  CustomerConversation? _selected;

  Future<void> _signOut() async {
    try {
      // Clear shared customer drafts before switching accounts on this device.
      widget.draft.clear();
      await widget.backend.client.auth.signOut();
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Couldn’t sign out. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _access,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return PageContent(
          children: [
            _InboxHeader(
              'Messages',
              onBack: widget.onBack,
              onSignOut: _signOut,
            ),
            const SizedBox(height: 20),
            const Text('Couldn’t check your messaging access.'),
            TextButton(
              onPressed: () =>
                  setState(() => _access = widget.backend.isAdmin()),
              child: const Text('Try again'),
            ),
          ],
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      if (!snapshot.data!) {
        return _LiveThread(
          customerId: widget.user.id,
          backend: widget.backend,
          draft: widget.draft,
          onBack: widget.onBack,
          onSignOut: _signOut,
        );
      }
      if (_selected case final conversation?) {
        return _LiveThread(
          key: ValueKey(conversation.customerId),
          customerId: conversation.customerId,
          backend: widget.backend,
          customerLabel: conversation.label,
          onBack: () => setState(() => _selected = null),
        );
      }
      return StreamBuilder<List<CustomerConversation>>(
        stream: _conversations,
        builder: (context, snapshot) => PageContent(
          children: [
            _InboxHeader(
              'Admin inbox',
              onBack: widget.onBack,
              onSignOut: _signOut,
            ),
            const SizedBox(height: 18),
            if (snapshot.hasError) ...[
              const Text('Couldn’t load customer conversations.'),
              TextButton(
                onPressed: () => setState(
                  () => _conversations = widget.backend.conversations(),
                ),
                child: const Text('Try again'),
              ),
            ] else if (!snapshot.hasData)
              const Center(child: CircularProgressIndicator())
            else if (snapshot.data!.isEmpty)
              const Text('Customer conversations will appear here.')
            else
              for (final conversation in snapshot.data!)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CardSurface(
                    onTap: () => setState(() => _selected = conversation),
                    child: ListTile(
                      leading: const CircleIcon(
                        Icons.chat_bubble_outline_rounded,
                      ),
                      title: Text(conversation.label),
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                  ),
                ),
          ],
        ),
      );
    },
  );
}

class _LiveThread extends StatefulWidget {
  const _LiveThread({
    super.key,
    required this.customerId,
    required this.backend,
    required this.onBack,
    this.draft,
    this.customerLabel,
    this.onSignOut,
  });

  final String customerId;
  final MessagingBackend backend;
  final VoidCallback onBack;
  final TextEditingController? draft;
  final String? customerLabel;
  final VoidCallback? onSignOut;

  @override
  State<_LiveThread> createState() => _LiveThreadState();
}

class _LiveThreadState extends State<_LiveThread> {
  late Stream<List<ShopMessage>> _messages = widget.backend.messages(
    widget.customerId,
  );
  late final _controller = widget.draft ?? TextEditingController();

  @override
  void dispose() {
    if (widget.draft == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MessagesScreen(
    controller: _controller,
    onBack: widget.onBack,
    onSignOut: widget.onSignOut,
    liveMessages: _messages,
    onRetry: () =>
        setState(() => _messages = widget.backend.messages(widget.customerId)),
    onSend: (text, requestId) =>
        widget.backend.send(widget.customerId, text, requestId),
    title: widget.customerLabel ?? 'MMR Printing',
    subtitle: widget.customerLabel == null
        ? 'Shop conversation'
        : 'Customer conversation',
    asAdmin: widget.customerLabel != null,
  );
}

class _InboxHeader extends StatelessWidget {
  const _InboxHeader(this.title, {required this.onBack, this.onSignOut});

  final String title;
  final VoidCallback onBack;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleIcon(Icons.arrow_back_rounded, label: 'Go back', onPressed: onBack),
      const SizedBox(width: 12),
      Expanded(
        child: Text(title, style: type(19, weight: FontWeight.w700)),
      ),
      if (onSignOut != null)
        IconButton(
          tooltip: 'Sign out',
          onPressed: onSignOut,
          icon: const Icon(Icons.logout_rounded),
        ),
    ],
  );
}
