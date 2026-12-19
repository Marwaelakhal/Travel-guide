// FRONTEND 1 – Create account screen (Figma: "iPhone 13 mini - 2").
import "package:material_ui/material_ui.dart";

import "../services/auth_service.dart";
import "../theme.dart";
import "../widgets/figma.dart";

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  UserRole _role = UserRole.tourist;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await auth.signUp(_name.text, _email.text, _password.text, role: _role);
      // Signed in: close this screen so the app shows the home tabs.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackdrop(
        child: SingleChildScrollView(
          child: Stack(
            children: [
              CurvedPhotoHeader(
                url: Photos.balloons.url,
                credit: Photos.balloons.credit,
                height: 380,
                logo: true,
                title: "Begin your journey!",
                subtitle: "Discover Egypt, one place at a time.",
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 230, 26, 24),
                child: Column(
                  children: [
                    MintCard(
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              "Create Account",
                              textAlign: TextAlign.center,
                              style: serif(size: 24),
                            ),
                            const SizedBox(height: 18),
                            LabeledField(
                              key: const Key("name"),
                              label: "Full Name",
                              hint: "Enter your full name",
                              controller: _name,
                              autofill: const [AutofillHints.name],
                              validator: (v) => (v ?? "").trim().length < 2
                                  ? "Enter your name"
                                  : null,
                            ),
                            LabeledField(
                              key: const Key("email"),
                              label: "Email",
                              hint: "Enter your email address",
                              controller: _email,
                              keyboard: TextInputType.emailAddress,
                              autofill: const [AutofillHints.email],
                              validator: validateEmail,
                            ),
                            LabeledField(
                              key: const Key("password"),
                              label: "Password",
                              hint: "Enter Password",
                              controller: _password,
                              obscure: true,
                              autofill: const [AutofillHints.newPassword],
                              validator: validatePassword,
                            ),
                            LabeledField(
                              key: const Key("confirm"),
                              label: "Confirm Password",
                              hint: "Confirm Password",
                              controller: _confirm,
                              obscure: true,
                              validator: (v) => v != _password.text
                                  ? "Passwords don't match"
                                  : null,
                              onSubmitted: (_) => _signUp(),
                            ),
                            const Text(
                              "I am a",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                for (final r in const [
                                  (UserRole.tourist, "Tourist"),
                                  (UserRole.hotelOwner, "Hotel owner"),
                                  (
                                    UserRole.restaurantOwner,
                                    "Restaurant owner",
                                  ),
                                ])
                                  ChoiceChip(
                                    label: Text(r.$2),
                                    selected: _role == r.$1,
                                    onSelected: (_) =>
                                        setState(() => _role = r.$1),
                                  ),
                              ],
                            ),
                            if (_role != UserRole.tourist)
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Text(
                                  "You'll add your business next. The Rihla team approves it and agrees the deal with you.",
                                  style: TextStyle(fontSize: 12, height: 1.4),
                                ),
                              ),
                            const SizedBox(height: 12),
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
                              onPressed: _busy ? null : _signUp,
                              child: const Text("Sign Up"),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextLink(
                      text: "Already have an account?",
                      link: "Log in",
                      onTap: () => Navigator.pop(context),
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
