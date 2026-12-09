import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/translations.dart';
import '../../domain/models/rating_models.dart';
import '../../domain/providers/rating_provider.dart';
import 'rating_style.dart';

/// Har doim o'rnatilgan, ko'rinmas tinglovchi: yangi ball berilsa ekranda
/// animatsiya chiqaradi (nima uchun berilgani bilan).
class RatingAwardHost extends ConsumerStatefulWidget {
  const RatingAwardHost({super.key});

  @override
  ConsumerState<RatingAwardHost> createState() => _RatingAwardHostState();
}

class _RatingAwardHostState extends ConsumerState<RatingAwardHost>
    with WidgetsBindingObserver {
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref
            .read(ratingAwardsProvider.notifier)
            .schedule(const Duration(seconds: 2));
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(ratingAwardsProvider.notifier).schedule();
    }
  }

  Future<void> _show(RatingAwardBatch batch) async {
    if (_showing) return;
    _showing = true;
    await showRatingAwardDialog(context, batch);
    _showing = false;
    if (mounted) await ref.read(ratingAwardsProvider.notifier).consume();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(ratingAwardsProvider, (prev, next) {
      if (next != null) _show(next);
    });
    return const SizedBox.shrink();
  }
}

Future<void> showRatingAwardDialog(
  BuildContext context,
  RatingAwardBatch batch,
) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'rating-award',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, _, _) => RatingAwardDialog(batch: batch),
    transitionBuilder: (_, anim, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
      child: child,
    ),
  );
}

/// "+N ball" animatsiyasi: medal sakrab chiqadi, uchqunlar tarqaladi,
/// raqam sanab ko'tariladi va har bir sabab alohida yoziladi.
class RatingAwardDialog extends StatefulWidget {
  const RatingAwardDialog({super.key, required this.batch});

  final RatingAwardBatch batch;

  @override
  State<RatingAwardDialog> createState() => _RatingAwardDialogState();
}

class _RatingAwardDialogState extends State<RatingAwardDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    _c.forward();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) HapticFeedback.lightImpact();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _interval(double a, double b, [Curve c = Curves.easeOut]) =>
      CurvedAnimation(
        parent: _c,
        curve: Interval(a, b, curve: c),
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final batch = widget.batch;
    final mainType = batch.items.length == 1
        ? batch.items.first.type
        : RatingAwardType.other;

    final medal = _interval(0, 0.45, Curves.elasticOut);
    final burst = _interval(0.05, 0.75);
    final count = _interval(0.25, 0.7, Curves.easeOutCubic);
    final body = _interval(0.45, 0.9);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Material(
          color: cs.surface,
          borderRadius: BorderRadius.circular(28),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 170,
                    height: 150,
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (context, _) => CustomPaint(
                        painter: _BurstPainter(burst.value),
                        child: Center(
                          child: Transform.scale(
                            scale: medal.value,
                            child: Transform.rotate(
                              angle: (1 - medal.value) * -0.6,
                              child: _Medal(type: mainType),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: count,
                    builder: (context, _) => Text(
                      '+${(batch.points * count.value).round()}',
                      style: const TextStyle(
                        fontSize: 46,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        color: RatingColors.goldDeep,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.ratingAwardTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeTransition(
                    opacity: body,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.15),
                        end: Offset.zero,
                      ).animate(body),
                      child: Column(
                        children: [
                          for (final a in batch.items) _ReasonRow(award: a),
                          const SizedBox(height: 10),
                          Text(
                            s.ratingAwardTotal(batch.total),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(s.ratingAwardOk),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal({required this.type});

  final RatingAwardType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFD45C), RatingColors.gold, RatingColors.goldDeep],
        ),
        boxShadow: [
          BoxShadow(
            color: RatingColors.gold.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.55),
            width: 2,
          ),
        ),
        child: Icon(
          type == RatingAwardType.other
              ? Icons.emoji_events_rounded
              : ratingIcon(type),
          color: Colors.white,
          size: 42,
        ),
      ),
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({required this.award});

  final RatingAward award;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final tint = ratingTint(award.type);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 9, 12, 9),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(ratingIcon(award.type), size: 17, color: tint),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              ratingReason(s, award.type),
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '+${award.points}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: tint,
            ),
          ),
        ],
      ),
    );
  }
}

/// Medal atrofida tarqaladigan uchqunlar.
class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);

  final double t;

  static const _colors = [
    RatingColors.gold,
    Color(0xFFF2711C),
    Color(0xFF16A34A),
    Color(0xFF6366F1),
    Color(0xFFEC4899),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final center = size.center(Offset.zero);
    final paint = Paint();
    const n = 18;
    for (var i = 0; i < n; i++) {
      final angle = (i / n) * 2 * math.pi + (i.isEven ? 0.12 : -0.08);
      final dist = 40 + (i % 3 == 0 ? 46 : 34) * Curves.easeOut.transform(t);
      final p = center + Offset(math.cos(angle), math.sin(angle)) * dist;
      paint.color = _colors[i % _colors.length].withValues(alpha: 1 - t);
      final r = (i % 3 == 0 ? 4.5 : 3.0) * (1 - t * 0.5);
      if (i.isEven) {
        canvas.drawCircle(p, r, paint);
      } else {
        canvas.save();
        canvas.translate(p.dx, p.dy);
        canvas.rotate(angle + t * 3);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: r * 2.6, height: r),
            const Radius.circular(1),
          ),
          paint,
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}
