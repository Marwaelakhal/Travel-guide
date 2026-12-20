// FRONTEND 1 – Log in screen (Figma: "iPhone 13 mini - 1").
import "package:material_ui/material_ui.dart";

import "../services/auth_service.dart";
import "../theme.dart";
import "../Widgets/figma.dart";
import "forgot_password_screen.dart";
import "sign_up_screen.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _logIn() {
    if (!_form.currentState!.validate()) return;
    _run(() => auth.signIn(_email.text, _password.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackdrop(
        child: SingleChildScrollView(
          child: Stack(
            children: [
              CurvedPhotoHeader(
                url: Photos.nileFelucca.url,
                credit: Photos.nileFelucca.credit,
                height: 380,
                logo: true,
                title: "Explore Egypt!",
                subtitle: "Every destination tells a story.",
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 250, 26, 24),
                child: Column(
                  children: [
                    MintCard(
                      child: Form(
                        key: _form,
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "Login Account",
                                textAlign: TextAlign.center,
                                style: serif(size: 24),
                              ),
                              const SizedBox(height: 22),
                              LabeledField(
                                key: const Key("email"),
                                label: "Email Address",
                                hint: "Enter your email address",
                                controller: _email,
                                keyboard: TextInputType.emailAddress,
                                autofill: const [AutofillHints.email],
                                validator: validateEmail,
                              ),
                              LabeledField(
                                key: const Key("password"),
                                label: "Password",
                                hint: "••••••••",
                                controller: _password,
                                obscure: _hide,
                                autofill: const [AutofillHints.password],
                                validator: (v) => (v ?? "").isEmpty
                                    ? "Enter your password"
                                    : null,
                                onSubmitted: (_) => _logIn(),
                                suffix: IconButton(
                                  tooltip: _hide
                                      ? "Show password"
                                      : "Hide password",
                                  icon: Icon(
                                    _hide
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () =>
                                      setState(() => _hide = !_hide),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ForgotPasswordScreen(),
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.ink,
                                  ),
                                  child: const Text(
                                    "Forget Password?",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              if (_error != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    _error!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Color(0xFFB3261E),
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              FilledButton(
                                onPressed: _busy ? null : _logIn,
                                child: _busy
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text("Log In"),
                              ),
                              const SizedBox(height: 10),
                              TextLink(
                                text: "Don't Have Account?",
                                link: "Create New Account",
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SignUpScreen(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _busy ? null : () => _run(auth.signInAsGuest),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text("Continue as guest"),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.muted,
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
}
