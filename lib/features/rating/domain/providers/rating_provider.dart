import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_provider.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../home/domain/providers/daily_provider.dart';
import '../../../setup/domain/providers/setup_provider.dart';
import '../../data/rating_repository.dart';
import '../models/rating_models.dart';

final ratingRepositoryProvider = Provider<RatingRepository>((ref) {
  return RatingRepository(ref.read(apiClientProvider));
});

/// Reyting jadvali va joriy biznesning o'rni. Do'kon almashsa qayta yuklanadi.
class RatingNotifier extends AsyncNotifier<RatingOverview?> {
  @override
  Future<RatingOverview?> build() async {
    final shopId = ref.watch(shopProvider.select((s) => s.selected?.id));
    if (shopId == null) return null;
    return ref.read(ratingRepositoryProvider).overview(shopId);
  }

  Future<void> refresh() async {
    final shopId = ref.read(shopProvider).selected?.id;
    if (shopId == null) return;
    final next = await AsyncValue.guard(
      () => ref.read(ratingRepositoryProvider).overview(shopId),
    );
    // Xatoda eski ro'yxat qolsin — pastga tortib yangilashda ekran bo'shab qolmaydi.
    if (next.hasValue || !state.hasValue) state = next;
  }
}

final ratingProvider = AsyncNotifierProvider<RatingNotifier, RatingOverview?>(
  RatingNotifier.new,
);

/// Biznes tafsiloti (reytingda ustiga bosilganda).
final ratingBusinessProvider = FutureProvider.autoDispose
    .family<RatingBusiness, String>((ref, targetId) {
      final shopId = ref.watch(shopProvider.select((s) => s.selected?.id));
      return ref
          .read(ratingRepositoryProvider)
          .business(shopId ?? '', targetId);
    });

/// Animatsiya kutayotgan yangi ballar.
class RatingAwardBatch {
  const RatingAwardBatch(this.items, this.total);

  final List<RatingAward> items;
  final int total;

  int get points => items.fold(0, (sum, a) => sum + a.points);
}

/// Yangi berilgan ballarni kuzatadi: chiqim qo'shilganda, retsept
/// yaratilganda, do'kon almashganda va ilova ochilganda tekshiradi.
/// Ekranda animatsiya ko'rsatilgach [consume] ularni "ko'rildi" qiladi.
class RatingAwardsNotifier extends Notifier<RatingAwardBatch?> {
  Timer? _debounce;
  bool _busy = false;

  @override
  RatingAwardBatch? build() {
    ref.onDispose(() => _debounce?.cancel());
    ref.listen(shopProvider.select((s) => s.selected?.id), (prev, next) {
      if (prev != next) {
        state = null;
        schedule();
      }
    });
    ref.listen(dailyReportProvider.select((s) => s.productions.length), (
      prev,
      next,
    ) {
      if (prev != null && next > prev) schedule();
    });
    ref.listen(recipeProvider.select((s) => s.items.length), (prev, next) {
      if (prev != null && next > prev) schedule();
    });
    return null;
  }

  /// Server ball berib ulgurishi uchun biroz kutib tekshiradi.
  void schedule([Duration delay = const Duration(milliseconds: 700)]) {
    _debounce?.cancel();
    _debounce = Timer(delay, check);
  }

  Future<void> check() async {
    final shopId = ref.read(shopProvider).selected?.id;
    if (shopId == null || _busy || state != null) return;
    _busy = true;
    try {
      final (items, total) = await ref
          .read(ratingRepositoryProvider)
          .unseen(shopId);
      if (items.isNotEmpty && ref.read(shopProvider).selected?.id == shopId) {
        state = RatingAwardBatch(items, total);
      }
    } catch (_) {
      // Tarmoq xatosi — keyingi tekshiruvda chiqadi.
    } finally {
      _busy = false;
    }
  }

  Future<void> consume() async {
    final batch = state;
    final shopId = ref.read(shopProvider).selected?.id;
    state = null;
    if (batch == null || shopId == null) return;
    try {
      await ref.read(ratingRepositoryProvider).markSeen(shopId, [
        for (final a in batch.items) a.id,
      ]);
    } catch (_) {}
    unawaited(ref.read(ratingProvider.notifier).refresh());
  }
}

final ratingAwardsProvider =
    NotifierProvider<RatingAwardsNotifier, RatingAwardBatch?>(
      RatingAwardsNotifier.new,
    );
