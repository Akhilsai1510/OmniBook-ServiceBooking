import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service.dart';
import '../models/booking.dart';
import '../models/slot_info.dart';
import '../data/mock_data.dart';
import '../logic/slot_finder.dart';

// ── 1. Basket (selected services) ────────────────────────────────────────

class BasketNotifier extends StateNotifier<List<Service>> {
  BasketNotifier() : super([]);

  /// Toggle a service in / out of the basket
  void toggle(Service service) {
    if (state.any((s) => s.id == service.id)) {
      state = state.where((s) => s.id != service.id).toList();
    } else {
      state = [...state, service];
    }
  }

  void clear() => state = [];

  int    get totalDuration => state.fold(0,   (sum, s) => sum + s.durationInMinutes);
  double get totalPrice    => state.fold(0.0, (sum, s) => sum + s.price);
}

final basketProvider =
    StateNotifierProvider<BasketNotifier, List<Service>>(
  (_) => BasketNotifier(),
);

// ── 2. Existing + confirmed bookings ────────────────────────────────────

class BookingsNotifier extends StateNotifier<List<Booking>> {
  BookingsNotifier() : super(getInitialBookings());

  void addBooking(Booking booking) => state = [...state, booking];
}

final bookingsProvider =
    StateNotifierProvider<BookingsNotifier, List<Booking>>(
  (_) => BookingsNotifier(),
);

// ── 3. Selected date ─────────────────────────────────────────────────────

final selectedDateProvider =
    StateProvider<DateTime>((_) => DateTime.now());

// ── 4. Computed slot list (reacts to basket + bookings + date) ───────────

final slotsProvider = Provider<List<SlotInfo>>((ref) {
  final basket   = ref.watch(basketProvider);
  final bookings = ref.watch(bookingsProvider);
  final date     = ref.watch(selectedDateProvider);

  if (basket.isEmpty) return [];

  final totalDuration =
      basket.fold<int>(0, (sum, s) => sum + s.durationInMinutes);

  return SlotFinder.getSlots(
    date:                date,
    totalDurationMinutes: totalDuration,
    existingBookings:    bookings,
  );
});

// ── 5. Currently selected slot ──────────────────────────────────────────

final selectedSlotProvider = StateProvider<SlotInfo?>((_) => null);