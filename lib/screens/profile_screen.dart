import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  bool _isSaving = false;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addressCtrl;

  @override
  void initState() {
    super.initState();
    final user = ref.read(userProvider);
    _nameCtrl = TextEditingController(text: user.name);
    _emailCtrl = TextEditingController(text: user.email);
    _phoneCtrl = TextEditingController(text: user.phone);
    _addressCtrl = TextEditingController(text: user.address);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    await ref.read(userProvider.notifier).updateProfile(
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
        );
    setState(() {
      _isSaving = true;
      _isEditing = false;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Row(children: [
        Icon(Icons.check_circle_rounded, color: Colors.black, size: 18),
        SizedBox(width: 10),
        Text('Profile saved!',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
      ]),
      backgroundColor: AppTheme.gold,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final top = MediaQuery.of(context).padding.top;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Background image ──────────────────────────────────
          Positioned.fill(
            child: Image.asset(
              'assets/images/saloon-background.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // ── Dark overlay ──────────────────────────────────────
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.75)),
          ),

          // ── Content ───────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                // ── Top bar ─────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.2)),
                              ),
                              child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 15,
                                  color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Sign out
                      GestureDetector(
                        onTap: () async {
                          await ref.read(userProvider.notifier).signOut();
                          if (!mounted) return;
                          Navigator.pushAndRemoveUntil(
                            context,
                            PageRouteBuilder(
                              pageBuilder: (_, __, ___) => const LoginScreen(),
                              transitionsBuilder: (_, a, __, c) =>
                                  FadeTransition(opacity: a, child: c),
                              transitionDuration:
                                  const Duration(milliseconds: 500),
                            ),
                            (route) => false,
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.error.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppTheme.error.withOpacity(0.4)),
                              ),
                              child: const Icon(Icons.logout_rounded,
                                  size: 18, color: AppTheme.error),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                    child: Column(
                      children: [
                        // ── Avatar ─────────────────────────────
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                gradient: AppTheme.goldGradient,
                                shape: BoxShape.circle,
                                boxShadow: AppTheme.goldShadow,
                              ),
                              child: Center(
                                child: user.initials == '?'
                                    ? const Icon(Icons.person_rounded,
                                        color: Colors.black, size: 40)
                                    : Text(user.initials,
                                        style: const TextStyle(
                                          color: Colors.black,
                                          fontSize: 32,
                                          fontWeight: FontWeight.w900,
                                        )),
                              ),
                            ),
                            if (_isEditing)
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppTheme.gold,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.black, width: 2),
                                ),
                                child: const Icon(Icons.camera_alt_rounded,
                                    size: 13, color: Colors.black),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Name
                        Text(
                          user.name.isEmpty ? 'Grooming Guest' : user.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 13),
                        ),
                        const SizedBox(height: 20),

                        // ── Stats row ──────────────────────────
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.15)),
                              ),
                              child: Row(
                                children: [
                                  _statCell('${user.bookings}', 'Bookings',
                                      Icons.calendar_today_outlined),
                                  _vLine(),
                                  _statCell(
                                      '\$${user.spent.toStringAsFixed(0)}',
                                      'Spent',
                                      Icons.attach_money_rounded),
                                  _vLine(),
                                  _statCell(
                                      user.rating == 0.0
                                          ? '–'
                                          : '${user.rating}★',
                                      'Rating',
                                      Icons.star_outline_rounded),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Profile fields ─────────────────────
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              decoration: BoxDecoration(
                                color: _isEditing
                                    ? Colors.white.withOpacity(0.1)
                                    : Colors.white.withOpacity(0.07),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: _isEditing
                                      ? AppTheme.gold.withOpacity(0.6)
                                      : Colors.white.withOpacity(0.14),
                                  width: _isEditing ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  _profileField(
                                    Icons.person_outline_rounded,
                                    'Full Name',
                                    _nameCtrl,
                                    'Your name',
                                    TextInputType.name,
                                  ),
                                  _fieldDivider(),
                                  _profileField(
                                    Icons.email_outlined,
                                    'Email',
                                    _emailCtrl,
                                    'your@email.com',
                                    TextInputType.emailAddress,
                                  ),
                                  _fieldDivider(),
                                  _profileField(
                                    Icons.phone_outlined,
                                    'Phone Number',
                                    _phoneCtrl,
                                    'Your phone',
                                    TextInputType.phone,
                                  ),
                                  _fieldDivider(),
                                  _profileField(
                                    Icons.location_on_outlined,
                                    'Address',
                                    _addressCtrl,
                                    'Your address',
                                    TextInputType.streetAddress,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Action button ──────────────────────
                        if (_isEditing)
                          GestureDetector(
                            onTap: _saveProfile,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: AppTheme.goldButtonDecor(radius: 14),
                              child: const Center(
                                child: Text('Save Profile',
                                    style: AppTheme.buttonText),
                              ),
                            ),
                          )
                        else
                          GestureDetector(
                            onTap: () => setState(() => _isEditing = true),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  width: double.infinity,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: AppTheme.gold.withOpacity(0.4)),
                                  ),
                                  child: const Center(
                                    child: Text('Edit Profile',
                                        style: TextStyle(
                                          color: AppTheme.gold,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        )),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),

                        // Version
                        Text('OmniBook v1.0.0',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.25),
                                fontSize: 11)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Profile field ──────────────────────────────────────────────
  Widget _profileField(
    IconData icon,
    String label,
    TextEditingController ctrl,
    String hint,
    TextInputType keyboard,
  ) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Icon(icon,
              size: 18,
              color:
                  _isEditing ? AppTheme.gold : Colors.white.withOpacity(0.5)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.45),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    )),
                const SizedBox(height: 3),
                _isEditing
                    ? TextField(
                        controller: ctrl,
                        keyboardType: keyboard,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: hint,
                          hintStyle: TextStyle(
                              color: Colors.white.withOpacity(0.25),
                              fontSize: 13),
                        ),
                      )
                    : Text(
                        ctrl.text.isEmpty ? hint : ctrl.text,
                        style: TextStyle(
                          color: ctrl.text.isEmpty
                              ? Colors.white.withOpacity(0.25)
                              : Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ],
            ),
          ),
          if (_isEditing)
            Icon(Icons.edit_rounded,
                size: 14, color: AppTheme.gold.withOpacity(0.7)),
        ]),
      );

  Widget _fieldDivider() =>
      Divider(height: 1, color: Colors.white.withOpacity(0.08));

  Widget _statCell(String value, String label, IconData icon) => Expanded(
        child: Column(children: [
          Icon(icon, size: 16, color: AppTheme.gold),
          const SizedBox(height: 5),
          Text(value,
              style: const TextStyle(
                color: AppTheme.gold,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              )),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.5), fontSize: 11)),
        ]),
      );

  Widget _vLine() =>
      Container(width: 1, height: 40, color: Colors.white.withOpacity(0.1));
}
