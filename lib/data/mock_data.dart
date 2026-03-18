import '../models/service.dart';
import '../models/booking.dart';

/// 6 hardcoded services
const List<Service> availableServices = [
  Service(
      id: 's1',
      name: 'Quick Trim',
      durationInMinutes: 15,
      price: 20,
      icon: '✂️'),
  Service(
      id: 's2',
      name: 'Haircut & Style',
      durationInMinutes: 45,
      price: 50,
      icon: '💇'),
  Service(
      id: 's3',
      name: 'Full Grooming',
      durationInMinutes: 90,
      price: 120,
      icon: '🧖'),
  Service(
      id: 's4',
      name: 'Beard Trim',
      durationInMinutes: 20,
      price: 15,
      icon: '🪒'),
  Service(
      id: 's5',
      name: 'Hair Color',
      durationInMinutes: 60,
      price: 80,
      icon: '🧴'),
  Service(
      id: 's6',
      name: 'Scalp Treatment',
      durationInMinutes: 30,
      price: 40,
      icon: '💆'),
];

/// Pre-loaded mock bookings (per assignment spec)
///   Counter 1 → 10:00 AM – 11:00 AM
///   Counter 2 → 10:30 AM – 11:30 AM
///   Counter 3 → 09:00 AM – 10:30 AM
List<Booking> getInitialBookings() {
  final today = DateTime.now();
  final d = DateTime(today.year, today.month, today.day);
  return [
    Booking(
      counterId: 1,
      startTime: d.add(const Duration(hours: 10)),
      endTime: d.add(const Duration(hours: 11)),
    ),
    Booking(
      counterId: 2,
      startTime: d.add(const Duration(hours: 10, minutes: 30)),
      endTime: d.add(const Duration(hours: 11, minutes: 30)),
    ),
    Booking(
      counterId: 3,
      startTime: d.add(const Duration(hours: 9)),
      endTime: d.add(const Duration(hours: 10, minutes: 30)),
    ),
  ];
}
