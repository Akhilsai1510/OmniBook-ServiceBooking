import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/booking.dart';
import '../providers/booking_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import 'service_selection_screen.dart';

class BookingConfirmationScreen extends ConsumerWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basket = ref.watch(basketProvider);
    final selectedSlot = ref.watch(selectedSlotProvider);
    if (selectedSlot == null) return const Scaffold(body: SizedBox());
    final selectedDate = ref.watch(selectedDateProvider);

    final totalDuration =
        basket.fold<int>(0, (s, sv) => s + sv.durationInMinutes);
    final totalPrice = basket.fold<double>(0.0, (s, sv) => s + sv.price);
    final endTime =
        selectedSlot.startTime.add(Duration(minutes: totalDuration));

    final timeFmt = DateFormat('hh:mm a');
    final dateFmt = DateFormat('EEE, MMMM dd, yyyy');

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────
          _buildHeader(context),

          // ── Body ────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              child: Column(
                children: [
                  // Hero card
                  _HeroCard(
                    slot: selectedSlot,
                    date: dateFmt.format(selectedDate),
                    startTime: timeFmt.format(selectedSlot.startTime),
                    endTime: timeFmt.format(endTime),
                    totalDuration: totalDuration,
                  ),
                  const SizedBox(height: 16),

                  // Services card
                  _ServicesCard(
                    basket: basket,
                    totalPrice: totalPrice,
                  ),
                  const SizedBox(height: 32),

                  // Confirm CTA
                  GestureDetector(
                    onTap: () => _confirm(context, ref, endTime, totalPrice),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: AppTheme.goldButtonDecor(radius: 16),
                      child: const Center(
                        child:
                            Text('Confirm & Book', style: AppTheme.buttonText),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Disclaimer
                  const Text(
                    'By confirming, you agree to our cancellation policy.',
                    style: AppTheme.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      color: AppTheme.surface,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 18),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  size: 16, color: AppTheme.textPri),
            ),
          ),
          const SizedBox(width: 14),
          const Text('Booking Summary', style: AppTheme.h2),
        ],
      ),
    );
  }

  void _confirm(BuildContext context, WidgetRef ref, DateTime endTime,
      double totalPrice) {
    final slot = ref.read(selectedSlotProvider);
    if (slot == null) return;
    // final price = ref.read(basketProvider)
    //     .fold<double>(0.0, (s, sv) => s + sv.price);
    ref.read(userProvider.notifier).recordBooking(totalPrice);
    ref.read(bookingsProvider.notifier).addBooking(Booking(
          counterId: slot.assignedCounter!,
          startTime: slot.startTime,
          endTime: endTime,
        ));
    ref.read(basketProvider.notifier).clear();
    ref.read(selectedSlotProvider.notifier).state = null;

    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const ServiceSelectionScreen(),
        transitionsBuilder: (_, a, __, c) =>
            FadeTransition(opacity: a, child: c),
        transitionDuration: const Duration(milliseconds: 500),
      ),
      (route) => false,
    );

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Colors.black, size: 18),
          SizedBox(width: 10),
          Text(
            'Booking confirmed! See you soon.',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      backgroundColor: AppTheme.gold,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: const Duration(seconds: 4),
    ));
  }
}

// ── Hero Card ────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  final dynamic slot;
  final String date;
  final String startTime;
  final String endTime;
  final int totalDuration;

  const _HeroCard({
    required this.slot,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.totalDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderGold),
      ),
      child: Column(
        children: [
          // Top accent
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: const BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                const Text(
                  'Your Appointment',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  startTime,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _row(Icons.calendar_today_outlined, 'Date', date),
                _divider(),
                _row(Icons.login_rounded, 'Start', startTime),
                _divider(),
                _row(Icons.logout_rounded, 'End', endTime),
                _divider(),
                _row(
                    Icons.timer_outlined, 'Duration', '$totalDuration minutes'),
                _divider(),
                _row(Icons.chair_outlined, 'Counter',
                    'Counter ${slot.assignedCounter}',
                    valueColor: AppTheme.gold),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value, {Color? valueColor}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 15, color: AppTheme.textSec),
            ),
            const SizedBox(width: 12),
            Text(label, style: AppTheme.body),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                color: valueColor ?? AppTheme.textPri,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );

  Widget _divider() =>
      Divider(height: 1, color: AppTheme.border.withOpacity(0.5));
}

// ── Services Card ────────────────────────────────────────────────────

class _ServicesCard extends StatelessWidget {
  final List<dynamic> basket;
  final double totalPrice;

  const _ServicesCard({
    required this.basket,
    required this.totalPrice,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.cardDecor(radius: 20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.goldFaint,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: AppTheme.borderGold),
                  ),
                  child: const Icon(Icons.spa_outlined,
                      color: AppTheme.gold, size: 16),
                ),
                const SizedBox(width: 10),
                const Text('Selected Services', style: AppTheme.h3),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),
          ...basket.map((s) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Center(
                              child: Text(s.icon,
                                  style: const TextStyle(fontSize: 20))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.name, style: AppTheme.h3),
                              Text('${s.durationInMinutes} mins',
                                  style: AppTheme.caption),
                            ],
                          ),
                        ),
                        Text(
                          '\$${s.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: AppTheme.textPri,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (basket.last != s)
                    const Divider(height: 1, color: AppTheme.border),
                ],
              )),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: const BoxDecoration(
              color: AppTheme.goldFaint,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Row(
              children: [
                const Text('Total',
                    style: TextStyle(
                      color: AppTheme.textPri,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    )),
                const Spacer(),
                ShaderMask(
                  shaderCallback: (b) => AppTheme.goldGradient.createShader(b),
                  child: Text(
                    '\$${totalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 26,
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
}
