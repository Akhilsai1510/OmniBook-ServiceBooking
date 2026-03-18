class SlotInfo {
  final DateTime startTime;
  final bool isAvailable;
  final int freeCounters; // How many counters are free for this window
  final int? assignedCounter; // First free counter (null if unavailable)

  const SlotInfo({
    required this.startTime,
    required this.isAvailable,
    required this.freeCounters,
    this.assignedCounter,
  });
}
