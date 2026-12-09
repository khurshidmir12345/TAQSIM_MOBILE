import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/api/api_exceptions.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/l10n/translations.dart';
import '../../../../core/widgets/app_loading.dart';
import '../../../../core/widgets/error_retry_widget.dart';
import '../../../../core/widgets/image_pick_box.dart';
import '../../../auth/domain/providers/auth_provider.dart';
import '../../domain/models/rating_models.dart';
import '../../domain/providers/rating_provider.dart';
import '../widgets/rating_style.dart';

/// Reytingda biznes haqida nimalar ko'rinishini egasi belgilaydi.
/// Nomi, rasmi va bali doim ko'rinadi; telefon, mahsulotlar va joylashuv —
/// ixtiyoriy. Telefon — egasining tasdiqlangan raqami: email/Google bilan
/// kirgan bo'lsa, avval profilga raqam ulanadi.
class RatingSettingsScreen extends ConsumerStatefulWidget {
  const RatingSettingsScreen({super.key});

  @override
  ConsumerState<RatingSettingsScreen> createState() =>
      _RatingSettingsScreenState();
}

class _RatingSettingsScreenState extends ConsumerState<RatingSettingsScreen> {
  RatingSettings? _loaded;
  Object? _error;
  bool _showPhone = false;
  bool _showProducts = false;
  bool _showLocation = false;

  /// Raqam yo'q holda telefon yoqilmoqchi bo'lindi — ulash taklifi ko'rinadi.
  bool _phoneWanted = false;
  RatingLocation? _location;
  bool _saving = false;
  bool _imageBusy = false;
  bool _locating = false;
  String? _imageUrl;

  String? get _shopId => ref.read(shopProvider).selected?.id;

  bool get _hasPhone => _loaded?.phone?.isNotEmpty ?? false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final shopId = _shopId;
    if (shopId == null) return;
    setState(() => _error = null);
    try {
      final st = await ref.read(ratingRepositoryProvider).settings(shopId);
      if (!mounted) return;
      setState(() {
        final first = _loaded == null;
        _loaded = st;
        if (first) {
          _showPhone = st.showPhone;
          _showProducts = st.showProducts;
          _showLocation = st.showLocation;
          _location = st.location;
          _imageUrl = st.imageUrl;
        }
        // Raqam ulangach — so'ralgan telefon o'zi yoqiladi.
        if (_phoneWanted && _hasPhone) {
          _showPhone = true;
          _phoneWanted = false;
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _snack(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? AppColors.error : AppColors.success,
      ),
    );
  }

  String _errorText(Object e) =>
      e is ApiException ? e.message : S.of(context).snackbarErrorGeneric;

  void _togglePhone(bool v) {
    HapticFeedback.selectionClick();
    if (v && !_hasPhone) {
      setState(() => _phoneWanted = !_phoneWanted);
      return;
    }
    setState(() {
      _showPhone = v;
      _phoneWanted = false;
    });
  }

  Future<void> _linkPhone() async {
    await context.push('/change-phone');
    if (mounted) await _load();
  }

  Future<void> _setImage(String? path) async {
    final shopId = _shopId;
    if (shopId == null) return;
    setState(() => _imageBusy = true);
    try {
      final repo = ref.read(ratingRepositoryProvider);
      String? url;
      if (path != null) {
        url = await repo.uploadShopImage(shopId, path);
      } else {
        await repo.deleteShopImage(shopId);
      }
      if (!mounted) return;
      setState(() => _imageUrl = url);
      ref.read(shopProvider.notifier).setShopImage(shopId, url);
      ref.read(ratingProvider.notifier).refresh();
    } catch (e) {
      if (mounted) _snack(_errorText(e), error: true);
    }
    if (mounted) setState(() => _imageBusy = false);
  }

  Future<void> _detectLocation() async {
    final s = S.of(context);
    setState(() => _locating = true);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) _snack(s.locationPermDenied, error: true);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      final address = await _reverseGeocode(pos.latitude, pos.longitude);
      if (!mounted) return;
      HapticFeedback.lightImpact();
      setState(() {
        _location = RatingLocation(
          latitude: pos.latitude,
          longitude: pos.longitude,
          address: address ?? _location?.address,
        );
      });
    } catch (_) {
      if (mounted) _snack(s.locationError, error: true);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Koordinatadan taxminiy manzil (OSM Nominatim) — topilmasa null.
  Future<String?> _reverseGeocode(double lat, double lng) async {
    try {
      final res = await Dio().get<Map<String, dynamic>>(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {'format': 'json', 'lat': lat, 'lon': lng},
        options: Options(
          headers: {'User-Agent': 'TaqseemApp/1.0'},
          receiveTimeout: const Duration(seconds: 8),
        ),
      );
      final display = res.data?['display_name'] as String?;
      return display == null || display.isEmpty ? null : display;
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() async {
    final shopId = _shopId;
    if (shopId == null) return;
    final s = S.of(context);
    setState(() => _saving = true);
    try {
      final saved = await ref.read(ratingRepositoryProvider).updateSettings(
        shopId,
        {
          'show_phone': _showPhone && _hasPhone,
          'show_products': _showProducts,
          'show_location': _showLocation && _location != null,
          if (_location != null) ...{
            'latitude': _location!.latitude,
            'longitude': _location!.longitude,
            'address': _location!.address,
          },
        },
      );
      if (!mounted) return;
      setState(() {
        _loaded = saved;
        _showPhone = saved.showPhone;
        _showLocation = saved.showLocation;
      });
      HapticFeedback.lightImpact();
      _snack(s.ratingSettingsSaved);
    } catch (e) {
      if (mounted) _snack(_errorText(e), error: true);
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final cs = Theme.of(context).colorScheme;
    final shopName = ref.watch(shopProvider.select((x) => x.selected?.name));
    final me = ref.watch(ratingProvider).asData?.value?.me;

    final Widget body;
    if (_loaded == null && _error != null) {
      body = ErrorRetryWidget(message: _errorText(_error!), onRetry: _load);
    } else if (_loaded == null) {
      body = const AppLoading();
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _Label(s.ratingPreviewTitle),
          // ── Reytingdagi ko'rinish ──
          _Card(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        ImagePickBox(
                          imageUrl: _imageUrl,
                          pickedPath: null,
                          removed: false,
                          icon: Icons.storefront_rounded,
                          size: 68,
                          radius: 34,
                          enabled: !_imageBusy,
                          onPicked: _setImage,
                          onRemove: () => _setImage(null),
                        ),
                        if (_imageBusy)
                          const SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shopName ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _Pill(
                                icon: Icons.star_rounded,
                                text: '${me?.points ?? 0} ${s.ratingPoints}',
                                color: cs.primary,
                              ),
                              if (me?.rank != null)
                                _Pill(
                                  icon: Icons.emoji_events_rounded,
                                  text: s.ratingPlace(me!.rank!),
                                  color:
                                      RatingColors.medalDeep(me.rank!) ??
                                      RatingColors.goldDeep,
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  s.ratingSettingsAuto,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: cs.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _Label(s.ratingExtraInfo),
          _Card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                // ── Telefon ──
                _ToggleTile(
                  icon: Icons.phone_rounded,
                  color: const Color(0xFF16A34A),
                  title: s.ratingShowPhone,
                  subtitle: _hasPhone
                      ? _loaded!.phone!
                      : s.ratingPhoneMissingTitle,
                  subtitleColor: _hasPhone ? null : AppColors.warning,
                  value: _showPhone && _hasPhone,
                  onChanged: _togglePhone,
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: _phoneWanted && !_hasPhone
                      ? _PhoneMissing(onLink: _linkPhone)
                      : const SizedBox(width: double.infinity),
                ),
                const _Divider(),
                // ── Mahsulotlar ──
                _ToggleTile(
                  icon: Icons.bakery_dining_rounded,
                  color: const Color(0xFFF2711C),
                  title: s.ratingShowProducts,
                  subtitle: s.ratingShowProductsHint,
                  value: _showProducts,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setState(() => _showProducts = v);
                  },
                ),
                const _Divider(),
                // ── Joylashuv ──
                _ToggleTile(
                  icon: Icons.location_on_rounded,
                  color: const Color(0xFF6366F1),
                  title: s.ratingShowLocation,
                  subtitle: _location == null
                      ? s.ratingLocationNone
                      : (_location!.address?.isNotEmpty ?? false)
                      ? _location!.address!
                      : '${_location!.latitude.toStringAsFixed(5)}, '
                            '${_location!.longitude.toStringAsFixed(5)}',
                  value: _showLocation,
                  onChanged: (v) {
                    HapticFeedback.selectionClick();
                    setState(() => _showLocation = v);
                    if (v && _location == null) _detectLocation();
                  },
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  child: !_showLocation
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(64, 0, 16, 14),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _locating
                                ? const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                      ),
                                    ),
                                  )
                                : OutlinedButton.icon(
                                    onPressed: _detectLocation,
                                    icon: const Icon(
                                      Icons.my_location_rounded,
                                      size: 17,
                                    ),
                                    label: Text(
                                      _location == null
                                          ? s.ratingLocationDetect
                                          : s.ratingLocationUpdate,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      shape: const StadiumBorder(),
                                    ),
                                  ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          s.ratingSettings,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: body,
      bottomNavigationBar: _loaded == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                onPressed: _saving || _locating ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: _saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        s.actionSave,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w800,
          color: cs.onSurface.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, required this.padding});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
      ),
      child: child,
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    indent: 64,
    color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.12),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.subtitleColor,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Color? subtitleColor;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 1),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: subtitleColor == null
                          ? FontWeight.w400
                          : FontWeight.w600,
                      color:
                          subtitleColor ?? cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Switch.adaptive(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// Email/Google bilan kirgan egaga: raqam ulash taklifi.
class _PhoneMissing extends StatelessWidget {
  const _PhoneMissing({required this.onLink});

  final VoidCallback onLink;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: AppColors.warning,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.ratingPhoneMissingBody,
                  style: const TextStyle(fontSize: 12.5, height: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: onLink,
              icon: const Icon(Icons.add_call, size: 17),
              label: Text(s.ratingPhoneLink),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.warning,
                shape: const StadiumBorder(),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
