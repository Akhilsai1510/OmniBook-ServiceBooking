import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/slot_info.dart';
import '../providers/booking_provider.dart';
import '../theme/app_theme.dart';
import 'booking_confirmation_screen.dart';

class SlotSelectionScreen extends ConsumerWidget {
  const SlotSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final basket = ref.watch(basketProvider);
    final slots = ref.watch(slotsProvider);
    final selectedDate = ref.watch(selectedDateProvider);
    final selectedSlot = ref.watch(selectedSlotProvider);

    final totalDuration =
        basket.fold<int>(0, (s, sv) => s + sv.durationInMinutes);
    final totalPrice = basket.fold<double>(0.0, (s, sv) => s + sv.price);
    final availCount = slots.where((s) => s.isAvailable).length;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(bottom: BorderSide(color: AppTheme.border)),
              ),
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
                          size: 15, color: AppTheme.textPri),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Choose a Slot',
                      style: TextStyle(
                        color: AppTheme.textPri,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      )),
                  const Spacer(),
                  // Date picker
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                        builder: (ctx, child) => Theme(
                          data: ThemeData.dark().copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: AppTheme.gold,
                              onPrimary: Colors.black,
                              surface: AppTheme.card,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        ref.read(selectedDateProvider.notifier).state = picked;
                        ref.read(selectedSlotProvider.notifier).state = null;
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: AppTheme.card,
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: AppTheme.gold.withOpacity(0.45)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 14, color: AppTheme.gold),
                        const SizedBox(width: 7),
                        Text(
                          DateFormat('MMM dd').format(selectedDate),
                          style: const TextStyle(
                            color: AppTheme.gold,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down_rounded,
                            size: 16, color: AppTheme.gold),
                      ]),
                    ),
                  ),
                ],
              ),
            ),

            // ── Info strip ────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  _infoCell(Icons.schedule_outlined, '$totalDuration mins'),
                  _vDiv(),
                  _infoCell(Icons.attach_money_rounded,
                      '\$${totalPrice.toStringAsFixed(0)}'),
                  _vDiv(),
                  _infoCell(Icons.event_available_outlined, '$availCount open',
                      gold: true),
                ],
              ),
            ),

            // ── Seat legend ───────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _legendBox(AppTheme.card, AppTheme.border, AppTheme.textPri,
                      'Available'),
                  const SizedBox(width: 20),
                  _legendBox(const Color(0xFF3A0A0A), const Color(0xFFE05454),
                      const Color(0xFFE05454), 'Fully Booked'),
                  const SizedBox(width: 20),
                  _legendBox(
                      AppTheme.gold, AppTheme.gold, Colors.black, 'Selected'),
                ],
              ),
            ),

            // ── Counters legend ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _counterDot(
                      const Color(0xFF1A3A1A), AppTheme.success, '3 free'),
                  const SizedBox(width: 16),
                  _counterDot(
                      const Color(0xFF2A2A1A), AppTheme.gold, '1–2 free'),
                  const SizedBox(width: 16),
                  _counterDot(const Color(0xFF3A0A0A), AppTheme.error, 'Full'),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Available Time Slots',
                    style: TextStyle(
                      color: AppTheme.textPri,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    )),
              ),
            ),

            // ── Seat grid ─────────────────────────────────────────────
            Expanded(
              child: slots.isEmpty
                  ? const _EmptySlots()
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5, // 4 columns
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1.1, // perfect square
                      ),
                      itemCount: slots.length,
                      itemBuilder: (ctx, i) {
                        final s = slots[i];
                        final isSel = selectedSlot?.startTime == s.startTime;
                        return _SeatTile(
                          slot: s,
                          isSelected: isSel,
                          onTap: () {
                            ref.read(selectedSlotProvider.notifier).state =
                                isSel ? null : s;
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // ── Bottom CTA ────────────────────────────────────────────────
      bottomNavigationBar: selectedSlot == null
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(top: BorderSide(color: AppTheme.border)),
              ),
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('hh:mm a').format(selectedSlot.startTime),
                        style: const TextStyle(
                          color: AppTheme.textPri,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                      Text(
                        'Counter ${selectedSlot.assignedCounter}  •  $totalDuration mins',
                        style: AppTheme.caption,
                      ),
                    ],
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder: (_, __, ___) =>
                            const BookingConfirmationScreen(),
                        transitionsBuilder: (_, a, __, c) =>
                            FadeTransition(opacity: a, child: c),
                        transitionDuration: const Duration(milliseconds: 300),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 15),
                      decoration: AppTheme.goldButtonDecor(),
                      child: const Text('Continue', style: AppTheme.buttonText),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────
  static Widget _infoCell(IconData icon, String text, {bool gold = false}) =>
      Expanded(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 14, color: gold ? AppTheme.gold : AppTheme.textSec),
            const SizedBox(width: 5),
            Text(text,
                style: TextStyle(
                  color: gold ? AppTheme.gold : AppTheme.textPri,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                )),
          ],
        ),
      );

  static Widget _vDiv() =>
      Container(width: 1, height: 20, color: AppTheme.border);

  static Widget _legendBox(
          Color bg, Color border, Color textColor, String label) =>
      Row(children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: border, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
                color: textColor, fontSize: 11, fontWeight: FontWeight.w500)),
      ]);

  static Widget _counterDot(Color bg, Color dot, String label) =>
      Row(children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(color: AppTheme.textSec, fontSize: 11)),
      ]);
}

// ── Seat Tile ─────────────────────────────────────────────────────────

class _SeatTile extends StatelessWidget {
  final SlotInfo slot;
  final bool isSelected;
  final VoidCallback? onTap;

  const _SeatTile({
    required this.slot,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool avail = slot.isAvailable;
    final int free = slot.freeCounters;

    // Colour logic
    Color bg, borderColor, timeColor, amColor, badgeColor, badgeText;

    if (isSelected) {
      bg = AppTheme.gold;
      borderColor = AppTheme.gold;
      timeColor = Colors.black;
      amColor = Colors.black.withOpacity(0.6);
      badgeColor = Colors.black.withOpacity(0.18);
      badgeText = Colors.black;
    } else if (!avail) {
      // Red — fully booked
      bg = const Color(0xFF2A0808);
      borderColor = const Color(0xFFE05454).withOpacity(0.6);
      timeColor = const Color(0xFFE05454).withOpacity(0.6);
      amColor = const Color(0xFFE05454).withOpacity(0.4);
      badgeColor = const Color(0xFFE05454).withOpacity(0.12);
      badgeText = const Color(0xFFE05454).withOpacity(0.7);
    } else if (free == 3) {
      // All 3 counters free — green tint
      bg = const Color(0xFF0D2010);
      borderColor = AppTheme.success.withOpacity(0.4);
      timeColor = AppTheme.textPri;
      amColor = AppTheme.textSec;
      badgeColor = AppTheme.success.withOpacity(0.12);
      badgeText = AppTheme.success;
    } else {
      // 1–2 counters free — gold tint
      bg = const Color(0xFF1C1500);
      borderColor = AppTheme.gold.withOpacity(0.3);
      timeColor = AppTheme.textPri;
      amColor = AppTheme.textSec;
      badgeColor = AppTheme.gold.withOpacity(0.1);
      badgeText = AppTheme.gold;
    }

    return GestureDetector(
      onTap: avail ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                      color: AppTheme.gold.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3))
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Time
            Text(
              DateFormat('hh:mm').format(slot.startTime),
              style: TextStyle(
                color: timeColor,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
            ),
            Text(
              DateFormat('a').format(slot.startTime),
              style: TextStyle(
                color: amColor,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),

            // Badge — "Full" / "1 free" / "3 free"
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                avail ? '$free free' : 'Full',
                style: TextStyle(
                  color: badgeText,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ──────────────────────────────────────────────────────

class _EmptySlots extends StatelessWidget {
  const _EmptySlots();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.goldFaint,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderGold),
            ),
            child: const Icon(Icons.calendar_today_outlined,
                color: AppTheme.gold, size: 28),
          ),
          const SizedBox(height: 14),
          const Text('No slots available',
              style: TextStyle(
                  color: AppTheme.textPri,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          const Text('Try selecting a different date', style: AppTheme.body),
        ],
      ),
    );
  }
}
