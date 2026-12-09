import '../../../inventory/presentation/widgets/low_stock_banner.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/shop_permissions.dart';
import '../../../../core/l10n/app_locale.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/providers/terminology_provider.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/time_format.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/time_badge.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../../tutorial/domain/providers/shop_tutorial_provider.dart';
import '../../../tutorial/presentation/widgets/tutorial_spotlight.dart';
import '../../../auth/domain/models/shop_model.dart';
import '../../domain/models/daily_report_model.dart';
import '../../domain/models/production_model.dart';
import '../../domain/providers/daily_provider.dart';
import '../widgets/production_summary_card.dart';
import '../widgets/sections_drawer.dart';

/// Qisqa sana formati. `intl` registratsiya qilmagan localelar uchun `uz`ga fallback.
String _formatDateShort(BuildContext context, DateTime d) {
  final lang = Localizations.localeOf(context).languageCode;
  const registered = {'uz', 'ru', 'kk', 'tr'};
  final code = registered.contains(lang) ? lang : 'uz';
  try {
    return DateFormat('d MMM', code).format(d);
  } catch (_) {
    return DateFormat('d MMM', 'uz').format(d);
  }
}

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  final _setupBtnKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() => ref.read(dailyReportProvider.notifier).loadToday());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Ilova fondan qaytganda sana filterini tozalaymiz — foydalanuvchi doim
  /// bugungi holatni ko'rishi kerak. Filter huddi tozalanib qolgandek ishlaydi.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final selected = ref.read(dailyReportProvider).selectedDate;
    if (selected != today) {
      ref.read(dailyReportProvider.notifier).loadToday();
    }
  }

  void refresh() {
    final selected = ref.read(dailyReportProvider).selectedDate;
    if (selected == null) {
      ref.read(dailyReportProvider.notifier).loadToday();
    } else {
      ref.read(dailyReportProvider.notifier).loadDate(selected);
    }
  }

  /// Sana filterini bugunga qaytaradi va ma'lumotlarni yangilaydi.
  /// Dashboard boshqa ekrandan qaytarilganda yoki bosh tabi tanlanganda
  /// chaqiriladi — foydalanuvchi doim bugungi holatni ko'radi.
  void resetToToday() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final selected = ref.read(dailyReportProvider).selectedDate;
    if (selected != today) {
      ref.read(dailyReportProvider.notifier).loadToday();
    }
  }

  DateTime get _selectedDate {
    final iso = ref.read(dailyReportProvider).selectedDate;
    if (iso == null) return DateTime.now();
    return DateTime.tryParse(iso) ?? DateTime.now();
  }

  Future<void> _pickDate() async {
    HapticFeedback.selectionClick();
    final now = DateTime.now();
    final initial = _selectedDate;
    final appLocale = ref.read(localeProvider).value ?? AppLocale.uz;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
      locale: materialLocaleFor(appLocale),
      // Faqat kalendar. Standart "qalamcha" rejimi oddiy matn maydoni beradi:
      // istalgan sonni yozib bo'ladi va noto'g'ri bo'lsa "format noto'g'ri"
      // deb xato chiqaradi. Kalendarda esa noto'g'ri sana kiritishning iloji yo'q.
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked == null) return;

    final iso = DateFormat('yyyy-MM-dd').format(picked);
    await ref.read(dailyReportProvider.notifier).loadDate(iso);
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  String _fmt(dynamic value) {
    final n = double.tryParse(value?.toString() ?? '0') ?? 0;
    if (n == n.truncateToDouble()) {
      return NumberFormat('#,##0', 'uz').format(n);
    }
    return NumberFormat('#,##0.##', 'uz').format(n);
  }

  /// Biznes tanlash/boshqarish ekraniga o'tadi. Oldin bottom-sheet edi, ammo
  /// Android'da past qirralar tizim tugmalari bilan to'qnashib, bir biznesli
  /// holatda kartani yarmi tagiga yopiltirar edi — endi doim to'liq sahifa.
  /// Qaytganda joriy do'konning ma'lumotlarini qayta yuklaymiz.
  Future<void> _openShopManager() async {
    HapticFeedback.selectionClick();
    // Do'kon almashsa `dailyReportProvider` o'zi tozalab qayta yuklaydi.
    await context.push('/shop-select');
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(shopProvider.select((s) => s.selected));
    final reportState = ref.watch(dailyReportProvider);
    final report = reportState.report;
    final cs = Theme.of(context).colorScheme;
    final pad = Responsive.horizontalPadding(context);
    final s = S.of(context);
    final term = ref.watch(terminologyProvider);
    final showHint = ref.watch(shopTutorialProvider);

    final scaffold = Scaffold(
      body: Column(
        children: [
          _DashboardHeader(
            shop: shop,
            pad: pad,
            setupBtnKey: _setupBtnKey,
            onShopTap: _openShopManager,
            onSetupTap: () => context.push('/setup'),
            onRatingTap: () {
              HapticFeedback.selectionClick();
              context.push('/rating');
            },
          ),
          Expanded(
            // Tugmalar ro'yxat ustida suzib turadi: foni shaffof, tagidagi
            // ro'yxat ko'rinib turadi va aylantirilganda joyidan qimirlamaydi.
            child: Stack(
              children: [
                Positioned.fill(
                  child: RefreshIndicator(
                    onRefresh: () async => refresh(),
                    color: cs.primary,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(0, 20, 0, pad + 96),
                      children: [
                        if (reportState.isLoading)
                          const Padding(
                            padding: EdgeInsets.all(48),
                            child: AppLoading(),
                          )
                        else ...[
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: pad),
                            child: RepaintBoundary(
                              child: _BalanceCard(
                                report: report,
                                fmt: _fmt,
                                selectedDate: _selectedDate,
                                isFiltered: !_isToday(_selectedDate),
                                onDateTap: _pickDate,
                                onHistoryTap: () {
                                  HapticFeedback.selectionClick();
                                  context.push('/history');
                                },
                                onCostTap: () {
                                  HapticFeedback.selectionClick();
                                  final d = _selectedDate;
                                  final iso =
                                      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                                  context.push('/ingredient-usage?date=$iso');
                                },
                              ),
                            ),
                          ),
                          LowStockBanner(pad: pad),
                          const SizedBox(height: 20),
                          RepaintBoundary(
                            child: _ProductCarousel(
                              productions: reportState.productions,
                              fmt: _fmt,
                              batchCountSuffix: s.dashboardBatchUnitGeneric,
                              fallbackUnit: term.productUnit,
                              fallbackCurrency: s.currency,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: pad),
                            child: _ProductionList(
                              productions: reportState.productions,
                              fmt: _fmt,
                              productUnit: term.productUnit,
                              batchCountSuffix: s.dashboardBatchUnitGeneric,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: pad,
                  right: pad,
                  bottom: 12,
                  child: _ActionBar(pad: pad),
                ),
                // O'ng chet: dastak bosilsa yoki chapga tortilsa bo'limlar chiqadi.
                const Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: SectionsEdgeHandle(),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (showHint) {
      return SpotlightOverlay(
        targetKey: _setupBtnKey,
        title: s.tutorialSettingsHintTitle,
        message: s.tutorialSettingsHintMessage,
        ctaLabel: s.gotIt,
        accentColor: AppColors.primary,
        onDismiss: () => ref.read(shopTutorialProvider.notifier).dismiss(),
        child: scaffold,
      );
    }

    return scaffold;
  }
}

class _DashboardHeader extends StatelessWidget {
  final ShopModel? shop;
  final double pad;
  final GlobalKey setupBtnKey;
  final VoidCallback onShopTap;
  final VoidCallback onSetupTap;
  final VoidCallback onRatingTap;

  const _DashboardHeader({
    required this.shop,
    required this.pad,
    required this.setupBtnKey,
    required this.onShopTap,
    required this.onSetupTap,
    required this.onRatingTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final title = (shop?.name.isNotEmpty == true) ? shop!.name : s.bakery;
    final addr = shop?.address?.trim();
    final bizColor = shop?.businessType?.color ?? cs.primary;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(pad, 12, pad, 16),
        child: Row(
          children: [
            // Bitta bosiladigan blok: do'kon belgisi + nomi + manzil.
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onShopTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        _ShopBadge(
                          bizColor: bizColor,
                          imageUrl: shop?.imageUrl,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: cs.onSurface,
                                        fontSize: 17.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  // Bosilsa boshqa biznesga o'tish mumkinligiga ishora.
                                  Icon(
                                    SolarIconsOutline.altArrowDown,
                                    size: 15,
                                    color: cs.onSurface.withValues(alpha: 0.4),
                                  ),
                                ],
                              ),
                              if (addr != null && addr.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  addr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: cs.onSurface.withValues(alpha: 0.5),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _TealIconBtn(
              icon: Icons.emoji_events_outlined,
              tooltip: s.ratingTitle,
              iconColor: const Color(0xFFD48806),
              onTap: onRatingTap,
            ),
            const SizedBox(width: 8),
            _TealIconBtn(
              key: setupBtnKey,
              icon: SolarIconsOutline.tuning_2,
              onTap: onSetupTap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Do'konni bildiruvchi belgi — biznes turining rangi bilan nozik tortilgan.
class _ShopBadge extends StatelessWidget {
  const _ShopBadge({required this.bizColor, this.imageUrl});

  final Color bizColor;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: CachedNetworkImage(
          imageUrl: url,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorWidget: (_, _, _) => _ShopBadge(bizColor: bizColor),
        ),
      );
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = bizColor.withValues(alpha: isDark ? 0.22 : 0.12);
    final fg = isDark ? Color.lerp(bizColor, Colors.white, 0.25)! : bizColor;

    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(SolarIconsBold.shop_2, color: fg, size: 21),
    );
  }
}

class _TealIconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color? iconColor;
  const _TealIconBtn({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final btn = Material(
      color: cs.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: iconColor ?? cs.onSurface, size: 20),
        ),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

class _BalanceCard extends StatelessWidget {
  final DailyReportModel? report;
  final String Function(dynamic) fmt;
  final DateTime selectedDate;
  final bool isFiltered;
  final VoidCallback onDateTap;
  final VoidCallback onHistoryTap;

  /// "Xom ashyo" ko'rsatkichi bosilganda — kunlik sarf sahifasi.
  final VoidCallback onCostTap;

  const _BalanceCard({
    required this.report,
    required this.fmt,
    required this.selectedDate,
    required this.isFiltered,
    required this.onDateTap,
    required this.onHistoryTap,
    required this.onCostTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final brightness = Theme.of(context).brightness;

    // Backend: sales.total_amount va net_sales — vozvratdan keyingi netto tushum.
    final netSales = report?.netSales ?? report?.sales.totalAmount ?? 0.0;

    // Asosiy sahifa faqat mahsulot hisobini yuritadi: tashqi xarajatlar
    // (ijara, yoqilg'i va h.k.) kassaning ishi va bu yerga qo'shilmaydi.
    final productCost = report?.expenses.ingredientCost ?? 0.0;
    final foyda = report?.profit ?? (netSales - productCost);
    final outletCredit = report?.outlets.credit ?? 0.0;

    final dateStr = _formatDateShort(context, selectedDate);
    final isLoss = foyda < 0;
    final gradColors = AppColors.balanceGradient(brightness, isLoss);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: gradColors.first.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isLoss ? s.todayLoss : s.todayProfit,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onDateTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Ink(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(
                          alpha: isFiltered ? 0.22 : 0.15,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: isFiltered
                            ? Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                              )
                            : null,
                      ),
                      padding: const EdgeInsets.fromLTRB(10, 4, 8, 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isFiltered) ...[
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFD166),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            dateStr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Summa va valyuta bitta qatorda qolishi kerak — uzun raqamda
                // "so'm" pastga tushib ketmasin.
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          fmt(foyda),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s.currency,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isLoss
                        ? Icons.trending_down_rounded
                        : Icons.trending_up_rounded,
                    color: isLoss
                        ? Colors.white.withValues(alpha: 0.9)
                        : const Color(0xFF98F4C8),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                _DashboardIconBtn(
                  icon: Icons.history_rounded,
                  tooltip: S.of(context).historyTitle,
                  onTap: onHistoryTap,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _BalanceProportionBar(income: netSales, expense: productCost),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _MiniKPI(
                    icon: Icons.arrow_upward_rounded,
                    label: s.netRevenue,
                    value: fmt(netSales),
                    valueColor: const Color(0xFF98F4C8),
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                Expanded(
                  child: _MiniKPI(
                    icon: Icons.arrow_downward_rounded,
                    label: s.dashboardProductCost,
                    value: fmt(productCost),
                    valueColor: const Color(0xFFFFCDD2),
                    onTap: onCostTap,
                  ),
                ),
              ],
            ),
            if (outletCredit.abs() > 0.005) ...[
              const SizedBox(height: 10),
              _OutletCreditLine(
                label: s.dashboardOutletCredit,
                value: fmt(outletCredit.abs()),
                isCredit: outletCredit > 0,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tushum va mahsulot xarajati nisbati — raqamlarni o'qimasdan ham
/// kunning holati ko'rinsin.
/// Balans kartasidagi qo'shimcha qator: do'konlarga nasiya berilgan (−)
/// yoki do'konlardan tushgan (+) pul.
class _OutletCreditLine extends StatelessWidget {
  const _OutletCreditLine({
    required this.label,
    required this.value,
    required this.isCredit,
  });

  final String label;
  final String value;
  final bool isCredit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.storefront_rounded,
          size: 14,
          color: Colors.white.withValues(alpha: 0.75),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          '${isCredit ? '−' : '+'}$value',
          style: TextStyle(
            color: isCredit ? const Color(0xFFFFE08A) : const Color(0xFF98F4C8),
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _BalanceProportionBar extends StatelessWidget {
  const _BalanceProportionBar({required this.income, required this.expense});

  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    final total = income + expense;

    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 6,
        child: total <= 0
            // Ma'lumot yo'q — neytral chiziq, bo'sh joy qolib ketmasin.
            ? ColoredBox(color: Colors.white.withValues(alpha: 0.18))
            : Row(
                children: [
                  Expanded(
                    flex: (income / total * 1000).round().clamp(1, 999),
                    child: const ColoredBox(color: Color(0xFF98F4C8)),
                  ),
                  Expanded(
                    flex: (expense / total * 1000).round().clamp(1, 999),
                    child: const ColoredBox(color: Color(0xFFFFCDD2)),
                  ),
                ],
              ),
      ),
    );
  }
}

class _MiniKPI extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  /// Berilsa — bosiladigan bo'ladi va o'ng chetida kichik strelka chiqadi
  /// (masalan xom ashyo → kunlik sarf sahifasi).
  final VoidCallback? onTap;

  const _MiniKPI({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        Icon(icon, color: valueColor, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (onTap != null)
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(7),
            ),
            child: const Icon(
              Icons.chevron_right_rounded,
              size: 16,
              color: Colors.white,
            ),
          ),
      ],
    );

    if (onTap == null) return row;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: row,
        ),
      ),
    );
  }
}

/// Balans cardidagi mini-tugma (history kabi sub-amallar uchun).
class _DashboardIconBtn extends StatelessWidget {
  const _DashboardIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.history_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      ),
    );
  }
}

/// Mahsulot bo'yicha karusel — har bitta tur uchun alohida card.
///
/// Bir kun ichida bir mahsulot bir necha marta yopilishi mumkin (3 partiya
/// = 3 ta `ProductionModel`). Bu yerda biz ularni `breadCategoryId` bo'yicha
/// guruhlaymiz va har bir tur uchun yagona xulosa cardini ko'rsatamiz:
/// - Sof miqdor (chiqarilgan − qaytarilgan)
/// - Sof tushum (yalpi summa − qaytarilgan summa)
/// - Birlik va valyuta — mahsulotning o'ziga xos ma'lumotidan.
class _ProductCarousel extends ConsumerWidget {
  const _ProductCarousel({
    required this.productions,
    required this.fmt,
    required this.batchCountSuffix,
    required this.fallbackUnit,
    required this.fallbackCurrency,
  });

  final List<ProductionModel> productions;
  final String Function(dynamic) fmt;
  final String batchCountSuffix;
  final String fallbackUnit;
  final String fallbackCurrency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pad = Responsive.horizontalPadding(context);
    final localeCode = ref.watch(
      localeProvider.select((a) => (a.value ?? AppLocale.uz).code),
    );

    if (productions.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: pad),
        child: const _ProductCarouselEmpty(),
      );
    }

    final groups = _groupProductions(
      productions,
      fallbackUnit: fallbackUnit,
      fallbackCurrency: fallbackCurrency,
      localeCode: localeCode,
    );

    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: pad),
        itemCount: groups.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) => RepaintBoundary(
          child: _ProductSummaryCard(
            group: groups[i],
            fmt: fmt,
            onTap: () => _showProductDetail(
              context,
              group: groups[i],
              fmt: fmt,
              batchCountSuffix: batchCountSuffix,
            ),
          ),
        ),
      ),
    );
  }

  static List<_ProductGroup> _groupProductions(
    List<ProductionModel> list, {
    required String fallbackUnit,
    required String fallbackCurrency,
    required String localeCode,
  }) {
    final map = <String, _ProductGroup>{};
    for (final p in list) {
      final cat = p.breadCategory;
      final unit =
          cat?.measurementUnit?.localizedName(localeCode) ??
          cat?.measurementUnit?.code ??
          fallbackUnit;
      final currency = cat?.priceSuffix(fallbackCurrency) ?? fallbackCurrency;
      final name = cat?.name ?? '';

      final existing = map[p.breadCategoryId];
      if (existing == null) {
        map[p.breadCategoryId] = _ProductGroup(
          categoryId: p.breadCategoryId,
          name: name,
          unit: unit,
          currency: currency,
          producedQty: p.breadProduced.toDouble(),
          returnedQty: p.returnsQuantityAllocated.toDouble(),
          grossAmount: p.grossRevenue,
          returnsAmount: p.returnsAmount,
          batches: [p],
        );
      } else {
        existing
          ..producedQty += p.breadProduced
          ..returnedQty += p.returnsQuantityAllocated
          ..grossAmount += p.grossRevenue
          ..returnsAmount += p.returnsAmount
          ..batches.add(p);
      }
    }
    final groups = map.values.toList()
      ..sort((a, b) => b.netAmount.compareTo(a.netAmount));
    return groups;
  }

  static void _showProductDetail(
    BuildContext context, {
    required _ProductGroup group,
    required String Function(dynamic) fmt,
    required String batchCountSuffix,
  }) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProductDetailSheet(
        group: group,
        fmt: fmt,
        batchCountSuffix: batchCountSuffix,
      ),
    );
  }
}

/// Bitta mahsulot turi uchun bugungi xulosa.
class _ProductGroup {
  _ProductGroup({
    required this.categoryId,
    required this.name,
    required this.unit,
    required this.currency,
    required this.producedQty,
    required this.returnedQty,
    required this.grossAmount,
    required this.returnsAmount,
    required this.batches,
  });

  final String categoryId;
  final String name;
  final String unit;
  final String currency;
  double producedQty;
  double returnedQty;
  double grossAmount;
  double returnsAmount;
  final List<ProductionModel> batches;

  double get netQty => producedQty - returnedQty;
  double get netAmount => grossAmount - returnsAmount;
  bool get hasReturns => returnedQty > 0 || returnsAmount > 0;
}

/// Karuseldagi yagona ko'rinadigan ikonka — har xil mahsulot uchun ham mos.
const IconData _kProductIcon = Icons.inventory_2_rounded;

class _ProductSummaryCard extends StatelessWidget {
  const _ProductSummaryCard({
    required this.group,
    required this.fmt,
    required this.onTap,
  });

  final _ProductGroup group;
  final String Function(dynamic) fmt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isTablet = Responsive.isTablet(context);

    return SizedBox(
      width: isTablet ? 158 : 132,
      child: Material(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.outline),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: cs.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Icon(_kProductIcon, color: cs.primary, size: 14),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          group.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          fmt(group.netQty),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: cs.onSurface,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        group.unit,
                        style: TextStyle(
                          color: cs.primary.withValues(alpha: 0.6),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${fmt(group.netAmount)} ${group.currency}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.success,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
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

class _ProductCarouselEmpty extends StatelessWidget {
  const _ProductCarouselEmpty();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 108,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(
          alpha: isDark ? 0.32 : 0.55,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: cs.outline.withValues(alpha: isDark ? 0.4 : 0.6),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _kProductIcon,
              color: cs.primary.withValues(alpha: 0.7),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.dashboardCarouselEmptyTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s.dashboardCarouselEmptySubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.55),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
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

class _ProductDetailSheet extends StatelessWidget {
  const _ProductDetailSheet({
    required this.group,
    required this.fmt,
    required this.batchCountSuffix,
  });

  final _ProductGroup group;
  final String Function(dynamic) fmt;
  final String batchCountSuffix;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtl) => Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: cs.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(_kProductIcon, color: cs.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${fmt(group.batches.length)} $batchCountSuffix',
                          style: TextStyle(
                            color: cs.onSurface.withValues(alpha: 0.5),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                controller: scrollCtl,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  _DetailStatBlock(
                    rows: [
                      _DetailStatRow(
                        label: s.productDetailProduced,
                        value: '${fmt(group.producedQty)} ${group.unit}',
                        color: cs.onSurface,
                      ),
                      _DetailStatRow(
                        label: s.productDetailReturnedQty,
                        value: group.returnedQty > 0
                            ? '${fmt(group.returnedQty)} ${group.unit}'
                            : '—',
                        color: group.returnedQty > 0
                            ? AppColors.error
                            : cs.onSurface.withValues(alpha: 0.5),
                      ),
                      _DetailStatRow(
                        label: s.productDetailNetQty,
                        value: '${fmt(group.netQty)} ${group.unit}',
                        color: cs.onSurface,
                        bold: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _DetailStatBlock(
                    rows: [
                      _DetailStatRow(
                        label: s.productDetailGross,
                        value: '${fmt(group.grossAmount)} ${group.currency}',
                        color: cs.onSurface,
                      ),
                      _DetailStatRow(
                        label: s.productDetailReturnsAmount,
                        value: group.returnsAmount > 0
                            ? '${fmt(group.returnsAmount)} ${group.currency}'
                            : '—',
                        color: group.returnsAmount > 0
                            ? AppColors.error
                            : cs.onSurface.withValues(alpha: 0.5),
                      ),
                      _DetailStatRow(
                        label: s.productDetailNetAmount,
                        value: '${fmt(group.netAmount)} ${group.currency}',
                        color: AppColors.success,
                        bold: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    s.productDetailBatchesTitle,
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.55),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < group.batches.length; i++) ...[
                    _BatchRow(
                      index: i + 1,
                      batch: group.batches[i],
                      unit: group.unit,
                      currency: group.currency,
                      fmt: fmt,
                      isDark: isDark,
                      cs: cs,
                      returnedSuffix: s.productDetailReturnedSuffix,
                    ),
                    if (i < group.batches.length - 1) const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailStatBlock extends StatelessWidget {
  const _DetailStatBlock({required this.rows});
  final List<_DetailStatRow> rows;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(
          alpha: isDark ? 0.35 : 0.55,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            rows[i],
            if (i < rows.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Container(
                  height: 1,
                  color: cs.onSurface.withValues(alpha: 0.05),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _DetailStatRow extends StatelessWidget {
  const _DetailStatRow({
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.6),
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _BatchRow extends StatelessWidget {
  const _BatchRow({
    required this.index,
    required this.batch,
    required this.unit,
    required this.currency,
    required this.fmt,
    required this.isDark,
    required this.cs,
    required this.returnedSuffix,
  });

  final int index;
  final ProductionModel batch;
  final String unit;
  final String currency;
  final String Function(dynamic) fmt;
  final bool isDark;
  final ColorScheme cs;
  final String returnedSuffix;

  @override
  Widget build(BuildContext context) {
    final time = formatTimeHm(batch.createdAt);
    final hasRet =
        batch.returnsQuantityAllocated > 0 || batch.returnsAmount > 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(
          alpha: isDark ? 0.25 : 0.4,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '$index',
                  style: TextStyle(
                    color: cs.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (time != null)
                TimeBadge(time: time, compact: true)
              else
                Text(
                  '—',
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.45),
                    fontSize: 11,
                  ),
                ),
              const Spacer(),
              Text(
                '${fmt(batch.breadProduced)} $unit',
                style: TextStyle(
                  color: cs.onSurface,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${fmt(batch.grossRevenue)} $currency',
                style: const TextStyle(
                  color: AppColors.success,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (hasRet) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 32),
              child: Row(
                children: [
                  const Icon(
                    Icons.undo_rounded,
                    size: 12,
                    color: AppColors.error,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$returnedSuffix ${fmt(batch.returnsQuantityAllocated)} $unit · ${fmt(batch.returnsAmount)} $currency',
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductionList extends StatelessWidget {
  final List<ProductionModel> productions;
  final String Function(dynamic) fmt;
  final String productUnit;
  final String batchCountSuffix;

  const _ProductionList({
    required this.productions,
    required this.fmt,
    required this.productUnit,
    required this.batchCountSuffix,
  });

  @override
  Widget build(BuildContext context) {
    if (productions.isEmpty) {
      return const _DashboardEmptyState(
        icon: Icons.local_fire_department_outlined,
        textKey: _EmptyStateText.output,
      );
    }

    return Column(
      children: [
        for (final b in ProductionBatch.group(productions))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProductionSummaryCard(
              batch: b,
              fmt: fmt,
              productUnit: productUnit,
              batchCountSuffix: batchCountSuffix,
            ),
          ),
      ],
    );
  }
}

enum _EmptyStateText { output }

class _DashboardEmptyState extends StatelessWidget {
  final IconData icon;
  final _EmptyStateText textKey;

  const _DashboardEmptyState({required this.icon, required this.textKey});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = S.of(context);
    final text = switch (textKey) {
      _EmptyStateText.output => s.dashboardEmptyOutput,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outline),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: cs.primary.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.4),
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends ConsumerWidget {
  final double pad;
  const _ActionBar({required this.pad});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);

    // Seller faqat ruxsati bor amallarni ko'radi (owner barchasini).
    final canProduce = ref.watch(
      hasPermissionProvider(ShopPermissions.manageProduction),
    );
    final canSell = ref.watch(
      hasPermissionProvider(ShopPermissions.manageSales),
    );

    if (!canProduce && !canSell) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        if (canProduce)
          Expanded(
            child: _ActionButton(
              icon: Icons.north_east_rounded,
              label: s.productOut,
              color: AppColors.primary,
              onTap: () => context.push('/production-create'),
            ),
          ),
        if (canProduce && canSell) const SizedBox(width: 12),
        if (canSell)
          Expanded(
            child: _ActionButton(
              icon: Icons.south_west_rounded,
              label: s.productReturned,
              color: AppColors.error,
              onTap: () => context.push('/return-create'),
            ),
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 54,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
