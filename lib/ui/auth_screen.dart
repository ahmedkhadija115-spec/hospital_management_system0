import 'package:flutter/material.dart';

import '../data/hospital_store.dart';

const _teal = Color(0xFF2D65C8);
const _ink = Color(0xFF122C43);
const _aqua = Color(0xFF159C98);

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.store});

  final HospitalStore store;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.administrator;
  bool _registering = false;
  bool _passwordVisible = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);
    try {
      if (_registering) {
        await widget.store.register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
          role: widget.store.firebaseEnabled ? UserRole.patient : _role,
        );
      } else {
        await widget.store.signIn(
          email: _email.text,
          password: _password.text,
          role: _role,
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    }
  }

  Future<void> _demoLogin() async {
    setState(() => _error = null);
    try {
      await widget.store.signIn(
        email: 'demo@lumacare.local',
        password: 'demo-session',
        role: _role,
      );
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    }
  }

  Future<void> _forgotPassword() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = 'Enter your email address first.');
      return;
    }
    try {
      await widget.store.sendPasswordReset(_email.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent.')),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = _friendlyError(error));
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().replaceFirst('Bad state: ', '');
    return message.replaceFirst('Exception: ', '');
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final wide = MediaQuery.sizeOf(context).width > 900;
    return Scaffold(
      backgroundColor: const Color(0xFFEAF2F6),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Padding(
              padding: EdgeInsets.all(wide ? 26 : 14),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x29221B3B),
                      blurRadius: 50,
                      offset: Offset(0, 22),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Flex(
                    direction: wide ? Axis.horizontal : Axis.vertical,
                    children: [
                      Flexible(
                        flex: wide ? 1 : 0,
                        fit: wide ? FlexFit.tight : FlexFit.loose,
                        child: SizedBox(
                          width: wide ? null : double.infinity,
                          height: wide ? null : 220,
                          child: _welcomePanel(compact: !wide),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Center(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(
                              horizontal: wide ? 44 : 25,
                              vertical: wide ? 34 : 24,
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 410),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _brand(),
                                    const SizedBox(height: 26),
                                    Text(
                                      _registering
                                          ? 'Create your account'
                                          : 'Welcome back',
                                      style: const TextStyle(
                                        fontSize: 30,
                                        height: 1.2,
                                        fontWeight: FontWeight.w800,
                                        color: _ink,
                                        letterSpacing: -0.7,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _registering
                                          ? 'A better care experience starts here.'
                                          : 'Sign in to your care workspace.',
                                      style: const TextStyle(
                                        color: Color(0xFF64798A),
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 25),
                                    if (!store.firebaseEnabled || _registering)
                                      _rolePicker(store),
                                    if (_registering) ...[
                                      const SizedBox(height: 15),
                                      _textField(
                                        controller: _name,
                                        label: 'Full name',
                                        icon: Icons.person_outline_rounded,
                                        validator: (value) =>
                                            value == null ||
                                                value.trim().isEmpty
                                            ? 'Please enter your name'
                                            : null,
                                      ),
                                    ],
                                    const SizedBox(height: 15),
                                    _textField(
                                      controller: _email,
                                      label: 'Email address',
                                      icon: Icons.mail_outline_rounded,
                                      keyboardType: TextInputType.emailAddress,
                                      validator: (value) {
                                        if (value == null ||
                                            !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                                .hasMatch(value.trim())) {
                                          return 'Enter a valid email address';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 15),
                                    _textField(
                                      controller: _password,
                                      label: 'Password',
                                      icon: Icons.lock_outline_rounded,
                                      obscure: !_passwordVisible,
                                      suffix: IconButton(
                                        tooltip: _passwordVisible
                                            ? 'Hide password'
                                            : 'Show password',
                                        onPressed: () => setState(
                                          () => _passwordVisible =
                                              !_passwordVisible,
                                        ),
                                        icon: Icon(
                                          _passwordVisible
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                        ),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.length < 6) {
                                          return 'Use at least 6 characters';
                                        }
                                        return null;
                                      },
                                    ),
                                    if (!_registering) ...[
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: _forgotPassword,
                                          child: const Text('Forgot password?'),
                                        ),
                                      ),
                                    ] else ...[
                                      const SizedBox(height: 10),
                                      const Text(
                                        'Use at least 6 characters. Patient accounts can be created here.',
                                        style: TextStyle(
                                          color: Color(0xFF64798A),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                    if (_error != null) ...[
                                      const SizedBox(height: 10),
                                      _ErrorBanner(message: _error!),
                                    ],
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52,
                                      child: FilledButton(
                                        onPressed: store.busy ? null : _submit,
                                        style: FilledButton.styleFrom(
                                          backgroundColor: _teal,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                        ),
                                        child: store.busy
                                            ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.white,
                                                    ),
                                              )
                                            : Text(
                                                _registering
                                                    ? 'Create account'
                                                    : 'Sign in',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 15,
                                                ),
                                              ),
                                      ),
                                    ),
                                    if (!store.firebaseEnabled) ...[
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: OutlinedButton.icon(
                                          onPressed: store.busy
                                              ? null
                                              : _demoLogin,
                                          icon: const Icon(
                                            Icons.auto_awesome_outlined,
                                            size: 18,
                                          ),
                                          label: Text(
                                            'Explore ${_role.label} demo',
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: _teal,
                                            side: const BorderSide(
                                              color: Color(0xFFBDDAD7),
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 21),
                                    Center(
                                      child: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            _registering
                                                ? 'Already have an account? '
                                                : 'New to LumaCare? ',
                                            style: const TextStyle(
                                              color: Color(0xFF64798A),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () => setState(() {
                                              _registering = !_registering;
                                              _error = null;
                                            }),
                                            child: Text(
                                              _registering
                                                  ? 'Sign in'
                                                  : 'Create account',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Center(
                                      child: _ModeBadge(
                                        firebase: store.firebaseEnabled,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _welcomePanel({required bool compact}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/images/hospital.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF163B5B), Color(0xFF159C98)],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [
                const Color(0xFF10283D).withValues(alpha: .96),
                const Color(0xFF1E4F70).withValues(alpha: .83),
                const Color(0xFF2D65C8).withValues(alpha: .15),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(compact ? 20 : 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _brand(inverse: true),
              const Spacer(),
              Text(
                'Care, connected.',
                style: TextStyle(
                  fontSize: compact ? 27 : 46,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -1.2,
                ),
              ),
              SizedBox(height: compact ? 7 : 14),
              SizedBox(
                width: compact ? 300 : 400,
                child: Text(
                  'A calmer, clearer way to coordinate the people and moments that matter in healthcare.',
                  maxLines: compact ? 2 : null,
                  overflow: compact ? TextOverflow.ellipsis : null,
                  style: TextStyle(
                    color: const Color(0xFFEAF4F8),
                    fontSize: compact ? 11 : 16,
                    height: compact ? 1.35 : 1.6,
                  ),
                ),
              ),
              if (compact) ...[
                const SizedBox(height: 9),
                const _TrustFeature(
                  icon: Icons.verified_user_outlined,
                  text: 'Private, role-based care',
                ),
              ] else ...[
                const SizedBox(height: 28),
                const _TrustFeature(
                  icon: Icons.verified_user_outlined,
                  text: 'Private, role-based workspaces',
                ),
                const SizedBox(height: 13),
                const _TrustFeature(
                  icon: Icons.favorite_border_rounded,
                  text: 'Designed around better patient care',
                ),
                const SizedBox(height: 33),
                const Text(
                  'BUILT FOR BETTER CARE',
                  style: TextStyle(
                    color: Color(0xFF9BE0D3),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _rolePicker(HospitalStore store) {
    return DropdownButtonFormField<UserRole>(
      initialValue: store.firebaseEnabled && _registering
          ? UserRole.patient
          : _role,
      decoration: const InputDecoration(
        labelText: 'Workspace',
        prefixIcon: Icon(Icons.work_outline_rounded),
      ),
      items: UserRole.values
          .map((role) => DropdownMenuItem(value: role, child: Text(role.label)))
          .toList(),
      onChanged: store.firebaseEnabled && _registering
          ? null
          : (role) {
              if (role != null) setState(() => _role = role);
            },
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
      ),
    );
  }

  Widget _brand({bool inverse = false}) {
    final foreground = inverse ? Colors.white : _ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: inverse
                  ? [
                      Colors.white.withValues(alpha: .22),
                      Colors.white.withValues(alpha: .1),
                    ]
                  : [_teal, _aqua],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.health_and_safety_rounded,
            color: Colors.white,
            size: 25,
          ),
        ),
        const SizedBox(width: 11),
        Text(
          'lumacare',
          style: TextStyle(
            color: foreground,
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _TrustFeature extends StatelessWidget {
  const _TrustFeature({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 19, color: const Color(0xFFBDE4DF)),
      const SizedBox(width: 10),
      Text(text, style: const TextStyle(color: Colors.white, fontSize: 13)),
    ],
  );
}

class _ModeBadge extends StatelessWidget {
  const _ModeBadge({required this.firebase});

  final bool firebase;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: firebase ? const Color(0xFFEAF7F2) : const Color(0xFFEAF2FA),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.circle,
          size: 7,
          color: firebase ? const Color(0xFF2D9B74) : const Color(0xFF2D65C8),
        ),
        const SizedBox(width: 7),
        Text(
          firebase ? 'Firebase connected' : 'DEMO MODE · sample data only',
          style: TextStyle(
            color: firebase ? const Color(0xFF277A5F) : const Color(0xFF244F78),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: .5,
          ),
        ),
      ],
    ),
  );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF0EF),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFFD1CD)),
    ),
    child: Text(
      message,
      style: const TextStyle(color: Color(0xFFAD3D34), fontSize: 13),
    ),
  );
}
