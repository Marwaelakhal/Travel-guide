// FRONTEND 1 – Forgot password screen (Figma: "Forgot Password").
import "package:material_ui/material_ui.dart";

import "../services/auth_service.dart";
import "../theme.dart";
import "../Widgets/figma.dart";

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    await auth.sendPasswordReset(_email.text);
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "If an account exists, a reset link was sent to ${_email.text.trim()}",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackdrop(
        child: SingleChildScrollView(
          child: Stack(
            children: [
              CurvedPhotoHeader(
                url: Photos.sphinx.url,
                credit: Photos.sphinx.credit,
                height: 380,
                title: "Explore Egypt!",
                subtitle: "Every destination tells a story.",
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 250, 26, 24),
                child: MintCard(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Forgot Password?",
                          textAlign: TextAlign.center,
                          style: serif(size: 24),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          "Enter your email address to receive a password reset link.",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, height: 1.5),
                        ),
                        const SizedBox(height: 18),
                        LabeledField(
                          key: const Key("email"),
                          label: "Email Address",
                          hint: "Enter your email address",
                          controller: _email,
                          keyboard: TextInputType.emailAddress,
                          validator: validateEmail,
                          onSubmitted: (_) => _send(),
                        ),
                        const SizedBox(height: 6),
                        FilledButton(
                          onPressed: _busy ? null : _send,
                          child: const Text("Send Reset Link"),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.ink,
                          ),
                          child: const Text(
                            "Back to Login",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
