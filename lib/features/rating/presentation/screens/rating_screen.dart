import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/models/rating_models.dart';
import '../../domain/providers/rating_provider.dart';
import '../widgets/rating_business_sheet.dart';
import '../widgets/rating_style.dart';

/// Biznes reytingi — yuqoridan pastga: avval o'z o'rningiz va keyingi
/// o'ringacha qolgan ball, keyin yetakchilar "poyga yo'lagi" bilan.
class RatingScreen extends ConsumerStatefulWidget {
  const RatingScreen({super.key});

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  @override
  void initState() {
    super.initState();
    // Har ochilganda yangi holat (keshdagi ro'yxat darhol ko'rinadi).
    Future.microtask(() => ref.read(ratingProvider.notifier).refresh());
  }

  void _open(RatingLeader l) {
    HapticFeedback.selectionClick();
    RatingBusinessSheet.show(context, l);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final async = ref.watch(ratingProvider);
    final isOwner = ref.watch(isOwnerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.ratingTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (isOwner)
            IconButton(
              tooltip: s.ratingSettings,
              icon: const Icon(Icons.tune_rounded),
              onPressed: () => context.push('/rating/settings'),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: switch (async) {
        AsyncData(:final value) when value != null => RefreshIndicator(
          onRefresh: () => ref.read(ratingProvider.notifier).refresh(),
          child: _RatingBody(overview: value, onOpen: _open),
        ),
        AsyncError() when !async.hasValue => ErrorRetryWidget(
          message: s.snackbarErrorGeneric,
          onRetry: () => ref.invalidate(ratingProvider),
        ),
        _ => const AppLoading(),
      },
    );
  }
}

class _RatingBody extends StatelessWidget {
  const _RatingBody({required this.overview, required this.onOpen});

  final RatingOverview overview;
  final ValueChanged<RatingLeader> onOpen;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final leaders = overview.leaders;
    final top = leaders.isEmpty ? 1 : leaders.first.points;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        FadeSlideIn(
          index: 0,
          child: _HeroCard(me: overview.me, leaders: leaders),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              s.ratingLeaders,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const Spacer(),
            if (leaders.isNotEmpty)
              Text(
                s.ratingBusinessesCount(overview.me.total),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (leaders.isEmpty)
          const _Empty()
        else
          for (final (i, l) in leaders.indexed)
            FadeSlideIn(
              index: i + 1,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: l.rank <= 3
                    ? _ChampionCard(
                        leader: l,
                        ratio: top == 0 ? 0 : l.points / top,
                        onTap: () => onOpen(l),
                      )
                    : _LeaderRow(
                        leader: l,
                        ratio: top == 0 ? 0 : l.points / top,
                        onTap: () => onOpen(l),
                      ),
              ),
            ),
      ],
    );
  }
}

/// "Sizning o'rningiz": o'rin, ball va keyingi o'ringacha qancha qolgani.
class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.me, required this.leaders});

  final RatingMe me;
  final List<RatingLeader> leaders;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final rank = me.rank;

    // Keyingi o'ringacha: teng ballda oldin qo'shilgan yuqorida — +1 kerak.
    RatingLeader? above;
    if (rank != null && rank > 1) {
      above = leaders.where((l) => l.rank == rank - 1).firstOrNull;
    }
    final wouldBe = rank == null
        ? leaders.where((l) => l.points >= me.points).length + 1
        : null;

    final String progressText;
    double progress;
    if (rank == 1) {
      progressText = s.ratingLeaderNow;
      progress = 1;
    } else if (above != null) {
      progressText = s.ratingToNext(above.rank, above.points - me.points + 1);
      progress = above.points == 0 ? 0 : me.points / above.points;
    } else if (rank == null) {
      progressText = s.ratingWouldBe(wouldBe!);
      progress = leaders.isEmpty || leaders.first.points == 0
          ? 0
          : me.points / leaders.first.points;
    } else {
      progressText = '';
      progress = 0;
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryLight,
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Bezak: yumshoq doiralar.
          const Positioned(
            right: -40,
            top: -50,
            child: _Circle(size: 170, alpha: 0.08),
          ),
          const Positioned(
            right: 50,
            bottom: -70,
            child: _Circle(size: 140, alpha: 0.06),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.ratingYourPlace,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                rank == null ? '—' : '$rank',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 46,
                                  height: 1,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -1.5,
                                ),
                              ),
                              if (rank != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: 6,
                                    bottom: 6,
                                  ),
                                  child: Text(
                                    '/ ${me.total}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.6,
                                      ),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    RatingAvatar(
                      name: me.name,
                      imageUrl: me.imageUrl,
                      size: 54,
                      ring: rank == null
                          ? Colors.white.withValues(alpha: 0.5)
                          : RatingColors.medal(rank) ??
                                Colors.white.withValues(alpha: 0.7),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        me.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: RatingColors.gold,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${me.points} ${s.ratingPoints}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (rank == null) ...[
                  const SizedBox(height: 10),
                  Text(
                    s.ratingNotListedShort,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ],
                if (progressText.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(
                        rank == 1
                            ? Icons.emoji_events_rounded
                            : Icons.trending_up_rounded,
                        size: 16,
                        color: rank == 1 ? RatingColors.gold : Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          progressText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RatingBar(
                    value: progress,
                    color: rank == 1 ? RatingColors.gold : Colors.white,
                    track: Colors.white.withValues(alpha: 0.18),
                    height: 7,
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _GlassButton(
                        icon: Icons.history_rounded,
                        label: s.ratingHistory,
                        onTap: () => context.push('/rating/history'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _GlassButton(
                        icon: Icons.help_outline_rounded,
                        label: s.ratingRules,
                        onTap: () => context.push('/rating/rules'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 1-2-3 o'rin: medal rangidagi alohida karta.
class _ChampionCard extends StatelessWidget {
  const _ChampionCard({
    required this.leader,
    required this.ratio,
    required this.onTap,
  });

  final RatingLeader leader;
  final double ratio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final medal = RatingColors.medal(leader.rank)!;
    final deep = RatingColors.medalDeep(leader.rank)!;
    final first = leader.rank == 1;

    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: EdgeInsets.fromLTRB(
            12,
            first ? 16 : 13,
            16,
            first ? 16 : 13,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                medal.withValues(alpha: first ? 0.22 : 0.16),
                cs.surface,
              ],
              stops: const [0, 0.7],
            ),
            border: Border.all(
              color: leader.isMe
                  ? cs.primary.withValues(alpha: 0.6)
                  : medal.withValues(alpha: 0.45),
              width: leader.isMe ? 1.6 : 1.2,
            ),
          ),
          child: Row(
            children: [
              _MedalBadge(rank: leader.rank),
              const SizedBox(width: 10),
              RatingAvatar(
                name: leader.name,
                imageUrl: leader.imageUrl,
                size: first ? 52 : 46,
                ring: medal,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NameLine(leader: leader, size: first ? 16 : 15),
                    const SizedBox(height: 8),
                    RatingBar(value: ratio, color: deep),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              _Points(points: leader.points, color: deep, big: first, s: s),
            ],
          ),
        ),
      ),
    );
  }
}

class _MedalBadge extends StatelessWidget {
  const _MedalBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final medal = RatingColors.medal(rank)!;
    final deep = RatingColors.medalDeep(rank)!;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(medal, Colors.white, 0.3)!, deep],
        ),
        boxShadow: [
          BoxShadow(
            color: medal.withValues(alpha: 0.45),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: rank == 1
          ? const Icon(
              Icons.emoji_events_rounded,
              color: Colors.white,
              size: 19,
            )
          : Text(
              '$rank',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
    );
  }
}

class _NameLine extends StatelessWidget {
  const _NameLine({required this.leader, this.size = 14.5});

  final RatingLeader leader;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Flexible(
          child: Text(
            leader.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (leader.isMe) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: cs.primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              s.ratingYou,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Points extends StatelessWidget {
  const _Points({
    required this.points,
    required this.color,
    required this.s,
    this.big = false,
  });

  final int points;
  final Color color;
  final S s;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$points',
          style: TextStyle(
            fontSize: big ? 22 : 18,
            height: 1,
            fontWeight: FontWeight.w900,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 3),
        Text(
          s.ratingPoints,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: cs.onSurface.withValues(alpha: 0.45),
          ),
        ),
      ],
    );
  }
}

/// 4-o'rindan pastdagilar — ixcham qator.
class _LeaderRow extends StatelessWidget {
  const _LeaderRow({
    required this.leader,
    required this.ratio,
    required this.onTap,
  });

  final RatingLeader leader;
  final double ratio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final me = leader.isMe;
    return Material(
      color: me
          ? Color.alphaBlend(cs.primary.withValues(alpha: 0.06), cs.surface)
          : cs.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(10, 11, 16, 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: me
                  ? cs.primary.withValues(alpha: 0.55)
                  : cs.outline.withValues(alpha: 0.12),
              width: me ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: me
                      ? cs.primary.withValues(alpha: 0.12)
                      : cs.onSurface.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  '${leader.rank}',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: me
                        ? cs.primary
                        : cs.onSurface.withValues(alpha: 0.6),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              RatingAvatar(
                name: leader.name,
                imageUrl: leader.imageUrl,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _NameLine(leader: leader),
                    const SizedBox(height: 7),
                    RatingBar(
                      value: ratio,
                      height: 5,
                      color: me
                          ? cs.primary
                          : cs.primary.withValues(alpha: 0.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              _Points(
                points: leader.points,
                color: me ? cs.primary : cs.onSurface,
                s: s,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: RatingColors.gold.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              size: 36,
              color: RatingColors.goldDeep,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            s.ratingEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            s.ratingEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: cs.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}
