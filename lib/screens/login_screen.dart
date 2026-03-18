import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import 'splash_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _googleLoading = false;
  bool _fbLoading = false;

  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  // Google Sign-In instance
  final _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.10), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  // ── Email login ────────────────────────────────────────────────
  Future<void> _login() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      _showError('Please enter your email');
      return;
    }
    setState(() => _loading = true);
    await ref.read(userProvider.notifier).setEmail(email);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    _navigateToSplash();
  }

  // ── Google Sign-In ─────────────────────────────────────────────
  Future<void> _signInWithGoogle() async {
    setState(() => _googleLoading = true);
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        // User cancelled
        setState(() => _googleLoading = false);
        return;
      }

      // Seed user data from Google account
      await ref.read(userProvider.notifier).setEmail(account.email);
      await ref.read(userProvider.notifier).updateProfile(
            name: account.displayName ?? '',
            email: account.email,
            phone: '',
            address: '',
          );

      if (!mounted) return;
      _showSuccess('✓ Signed in as ${account.displayName ?? account.email}');
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;
      _navigateToSplash();
    } catch (e) {
      if (!mounted) return;
      setState(() => _googleLoading = false);
      // _showError('Google sign-in failed. Try again.');
      final uri = Uri.parse('https://accounts.google.com');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showError('Could not open Google. Try again.');
      }
    }
  }

  // ── Facebook Login ─────────────────────────────────────────────
  Future<void> _signInWithFacebook() async {
    setState(() => _fbLoading = true);
    try {
      final result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status == LoginStatus.success) {
        // Get user data
        final userData = await FacebookAuth.instance.getUserData(
          fields: 'name,email,picture',
        );

        final email = userData['email'] ?? '';
        final name = userData['name'] ?? '';

        await ref.read(userProvider.notifier).setEmail(email);
        await ref.read(userProvider.notifier).updateProfile(
              name: name,
              email: email,
              phone: '',
              address: '',
            );

        if (!mounted) return;
        _showSuccess('✓ Signed in via Facebook as $name');
        await Future.delayed(const Duration(milliseconds: 800));
        if (!mounted) return;
        _navigateToSplash();
      } else if (result.status == LoginStatus.cancelled) {
        setState(() => _fbLoading = false);
      } else {
        setState(() => _fbLoading = false);
        _showError('Facebook sign-in failed. Try again.');
      }
    } catch (e) {
      // ── Web fallback — open Facebook login page ──────────────────
      setState(() => _fbLoading = false);
      final uri = Uri.parse('https://www.facebook.com/login');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showError('Could not open Facebook. Try again.');
      }
    }
  }

  void _navigateToSplash() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const SplashScreen(),
        transitionsBuilder: (_, a, __, c) =>
            FadeTransition(opacity: a, child: c),
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Text(msg,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ]),
      backgroundColor: AppTheme.error,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 3),
    ));
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle_rounded, color: Colors.black, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(msg,
              style: const TextStyle(
                  color: Colors.black, fontWeight: FontWeight.w700)),
        ),
      ]),
      backgroundColor: AppTheme.gold,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 3),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background
          Positioned.fill(
            child: Image.asset(
              'assets/images/saloon-background.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.78)),
          ),
          Positioned(
            top: -80,
            left: size.width / 2 - 160,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppTheme.gold.withOpacity(0.14),
                  Colors.transparent,
                ]),
              ),
            ),
          ),

          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, top + 30, 24, 40),
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Logo
                    Center(
                      child: Column(children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: AppTheme.goldGradient,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: AppTheme.goldShadow,
                          ),
                          child: const Center(
                              child:
                                  Text('✂️', style: TextStyle(fontSize: 34))),
                        ),
                        const SizedBox(height: 12),
                        const Text('OMNIBOOK',
                            style: TextStyle(
                              color: AppTheme.gold,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                            )),
                        const SizedBox(height: 4),
                        const Text('PREMIUM GROOMING',
                            style: TextStyle(
                              color: Colors.white30,
                              fontSize: 10,
                              letterSpacing: 3,
                            )),
                      ]),
                    ),
                    const SizedBox(height: 48),

                    const Text('Welcome Back',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        )),
                    const SizedBox(height: 6),
                    const Text('Sign in to book your next session',
                        style: TextStyle(color: Colors.white54, fontSize: 14)),
                    const SizedBox(height: 36),

                    _fieldLabel('Email Address'),
                    const SizedBox(height: 8),
                    _glassField(
                      controller: _emailCtrl,
                      hint: 'you@example.com',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 18),

                    _fieldLabel('Password'),
                    const SizedBox(height: 8),
                    _glassField(
                      controller: _passwordCtrl,
                      hint: '••••••••',
                      icon: Icons.lock_outline_rounded,
                      obscure: _obscure,
                      suffix: GestureDetector(
                        onTap: () => setState(() => _obscure = !_obscure),
                        child: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.white38,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Sign In button
                    GestureDetector(
                      onTap: _loading ? null : _login,
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        decoration: AppTheme.goldButtonDecor(radius: 16),
                        child: Center(
                          child: _loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.black,
                                    strokeWidth: 2.5,
                                  ))
                              : const Text('Sign In',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.3,
                                  )),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Divider
                    Row(children: [
                      Expanded(child: Divider(color: Colors.white12)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or continue with',
                            style:
                                TextStyle(color: Colors.white30, fontSize: 12)),
                      ),
                      Expanded(child: Divider(color: Colors.white12)),
                    ]),
                    const SizedBox(height: 20),

                    // ── Social buttons ─────────────────────────────
                    Row(children: [
                      // Google
                      Expanded(
                        child: _socialBtn(
                          onTap: _googleLoading ? null : _signInWithGoogle,
                          isLoading: _googleLoading,
                          icon: _buildGoogleIcon(),
                          label: 'Google',
                          borderColor: const Color(0xFF4285F4).withOpacity(0.4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Facebook
                      Expanded(
                        child: _socialBtn(
                          onTap: _fbLoading ? null : _signInWithFacebook,
                          isLoading: _fbLoading,
                          icon: _buildFacebookIcon(),
                          label: 'Facebook',
                          borderColor: const Color(0xFF1877F2).withOpacity(0.4),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 32),

                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text("Don't have an account? ",
                              style: TextStyle(
                                  color: Colors.white38, fontSize: 13)),
                          GestureDetector(
                            onTap: () {},
                            child: const Text('Sign Up',
                                style: TextStyle(
                                  color: AppTheme.gold,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                )),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Social button widget ───────────────────────────────────────
  Widget _socialBtn({
    required VoidCallback? onTap,
    required bool isLoading,
    required Widget icon,
    required String label,
    required Color borderColor,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 52,
              decoration: BoxDecoration(
                color: onTap == null
                    ? Colors.white.withOpacity(0.03)
                    : Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: 1.2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: isLoading
                    ? [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              color: AppTheme.gold, strokeWidth: 2),
                        ),
                      ]
                    : [
                        icon,
                        const SizedBox(width: 8),
                        Text(label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            )),
                      ],
              ),
            ),
          ),
        ),
      );

  // ── Google icon (official colored G) ──────────────────────────
  Widget _buildGoogleIcon() => SizedBox(
        width: 20,
        height: 20,
        child: CustomPaint(painter: _GoogleIconPainter()),
      );

  // ── Facebook icon ──────────────────────────────────────────────
  Widget _buildFacebookIcon() => Container(
        width: 20,
        height: 20,
        decoration: const BoxDecoration(
          color: Color(0xFF1877F2),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Text('f',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                height: 1.1,
              )),
        ),
      );

  Widget _fieldLabel(String text) => Text(text,
      style: const TextStyle(
        color: Colors.white60,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ));

  Widget _glassField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffix,
  }) =>
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.14)),
            ),
            child: Row(children: [
              const SizedBox(width: 14),
              Icon(icon, size: 18, color: Colors.white38),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboardType,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle:
                        const TextStyle(color: Colors.white24, fontSize: 14),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (suffix != null) ...[
                suffix,
                const SizedBox(width: 14),
              ],
            ]),
          ),
        ),
      );
}

// ── Google G icon painter ─────────────────────────────────────────
class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.4;

    final segments = [
      [const Color(0xFF4285F4), -10.0, 100.0],
      [const Color(0xFF34A853), 90.0, 95.0],
      [const Color(0xFFFBBC05), 185.0, 85.0],
      [const Color(0xFFEA4335), 270.0, 100.0],
    ];

    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.26;

    for (final s in segments) {
      p.color = s[0] as Color;
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        _r(s[1] as double),
        _r(s[2] as double),
        false,
        p,
      );
    }

    // Blue crossbar of G
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.47, size.height * 0.37, size.width * 0.52,
          size.height * 0.26),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  double _r(double d) => d * 3.14159265 / 180;

  @override
  bool shouldRepaint(_GoogleIconPainter o) => false;
}
