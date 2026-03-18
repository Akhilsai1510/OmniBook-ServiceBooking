import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/mock_data.dart';
import '../providers/booking_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/service_card.dart';
import '../widgets/basket_bar.dart';
import 'profile_screen.dart';
import 'slot_selection_screen.dart';

class ServiceSelectionScreen extends ConsumerWidget {
  const ServiceSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basket = ref.watch(basketProvider);
    final notifier = ref.read(basketProvider.notifier);
    final top = MediaQuery.of(context).padding.top;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Layer 1: Background image ─────────────────────────────
          Positioned.fill(
            child: Image.asset(
              'assets/images/saloon-background.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          // ── Layer 2: Strong top scrim — fixed contrast ─────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.60,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black
                        .withOpacity(0.88), // was 0.65 — now much stronger
                    Colors.black.withOpacity(0.55),
                    Colors.black.withOpacity(0.0),
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            ),
          ),

          // ── Layer 3: Bottom solid fade for cards ──────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: size.height * 0.62,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.96),
                    Colors.black.withOpacity(0.75),
                    Colors.black.withOpacity(0.0),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),

          // ── Layer 4: UI content ───────────────────────────────────
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header area ───────────────────────────────────────
              Container(
                color: Colors.transparent,
                padding: EdgeInsets.fromLTRB(20, top + 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Top nav bar ──────────────────────────────────
                    Row(
                      children: [
                        _glassPill(),
                        const Spacer(),
                        // _glassIconBtn(Icons.search_rounded),
                        // const SizedBox(width: 8),
                        // _glassIconBtn(Icons.notifications_none_rounded,
                        //     badge: true),
                        // const SizedBox(width: 8),

                        // ── REPLACE THIS ──────────────────────────────
                        GestureDetector(
                          // ← wrap with this
                          onTap: () => Navigator.push(
                            context, // ← context works here
                            PageRouteBuilder(
                              pageBuilder: (_, __, ___) =>
                                  const ProfileScreen(),
                              transitionsBuilder: (_, a, __, c) =>
                                  FadeTransition(opacity: a, child: c),
                              transitionDuration:
                                  const Duration(milliseconds: 300),
                            ),
                          ),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: AppTheme.goldGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.person_rounded,
                                color: Colors.black, size: 20),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Heading with text shadow for clarity ──────────
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Book Your ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 52,
                              fontWeight: FontWeight.w300,
                              letterSpacing: -1.0,
                              height: 1.1,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.8),
                                  blurRadius: 12,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                          // ShaderMask(
                          //   shaderCallback: (b) =>
                          //       AppTheme.goldGradient.createShader(b),
                          //   child: Text(
                          TextSpan(
                            text: 'Perfect Look',
                            style: TextStyle(
                              foreground: Paint()
                                ..shader = AppTheme.goldGradient.createShader(
                                  const Rect.fromLTWH(0, 0, 400, 70),
                                  // color: Colors.white,
                                ),
                              fontSize: 52,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.5,
                              height: 1.0,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.9),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Subtitle
                    Text(
                      'Select from our premium services',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.70),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.85),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // ── Stat pills ───────────────────────────────────
                    Row(
                      children: [
                        _statGlassPill(Icons.grid_view_rounded,
                            '${availableServices.length} Services'),
                        const SizedBox(width: 10),
                        _statGlassPill(Icons.schedule_rounded, '09 AM – 06 PM'),
                        const SizedBox(width: 10),
                        _statGlassPill(Icons.chair_outlined, '3 Counters'),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Section label ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(
                  children: [
                    const Text('All Services',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        )),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.gold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: AppTheme.gold.withOpacity(0.35)),
                      ),
                      child: Text('${availableServices.length}',
                          style: const TextStyle(
                              color: AppTheme.gold,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ),
                    const Spacer(),
                    if (basket.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppTheme.goldFaint,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.borderGold),
                        ),
                        child: Text('${basket.length} selected',
                            style: AppTheme.goldLabel),
                      ),
                  ],
                ),
              ),

              // ── Service cards list ────────────────────────────────
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  itemCount: availableServices.length,
                  itemBuilder: (ctx, i) {
                    final svc = availableServices[i];
                    final isSel = basket.any((s) => s.id == svc.id);
                    return ServiceCard(
                      service: svc,
                      isSelected: isSel,
                      onTap: () => notifier.toggle(svc),
                    );
                  },
                ),
              ),

              if (basket.isNotEmpty)
                BasketBar(
                  totalDuration: notifier.totalDuration,
                  totalPrice: notifier.totalPrice,
                  onNext: () => Navigator.push(
                    context,
                    _fadeRoute(const SlotSelectionScreen()),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _glassPill() => ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.gold.withOpacity(0.5)),
            ),
            child: const Row(
              children: [
                Text('✂️', style: TextStyle(fontSize: 14)),
                SizedBox(width: 6),
                Text('OMNIBOOK',
                    style: TextStyle(
                      color: AppTheme.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.8,
                    )),
              ],
            ),
          ),
        ),
      );

  static Widget _glassIconBtn(IconData icon, {bool badge = false}) =>
      Stack(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
          ),
        ),
        if (badge)
          Positioned(
            top: 7,
            right: 7,
            child: Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                  color: AppTheme.gold, shape: BoxShape.circle),
            ),
          ),
      ]);

  static Widget _statGlassPill(IconData icon, String label) => ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.38),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withOpacity(0.20)),
            ),
            child: Row(children: [
              Icon(icon, size: 15, color: Colors.white70),
              const SizedBox(width: 5),
              Text(label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2)),
            ]),
          ),
        ),
      );

  static Route _fadeRoute(Widget page) => PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      );
}
