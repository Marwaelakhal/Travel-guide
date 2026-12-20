// After sign-up (or for older accounts): confirm the email before using Rihla.
// Stops fake emails; the security rules also need a confirmed email to book,
// list a business or write a review.
import "dart:async";

import "package:material_ui/material_ui.dart";

import "../services/auth_service.dart";
import "../theme.dart";
import "../Widgets/common.dart";
import "../Widgets/figma.dart";

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});
  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _poll;
  bool _checking = false;
  DateTime? _lastSent;

  @override
  void initState() {
    super.initState();
    // Notice by itself when the link was opened (on this or another device).
    _poll = Timer.periodic(
      const Duration(seconds: 6),
      (_) => _check(quiet: true),
    );
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _check({bool quiet = false}) async {
    if (_checking) return;
    _checking = true;
    if (!quiet) setState(() {});
    try {
      final ok = await auth.checkEmailVerified();
      if (!ok && !quiet && mounted) {
        _say("Not confirmed yet. Open the link in the email, then try again.");
      }
    } on AuthException catch (e) {
      if (!quiet && mounted) _say(e.message);
    } finally {
      _checking = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _resend() async {
    final last = _lastSent;
    if (last != null && DateTime.now().difference(last).inSeconds < 60) {
      _say("Email sent. Wait a minute before asking again.");
      return;
    }
    try {
      await auth.sendVerificationEmail();
      _lastSent = DateTime.now();
      if (mounted) _say("Sent! Check your inbox (and the spam folder).");
    } on AuthException catch (e) {
      if (mounted) _say(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = auth.currentUser.value?.email ?? "";
    return Scaffold(
      body: AuthBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const RihlaLogo(size: 88),
                  const SizedBox(height: 20),
                  Text("Confirm your email", style: serif(size: 28)),
                  const SizedBox(height: 12),
                  Text(
                    "We sent a link to\n$email\n\nOpen it to confirm your email. "
                    "This keeps Rihla safe from fake accounts.",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key("verified-button"),
                      onPressed: _checking ? null : _check,
                      child: Text(
                        _checking ? "Checking…" : "I've confirmed my email",
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _resend,
                    child: const Text("Send the email again"),
                  ),
                  TextButton(
                    onPressed: auth.signOut,
                    child: const Text("Use another account (log out)"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
