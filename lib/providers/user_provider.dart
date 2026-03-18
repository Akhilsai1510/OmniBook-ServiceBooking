import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String address;
  final int    bookings;
  final double rating;
  final double spent;
  final bool   isProfileComplete;

  const UserProfile({
    this.name             = '',
    this.email            = '',
    this.phone            = '',
    this.address          = '',
    this.bookings         = 0,
    this.rating           = 0.0,
    this.spent            = 0.0,
    this.isProfileComplete = false,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts.last[0]).toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    int?    bookings,
    double? rating,
    double? spent,
    bool?   isProfileComplete,
  }) =>
      UserProfile(
        name:             name             ?? this.name,
        email:            email            ?? this.email,
        phone:            phone            ?? this.phone,
        address:          address          ?? this.address,
        bookings:         bookings         ?? this.bookings,
        rating:           rating           ?? this.rating,
        spent:            spent            ?? this.spent,
        isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      );
}

class UserNotifier extends StateNotifier<UserProfile> {
  UserNotifier() : super(const UserProfile()) {
    _loadFromPrefs();
  }

  // ── Keys ────────────────────────────────────────────────────────
  static const _kName     = 'user_name';
  static const _kEmail    = 'user_email';
  static const _kPhone    = 'user_phone';
  static const _kAddress  = 'user_address';
  static const _kBookings = 'user_bookings';
  static const _kRating   = 'user_rating';
  static const _kSpent    = 'user_spent';
  static const _kComplete = 'user_complete';

  // ── Load saved data on app start ────────────────────────────────
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    state = UserProfile(
      name:             prefs.getString(_kName)    ?? '',
      email:            prefs.getString(_kEmail)   ?? '',
      phone:            prefs.getString(_kPhone)   ?? '',
      address:          prefs.getString(_kAddress) ?? '',
      bookings:         prefs.getInt(_kBookings)   ?? 0,
      rating:           prefs.getDouble(_kRating)  ?? 0.0,
      spent:            prefs.getDouble(_kSpent)   ?? 0.0,
      isProfileComplete: prefs.getBool(_kComplete) ?? false,
    );
  }

  // ── Save all data to prefs ───────────────────────────────────────
  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kName,     state.name);
    await prefs.setString(_kEmail,    state.email);
    await prefs.setString(_kPhone,    state.phone);
    await prefs.setString(_kAddress,  state.address);
    await prefs.setInt   (_kBookings, state.bookings);
    await prefs.setDouble(_kRating,   state.rating);
    await prefs.setDouble(_kSpent,    state.spent);
    await prefs.setBool  (_kComplete, state.isProfileComplete);
  }

  // ── Called on login — loads existing profile for that email ──────
  Future<void> setEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_kEmail) ?? '';

    if (savedEmail == email) {
      // Same user — reload their saved data
      await _loadFromPrefs();
    } else {
      // New user — reset everything except email
      state = UserProfile(email: email);
      await _saveToPrefs();
    }
  }

  // ── Save profile details ─────────────────────────────────────────
  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    state = state.copyWith(
      name:             name,
      email:            email,
      phone:            phone,
      address:          address,
      isProfileComplete: name.isNotEmpty && phone.isNotEmpty,
    );
    await _saveToPrefs();
  }

  // ── Called when booking is confirmed ────────────────────────────
  Future<void> recordBooking(double amount) async {
    // Update rating slightly (simulated)
    final newRating = state.bookings == 0
        ? 4.5
        : ((state.rating * state.bookings + 4.5) /
            (state.bookings + 1));

    state = state.copyWith(
      bookings: state.bookings + 1,
      spent:    state.spent + amount,
      rating:   double.parse(newRating.toStringAsFixed(1)),
    );
    await _saveToPrefs();
  }

  // ── Sign out — clears state but keeps prefs for next login ───────
  Future<void> signOut() async {
    state = const UserProfile();
  }

  // ── Full clear (for testing) ─────────────────────────────────────
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = const UserProfile();
  }
}

final userProvider =
    StateNotifierProvider<UserNotifier, UserProfile>(
  (_) => UserNotifier(),
);