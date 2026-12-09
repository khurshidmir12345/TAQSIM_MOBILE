import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/translations.dart';
import '../../domain/models/rating_models.dart';

/// Reyting ranglari: 1-2-3 o'rin medallari.
abstract final class RatingColors {
  static const gold = Color(0xFFF2B01E);
  static const goldDeep = Color(0xFFD48806);
  static const silver = Color(0xFF9AA6B2);
  static const silverDeep = Color(0xFF6F7C89);
  static const bronze = Color(0xFFD08A4E);
  static const bronzeDeep = Color(0xFFA5622C);

  static Color? medal(int rank) => switch (rank) {
    1 => gold,
    2 => silver,
    3 => bronze,
    _ => null,
  };

  static Color? medalDeep(int rank) => switch (rank) {
    1 => goldDeep,
    2 => silverDeep,
    3 => bronzeDeep,
    _ => null,
  };
}

String ratingReason(S s, RatingAwardType type) => switch (type) {
  RatingAwardType.production => s.ratingReasonProduction,
  RatingAwardType.setup => s.ratingReasonSetup,
  RatingAwardType.premium => s.ratingReasonVerified,
  RatingAwardType.other => s.ratingReasonOther,
};

IconData ratingIcon(RatingAwardType type) => switch (type) {
  RatingAwardType.production => Icons.local_fire_department_rounded,
  RatingAwardType.setup => Icons.task_alt_rounded,
  RatingAwardType.premium => Icons.workspace_premium_rounded,
  RatingAwardType.other => Icons.star_rounded,
};

Color ratingTint(RatingAwardType type) => switch (type) {
  RatingAwardType.production => const Color(0xFFF2711C),
  RatingAwardType.setup => const Color(0xFF16A34A),
  RatingAwardType.premium => RatingColors.goldDeep,
  RatingAwardType.other => const Color(0xFF6366F1),
};

String ratingDate(BuildContext context, DateTime d) {
  final lang = Localizations.localeOf(context).languageCode;
  const registered = {'uz', 'ru', 'kk', 'tr', 'en'};
  final code = registered.contains(lang) ? lang : 'uz';
  try {
    return DateFormat('d MMMM yyyy', code).format(d);
  } catch (_) {
    return DateFormat('dd.MM.yyyy').format(d);
  }
}

/// Ball yozuvining sanasi: kunlik chiqimda — o'sha kun, aks holda berilgan payt.
DateTime? awardDate(RatingAward a) => a.type == RatingAwardType.production
    ? DateTime.tryParse(a.ref) ?? a.createdAt
    : a.createdAt;

/// Biznes rasmi (dumaloq), o'rin rangidagi halqa bilan.
class RatingAvatar extends StatelessWidget {
  const RatingAvatar({
    super.key,
    required this.name,
    required this.imageUrl,
    this.size = 44,
    this.ring,
    this.ringWidth = 2.5,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final Color? ring;
  final double ringWidth;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final fallback = Container(
      color: cs.primary.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          color: cs.primary,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.4,
        ),
      ),
    );
    final url = imageUrl;
    final inner = ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: url == null || url.isEmpty
            ? fallback
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (_, _) => fallback,
                errorWidget: (_, _, _) => fallback,
              ),
      ),
    );
    if (ring == null) return inner;
    return Container(
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, color: cs.surface),
        child: inner,
      ),
    );
  }
}

/// Yetakchiga nisbatan ball chizig'i ("poyga yo'lagi").
class RatingBar extends StatelessWidget {
  const RatingBar({
    super.key,
    required this.value,
    required this.color,
    this.height = 6,
    this.track,
  });

  final double value;
  final Color color;
  final double height;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: track ?? cs.onSurface.withValues(alpha: 0.07),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: v),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                heightFactor: 1,
                widthFactor: t < 0.02 && v > 0 ? 0.02 : t,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(height),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ro'yxat elementlari ketma-ket, yengil sirpanib paydo bo'ladi.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final delay = (index.clamp(0, 10)) * 0.06;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 380 + (delay * 1000).round()),
      builder: (context, t, child) {
        final local = delay >= 1
            ? t
            : ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
        final e = Curves.easeOutCubic.transform(local);
        return Opacity(
          opacity: e,
          child: Transform.translate(
            offset: Offset(0, (1 - e) * 14),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
