import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/models/rating_models.dart';
import '../../domain/providers/rating_provider.dart';
import '../widgets/rating_style.dart';

/// Ball tarixi: jami, turlar bo'yicha taqsimot va oylar bo'yicha yozuvlar.
class RatingHistoryScreen extends ConsumerStatefulWidget {
  const RatingHistoryScreen({super.key});

  @override
  ConsumerState<RatingHistoryScreen> createState() =>
      _RatingHistoryScreenState();
}

class _RatingHistoryScreenState extends ConsumerState<RatingHistoryScreen> {
  final _items = <RatingAward>[];
  Map<RatingAwardType, int> _breakdown = const {};
  int _page = 0;
  int _total = 0;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _reload() async {
    setState(() {
      _items.clear();
      _page = 0;
      _hasMore = true;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    final shopId = ref.read(shopProvider).selected?.id;
    if (shopId == null || _loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(ratingRepositoryProvider)
          .history(shopId, page: _page + 1);
      if (!mounted) return;
      setState(() {
        _page++;
        _items.addAll(page.items);
        _total = page.total;
        _breakdown = page.breakdown;
        _hasMore = page.hasMore;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _loading = false);
  }

  String _month(BuildContext context, DateTime d) {
    final lang = Localizations.localeOf(context).languageCode;
    const registered = {'uz', 'ru', 'kk', 'tr', 'en'};
    final code = registered.contains(lang) ? lang : 'uz';
    String t;
    try {
      t = DateFormat('LLLL yyyy', code).format(d);
    } catch (_) {
      t = DateFormat('MM.yyyy').format(d);
    }
    return t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;

    final Widget body;
    if (_items.isEmpty && _error != null) {
      body = ErrorRetryWidget(
        message: _error is ApiException
            ? (_error! as ApiException).message
            : s.snackbarErrorGeneric,
        onRetry: _reload,
      );
    } else if (_items.isEmpty && _loading) {
      body = const AppLoading();
    } else {
      final children = <Widget>[
        _Summary(total: _total, breakdown: _breakdown),
        const SizedBox(height: 18),
      ];
      if (_items.isEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Icon(
                  Icons.hourglass_empty_rounded,
                  size: 36,
                  color: cs.onSurface.withValues(alpha: 0.3),
                ),
                const SizedBox(height: 10),
                Text(
                  s.ratingHistoryEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5)),
                ),
              ],
            ),
          ),
        );
      }
      String? lastMonth;
      for (final a in _items) {
        final d = awardDate(a);
        final m = d == null ? '' : _month(context, d);
        if (m != lastMonth) {
          lastMonth = m;
          children.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
              child: Text(
                m,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ),
          );
        }
        children.add(_AwardRow(award: a));
      }
      if (_loading && _items.isNotEmpty) {
        children.add(
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      body = RefreshIndicator(
        onRefresh: _reload,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.pixels > n.metrics.maxScrollExtent - 300) {
              _loadMore();
            }
            return false;
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: children,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.ratingHistory,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: body,
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.total, required this.breakdown});

  final int total;
  final Map<RatingAwardType, int> breakdown;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final parts = [
      (RatingAwardType.production, s.ratingRuleProductionTitle),
      (RatingAwardType.setup, s.ratingRuleSetupTitle),
      (RatingAwardType.premium, s.ratingRuleVerifiedTitle),
    ];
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
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.ratingTotalPoints,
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
                '$total',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.2,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  s.ratingPoints,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final (type, label) in parts)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      ratingIcon(type),
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    '${breakdown[type] ?? 0}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AwardRow extends StatelessWidget {
  const _AwardRow({required this.award});

  final RatingAward award;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final tint = ratingTint(award.type);
    final date = awardDate(award);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(ratingIcon(award.type), size: 21, color: tint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ratingReason(s, award.type),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (date != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    ratingDate(context, date),
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '+${award.points}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: tint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
