import 'package:ecomace_app/core/theme/auth_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timer_count_down/timer_count_down.dart';

class FlashSaleHeader extends StatelessWidget {
  const FlashSaleHeader({super.key, required this.endsAt});

  final DateTime? endsAt;

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AuthTheme.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                size: 16,
                color: AuthTheme.accent,
              ),
            ),
            const SizedBox(width: 8),
            Text('Flash Sale', style: AuthTheme.heading.copyWith(fontSize: 16)),
          ],
        ),
        if (endsAt != null) _countdown(),
      ],
    );
  }

  Widget _countdown() {
    final initialSeconds = endsAt!.difference(DateTime.now()).inSeconds;
    if (initialSeconds <= 0) return const SizedBox.shrink();

    return Countdown(
      seconds: initialSeconds,
      interval: const Duration(seconds: 1),
      build: (context, time) {
        final remaining = Duration(seconds: time.round());
        final hours = _twoDigits(remaining.inHours);
        final minutes = _twoDigits(remaining.inMinutes.remainder(60));
        final seconds = _twoDigits(remaining.inSeconds.remainder(60));

        return Row(
          children: [
            _timeUnit(hours, 'h'),
            _colon(),
            _timeUnit(minutes, 'm'),
            _colon(),
            _timeUnit(seconds, 's'),
          ],
        );
      },
    );
  }

  Widget _colon() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 3),
      child: Text(
        ':',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AuthTheme.accent,
        ),
      ),
    );
  }

  Widget _timeUnit(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AuthTheme.accent,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AuthTheme.accent.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
