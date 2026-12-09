import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/widgets/feature_guard.dart';
import '../../domain/models/business_type_model.dart';
import '../../domain/providers/auth_provider.dart';
import 'location_picker_screen.dart';

enum _Step { category, details }

// ─── Screen ────────────────────────────────────────────────────────────────────

class ShopCreateScreen extends ConsumerStatefulWidget {
  const ShopCreateScreen({super.key});

  @override
  ConsumerState<ShopCreateScreen> createState() => _ShopCreateScreenState();
}

class _ShopCreateScreenState extends ConsumerState<ShopCreateScreen> {
  _Step _step = _Step.category;

  // Step 1
  BusinessTypeModel? _selectedType;
  final _customCtl = TextEditingController();

  // Step 2
  final _nameCtl = TextEditingController();
  final _addressCtl = TextEditingController();
  LatLng? _selectedLatLng;
  bool _fetchingGps = false;

  // Submit
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _customCtl.addListener(_onCustomChanged);
    _nameCtl.addListener(_onCustomChanged);
  }

  void _onCustomChanged() => setState(() {});

  @override
  void dispose() {
    _customCtl
      ..removeListener(_onCustomChanged)
      ..dispose();
    _nameCtl
      ..removeListener(_onCustomChanged)
      ..dispose();
    _addressCtl.dispose();
    super.dispose();
  }

  void _next() {
    setState(() => _step = _Step.details);
  }

  void _back() {
    if (_step == _Step.details) {
      setState(() => _step = _Step.category);
    } else if (context.canPop()) {
      context.pop();
    } else {
      // Yangi foydalanuvchi bu yerga to'g'ridan-to'g'ri keladi (orqada
      // sahifa yo'q) — bizneslar sahifasiga, u yerda chiqish ham bor.
      context.go('/shop-select');
    }
  }

  // ── GPS ─────────────────────────────────────────────────────────────────────

  Future<void> _fetchGps() async {
    setState(() => _fetchingGps = true);
    final pos = await currentPosition(context);
    if (!mounted) return;
    setState(() => _fetchingGps = false);
    if (pos != null) _setLocation(pos);
  }

  Future<void> _pickOnMap() async {
    final picked = await LocationPickerScreen.open(
      context,
      initial: _selectedLatLng,
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedLatLng = picked.point);
    if (picked.address != null) {
      _applyAddress(picked.address);
    } else {
      _resolveAddress(picked.point);
    }
  }

  void _setLocation(LatLng latlng) {
    setState(() => _selectedLatLng = latlng);
    _resolveAddress(latlng);
  }

  void _clearLocation() => setState(() => _selectedLatLng = null);

  /// Oxirgi marta avtomatik qo'yilgan manzil — aniqlanmay qolsa, faqat
  /// shuni tozalaymiz (odam o'zi yozgan matnga tegilmaydi).
  String? _autoAddress;

  int _geoRequest = 0;

  Future<void> _resolveAddress(LatLng point) async {
    final id = ++_geoRequest;
    final address = await reverseGeocode(
      point,
      Localizations.localeOf(context).languageCode,
    );
    if (!mounted || id != _geoRequest) return;
    _applyAddress(address);
  }

  /// Joy aniq tanlandi (xarita yoki GPS) — manzil maydoniga yoziladi.
  void _applyAddress(String? address) {
    if (address != null) {
      _addressCtl.text = address;
      _autoAddress = address;
      return;
    }
    // Aniqlanmadi: eski avtomatik manzil boshqa joyniki — tozalanadi.
    if (_autoAddress != null && _addressCtl.text.trim() == _autoAddress) {
      _addressCtl.clear();
      _autoAddress = null;
    }
  }

  bool get _nameValid => _nameCtl.text.trim().length >= 2;

  // ── Submit ───────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_selectedType == null || !_nameValid) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await ref
          .read(shopProvider.notifier)
          .createShop(
            businessTypeId: _selectedType!.id,
            name: _nameCtl.text.trim(),
            customBusinessTypeName: _selectedType!.key == 'other'
                ? _customCtl.text.trim()
                : null,
            address: _addressCtl.text.trim().isEmpty
                ? null
                : _addressCtl.text.trim(),
            latitude: _selectedLatLng?.latitude,
            longitude: _selectedLatLng?.longitude,
          );
      if (mounted) {
        context.go('/shell');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final stepIdx = _Step.values.indexOf(_step);
    final total = _Step.values.length;

    // Ikkinchi biznes hisobda yoqilmagan bo'lsa — neytral xabar.
    // Birinchisi doim mumkin.
    if (!ref.watch(canCreateShopProvider)) {
      return Scaffold(
        appBar: AppBar(),
        body: FeatureGuard.lockedBody(S.of(context)),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _Header(stepIdx: stepIdx, totalSteps: total, onBack: _back),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position:
                        Tween<Offset>(
                          begin: const Offset(0.03, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(parent: anim, curve: Curves.easeOut),
                        ),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: switch (_step) {
                    _Step.category => _CategoryStep(
                      selected: _selectedType,
                      customCtl: _customCtl,
                      onSelect: (t) => setState(() => _selectedType = t),
                      onNext: () {
                        if (_selectedType == null) return;
                        if (_selectedType!.key == 'other' &&
                            _customCtl.text.trim().isEmpty) {
                          return;
                        }
                        _next();
                      },
                    ),
                    _Step.details => _DetailsStep(
                      type: _selectedType,
                      nameCtl: _nameCtl,
                      addressCtl: _addressCtl,
                      nameValid: _nameValid,
                      location: _selectedLatLng,
                      fetchingGps: _fetchingGps,
                      isLoading: _isLoading,
                      error: _error,
                      onMyLocation: _fetchGps,
                      onPickOnMap: _pickOnMap,
                      onClearLocation: _clearLocation,
                      onSubmit: _submit,
                    ),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.stepIdx,
    required this.totalSteps,
    required this.onBack,
  });

  final int stepIdx;
  final int totalSteps;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final progress = (stepIdx + 1) / totalSteps;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 20, 12),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            color: cs.onSurface,
          ),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOut,
              builder: (context, val, child) => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 5,
                  backgroundColor: cs.surfaceContainerHighest,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${stepIdx + 1}/$totalSteps',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Step 1: Kategoriyalar ────────────────────────────────────────────────────

class _CategoryStep extends ConsumerWidget {
  const _CategoryStep({
    required this.selected,
    required this.customCtl,
    required this.onSelect,
    required this.onNext,
  });

  final BusinessTypeModel? selected;
  final TextEditingController customCtl;
  final ValueChanged<BusinessTypeModel> onSelect;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = S.of(context);
    final locale = Localizations.localeOf(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return ref
        .watch(businessTypesProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded, size: 40, color: cs.outline),
                const SizedBox(height: 12),
                FilledButton.tonal(
                  onPressed: () => ref.invalidate(businessTypesProvider),
                  child: Text(s.tryAgain),
                ),
              ],
            ),
          ),
          data: (types) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Sarlavha
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.selectBusinessType,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.selectBusinessTypeDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Ro'yxat
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  itemCount: types.length,
                  separatorBuilder: (context, i) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final t = types[i];
                    final isSel = selected?.id == t.id;
                    final color = t.color;
                    final label = t.displayNameForLocale(locale);

                    return GestureDetector(
                      onTap: () => onSelect(t),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: isSel
                              ? color.withValues(alpha: 0.08)
                              : cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSel
                                ? color
                                : cs.outline.withValues(alpha: 0.15),
                            width: isSel ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(t.icon, style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                label,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isSel ? color : cs.onSurface,
                                ),
                              ),
                            ),
                            if (isSel)
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ── "Boshqa" input
              if (selected?.key == 'other')
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextFormField(
                    controller: customCtl,
                    decoration: InputDecoration(
                      hintText: s.customBusinessTypeHint,
                      prefixIcon: const Icon(Icons.edit_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      filled: true,
                      fillColor: cs.surfaceContainerLowest,
                    ),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),

              _BottomBar(
                label: s.continueWizard,
                enabled:
                    selected != null &&
                    (selected!.key != 'other' ||
                        customCtl.text.trim().isNotEmpty),
                onTap: onNext,
              ),
            ],
          ),
        );
  }
}

// ─── Step 2: Nom + Joylashuv ──────────────────────────────────────────────────

class _DetailsStep extends StatelessWidget {
  const _DetailsStep({
    required this.type,
    required this.nameCtl,
    required this.addressCtl,
    required this.nameValid,
    required this.location,
    required this.fetchingGps,
    required this.isLoading,
    required this.error,
    required this.onMyLocation,
    required this.onPickOnMap,
    required this.onClearLocation,
    required this.onSubmit,
  });

  final BusinessTypeModel? type;
  final TextEditingController nameCtl;
  final TextEditingController addressCtl;
  final bool nameValid;
  final LatLng? location;
  final bool fetchingGps;
  final bool isLoading;
  final String? error;
  final VoidCallback onMyLocation;
  final VoidCallback onPickOnMap;
  final VoidCallback onClearLocation;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final accent = type?.color ?? AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              // ── Tanlangan biznes turi
              if (type != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      '${type!.icon}  ${type!.displayNameForLocale(locale)}',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                s.shopNameQuestion,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),

              // ── Biznes nomi — asosiy, ko'zga tashlanadigan maydon
              _NameCard(controller: nameCtl, accent: accent, valid: nameValid),

              const SizedBox(height: 28),

              // ── Joylashuv
              Row(
                children: [
                  Text(
                    s.businessLocationTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.06,
                      ),
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      s.shopOptional,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (location == null)
                Row(
                  children: [
                    Expanded(
                      child: _LocationAction(
                        icon: Icons.my_location_rounded,
                        label: s.shopMyLocation,
                        busy: fetchingGps,
                        onTap: onMyLocation,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _LocationAction(
                        icon: Icons.map_outlined,
                        label: s.shopPickOnMap,
                        onTap: onPickOnMap,
                      ),
                    ),
                  ],
                )
              else
                _LocationPreview(
                  point: location!,
                  onEdit: onPickOnMap,
                  onClear: onClearLocation,
                ),
              const SizedBox(height: 12),

              // ── Manzil — qo'lda ham yozsa bo'ladi
              TextField(
                controller: addressCtl,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: s.addressHint,
                  prefixIcon: const Icon(Icons.edit_location_alt_outlined),
                ),
              ),

              if (error != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.error,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        error!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        _BottomBar(
          label: s.createBusinessSubmit,
          enabled: nameValid && !isLoading,
          isLoading: isLoading,
          isPrimary: true,
          onTap: onSubmit,
        ),
      ],
    );
  }
}

/// Biznes nomi: katta harfli maydon, chapda nomning bosh harfi (avatar).
class _NameCard extends StatelessWidget {
  const _NameCard({
    required this.controller,
    required this.accent,
    required this.valid,
  });

  final TextEditingController controller;
  final Color accent;
  final bool valid;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final text = controller.text.trim();
    final initial = text.isEmpty ? null : text.characters.first.toUpperCase();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accent.withValues(alpha: valid ? 0.9 : 0.35),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: initial == null ? accent.withValues(alpha: 0.15) : accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: initial == null
                ? Icon(Icons.storefront_rounded, color: accent, size: 26)
                : Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              cursorColor: accent,
              decoration: InputDecoration(
                hintText: s.businessNameHint,
                hintStyle: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.textHint,
                  fontWeight: FontWeight.w500,
                ),
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: valid ? 1 : 0,
            child: Icon(Icons.check_circle_rounded, color: accent),
          ),
        ],
      ),
    );
  }
}

class _LocationAction extends StatelessWidget {
  const _LocationAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: busy ? null : onTap,
        child: Container(
          height: 76,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    )
                  : Icon(icon, color: AppColors.primary),
              const SizedBox(height: 6),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tanlangan joy — kichik xarita; bosilsa to'liq ekranda o'zgartiriladi.
class _LocationPreview extends StatelessWidget {
  const _LocationPreview({
    required this.point,
    required this.onEdit,
    required this.onClear,
  });

  final LatLng point;
  final VoidCallback onEdit;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 150,
        child: Stack(
          children: [
            FlutterMap(
              key: ValueKey(point),
              options: MapOptions(
                initialCenter: point,
                initialZoom: 15,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
                onTap: (_, _) => onEdit(),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'uz.taqseem.app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: point,
                      width: 40,
                      height: 40,
                      alignment: Alignment.topCenter,
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Row(
                children: [
                  _Pill(
                    icon: Icons.edit_rounded,
                    label: s.shopLocationChange,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: 6),
                  _Pill(icon: Icons.close_rounded, onTap: onClear),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.onTap, this.label});

  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(50),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(50),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: label == null ? 8 : 12,
            vertical: 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.primary),
              if (label != null) ...[
                const SizedBox(width: 6),
                Text(
                  label!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Bottom bar ───────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.label,
    required this.enabled,
    required this.onTap,
    this.isLoading = false,
    this.isPrimary = false,
  });

  final String label;
  final bool enabled;
  final bool isLoading;
  final bool isPrimary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.paddingOf(context).bottom + 10,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: enabled ? 1.0 : 0.45,
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: (enabled && !isLoading) ? onTap : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              disabledBackgroundColor: AppColors.primary,
              disabledForegroundColor: Colors.white,
              elevation: enabled ? 2 : 0,
              shadowColor: AppColors.primary.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      if (!isPrimary) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
