import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BasketBar extends StatelessWidget {
  final int totalDuration;
  final double totalPrice;
  final VoidCallback onNext;

  const BasketBar({
    super.key,
    required this.totalDuration,
    required this.totalPrice,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.45),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.12)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                // Duration + price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.schedule_outlined,
                            size: 13, color: Colors.white54),
                        const SizedBox(width: 4),
                        Text(
                          '$totalDuration mins',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    ShaderMask(
                      shaderCallback: (b) =>
                          AppTheme.goldGradient.createShader(b),
                      child: Text(
                        '\$${totalPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 28,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // CTA
                GestureDetector(
                  onTap: onNext,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 15),
                    decoration: AppTheme.goldButtonDecor(),
                    child: const Row(
                      children: [
                        Text('Book a Slot', style: AppTheme.buttonText),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward_rounded,
                            color: Colors.black, size: 17),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
