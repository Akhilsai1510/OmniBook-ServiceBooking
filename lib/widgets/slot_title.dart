import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/slot_info.dart';
import '../theme/app_theme.dart';

class SlotTile extends StatelessWidget {
  final SlotInfo slot;
  final bool isSelected;
  final VoidCallback? onTap;

  const SlotTile({
    super.key,
    required this.slot,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool avail = slot.isAvailable;

    return GestureDetector(
      onTap: avail ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.goldGradient : null,
          color: isSelected
              ? null
              : avail
                  ? AppTheme.card
                  : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : avail
                    ? AppTheme.border
                    : AppTheme.border.withOpacity(0.4),
          ),
          boxShadow: isSelected ? AppTheme.goldShadow : null,
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              DateFormat('hh:mm').format(slot.startTime),
              style: TextStyle(
                color: isSelected
                    ? Colors.black
                    : avail
                        ? AppTheme.textPri
                        : AppTheme.textHint,
                fontWeight: FontWeight.w800,
                fontSize: 14,
                letterSpacing: 0.2,
              ),
            ),
            Text(
              DateFormat('a').format(slot.startTime),
              style: TextStyle(
                color: isSelected
                    ? Colors.black.withOpacity(0.6)
                    : avail
                        ? AppTheme.textSec
                        : AppTheme.textHint,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.black.withOpacity(0.15)
                    : avail
                        ? AppTheme.goldFaint
                        : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                avail ? '${slot.freeCounters} free' : 'Full',
                style: TextStyle(
                  color: isSelected
                      ? Colors.black
                      : avail
                          ? AppTheme.gold
                          : AppTheme.textHint,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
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