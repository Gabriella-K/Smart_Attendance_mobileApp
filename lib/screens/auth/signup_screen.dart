import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/navigation.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_widgets.dart';
import 'welcome_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _studentId = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  String _role = 'student';
  bool _hidePassword = true;
  bool _loading = false;
  String? _error;

  bool get _isStudent => _role == 'student';

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _studentId.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  int get _strength {
    final p = _password.text;
    if (p.isEmpty) return 0;
    if (p.length < 6) return 1;
    var score = 2;
    if (p.length >= 8 && RegExp(r'\d').hasMatch(p)) score++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[^A-Za-z0-9]').hasMatch(p)) score++;
    return score;
  }

  static const _strengthLabels = ['', 'Too short', 'Weak', 'Good', 'Strong'];

  Future<void> _signUp() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await AuthService().signUp(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        role: _role,
        studentId: _isStudent ? _studentId.text.trim() : null,
      );
      if (!mounted) return;
      goTo(context, WelcomeScreen(user: user));
    } catch (e) {
      setState(() => _error = authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final strength = _strength;
    final strengthColors = [c.border, c.danger, c.warning, c.textSoft, c.success];

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: const CircleBorder(),
                              side: BorderSide(color: c.border, width: 1.5),
                              foregroundColor: c.text,
                            ),
                            child: const Icon(Icons.arrow_back_rounded, size: 20),
                          ),
                        ),
                        const Spacer(),
                        const BrandHeader(),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('Create your account',
                        style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: c.text)),
                    const SizedBox(height: 8),
                    Text('Tell us who you are. It takes a minute.',
                        style: TextStyle(fontSize: 16, color: c.textSoft)),
                    const SizedBox(height: 24),

                    _RoleSwitch(role: _role, onChanged: (role) => setState(() => _role = role)),
                    const SizedBox(height: 20),

                    // ── first + last name, side by side ──
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _firstName,
                            style: TextStyle(color: c.text),
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.givenName],
                            decoration: const InputDecoration(
                              hintText: 'First name',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _lastName,
                            style: TextStyle(color: c.text),
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.familyName],
                            decoration: const InputDecoration(hintText: 'Last name'),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                        ),
                      ],
                    ),

                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      child: _isStudent
                          ? Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: TextFormField(
                          controller: _studentId,
                          style: TextStyle(color: c.text),
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'Student ID (e.g. 27673)',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                          validator: (value) {
                            if (value == null || !RegExp(r'^\d{4,10}$').hasMatch(value.trim())) {
                              return 'Enter your student ID (numbers only)';
                            }
                            return null;
                          },
                        ),
                      )
                          : const SizedBox(width: double.infinity),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _email,
                      style: TextStyle(color: c.text),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        hintText: 'Email address',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _password,
                      style: TextStyle(color: c.text),
                      obscureText: _hidePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      onChanged: (_) => setState(() {}),
                      onFieldSubmitted: (_) => _signUp(),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(_hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6) ? 'Use at least 6 characters' : null,
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: List.generate(4, (i) {
                              return Expanded(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  height: 5,
                                  margin: EdgeInsets.only(right: i < 3 ? 6 : 0),
                                  decoration: BoxDecoration(
                                    color: i < strength ? strengthColors[strength] : c.border,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 72,
                          child: Text(
                            _strengthLabels[strength],
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: strengthColors[strength],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    if (_error != null) ...[
                      ErrorBox(_error!),
                      const SizedBox(height: 16),
                    ],
                    PrimaryButton(label: 'Create account', loading: _loading, onPressed: _signUp),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account?', style: TextStyle(color: c.textSoft)),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('Log in', style: TextStyle(color: c.text, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Student | Lecturer switch with a sliding pill.
class _RoleSwitch extends StatelessWidget {
  final String role;
  final ValueChanged<String> onChanged;

  const _RoleSwitch({required this.role, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isStudent = role == 'student';

    return Container(
      height: 58,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.border),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedAlign(
            alignment: isStudent ? Alignment.centerLeft : Alignment.centerRight,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          Row(
            children: [
              _option(context, 'student', Icons.school_outlined, 'Student', isStudent),
              _option(context, 'lecturer', Icons.cast_for_education_outlined, 'Lecturer', !isStudent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _option(BuildContext context, String value, IconData icon, String label, bool selected) {
    final c = context.colors;
    final color = selected ? c.onPrimary : c.text;
    return Expanded(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(value),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}