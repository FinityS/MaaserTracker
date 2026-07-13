import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart';
import 'package:flutter/material.dart';
import 'package:maaser_tracker/expenses.dart';

class UserAuth extends StatelessWidget {
  const UserAuth({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.userChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return SignInScreen(
            providers: [EmailAuthProvider()],
            subtitleBuilder: (context, action) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(action == AuthAction.signIn
                  ? 'Welcome to Maaser Tracker, please sign in!'
                  : 'Welcome to Maaser Tracker, please sign up!'),
            ),
          );
        }

        if (!user.emailVerified) {
          return _EmailVerificationGate(user: user);
        }

        return const Expenses();
      },
    );
  }
}

class _EmailVerificationGate extends StatefulWidget {
  const _EmailVerificationGate({required this.user});

  final User user;

  @override
  State<_EmailVerificationGate> createState() => _EmailVerificationGateState();
}

class _EmailVerificationGateState extends State<_EmailVerificationGate> {
  String? _message;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _sendVerificationEmail();
  }

  Future<void> _sendVerificationEmail() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await widget.user.sendEmailVerification();
      if (mounted) {
        _message = 'Verification email sent.';
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        _message = error.message ?? 'Could not send verification email.';
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _checkVerification() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await widget.user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;
      if (refreshedUser?.emailVerified != true && mounted) {
        setState(() => _message = 'Your email is not verified yet.');
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(
            () => _message = error.message ?? 'Could not check verification.');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify your email'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.mark_email_unread_outlined, size: 64),
                const SizedBox(height: 20),
                Text(
                  'We sent a verification link to ${widget.user.email ?? 'your email address'}.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (_message != null) ...[
                  const SizedBox(height: 12),
                  Text(_message!, textAlign: TextAlign.center),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _checkVerification,
                  child: const Text('I verified my email'),
                ),
                TextButton(
                  onPressed: _busy ? null : _sendVerificationEmail,
                  child: const Text('Resend email'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
