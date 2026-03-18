import '../models/booking.dart';
import '../models/slot_info.dart';

/// Core algorithm: finds every 30-min slot in business hours and checks
/// whether AT LEAST ONE counter is free for the ENTIRE required duration.
class SlotFinder {
  static const int totalCounters  = 3;
  static const int openHour       = 9;   // 09:00 AM
  static const int closeHour      = 18;  // 06:00 PM
  static const int intervalMinutes = 30; // Grid granularity

  /// Two time windows overlap when:  startA < endB  AND  endA > startB
  static bool _overlaps(
    DateTime sA, DateTime eA,
    DateTime sB, DateTime eB,
  ) =>
      sA.isBefore(eB) && eA.isAfter(sB);

  /// Returns a list of [SlotInfo] for [date] given [totalDurationMinutes].
  static List<SlotInfo> getSlots({
    required DateTime date,
    required int totalDurationMinutes,
    required List<Booking> existingBookings,
  }) {
    final slots  = <SlotInfo>[];
    final open   = DateTime(date.year, date.month, date.day, openHour);
    final close  = DateTime(date.year, date.month, date.day, closeHour);

    var current = open;

    while (current.isBefore(close)) {
      final proposedEnd = current.add(Duration(minutes: totalDurationMinutes));

      // ── Edge-case: closing time trap ───────────────────────────────────
      // If the service would run past 6 PM, the slot is disabled.
      if (proposedEnd.isAfter(close)) {
        slots.add(SlotInfo(
          startTime: current, isAvailable: false, freeCounters: 0));
        current = current.add(const Duration(minutes: intervalMinutes));
        continue;
      }

      // ── Check each counter ────────────────────────────────────────────
      int freeCount = 0;
      int? firstFreeCounter;

      for (int c = 1; c <= totalCounters; c++) {
        final counterBookings =
            existingBookings.where((b) => b.counterId == c);

        // Counter is free only if no existing booking overlaps the window
        final isFree = !counterBookings.any((b) =>
            _overlaps(current, proposedEnd, b.startTime, b.endTime));

        if (isFree) {
          freeCount++;
          firstFreeCounter ??= c; // remember first available counter
        }
      }

      slots.add(SlotInfo(
        startTime:       current,
        isAvailable:     freeCount > 0,
        freeCounters:    freeCount,
        assignedCounter: firstFreeCounter,
      ));

      current = current.add(const Duration(minutes: intervalMinutes));
    }

    return slots;
  }
}