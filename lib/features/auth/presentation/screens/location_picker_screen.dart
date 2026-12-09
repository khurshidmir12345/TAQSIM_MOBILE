import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/l10n/translations.dart';

/// Xaritadan tanlangan joy va uning manzili (aniqlanmasa `null`).
class PickedLocation {
  const PickedLocation(this.point, this.address);

  final LatLng point;
  final String? address;
}

/// To'liq ekranli xarita: belgi markazda turadi, xarita suriladi.
/// Belgi ostidagi manzil darhol ko'rinadi; "Shu joyni tanlash" nuqtani
/// manzili bilan birga qaytaradi.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  final LatLng? initial;

  static const tashkent = LatLng(41.2995, 69.2401);

  static Future<PickedLocation?> open(BuildContext context, {LatLng? initial}) {
    return Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LocationPickerScreen(initial: initial),
      ),
    );
  }

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _map = MapController();
  bool _locating = false;
  bool _moving = false;

  /// Foydalanuvchi xaritani o'zi surdimi — shundan keyin GPS natijasi
  /// xaritani orqaga qaytarmasligi kerak (ilgari aynan shu bo'lardi).
  bool _userMoved = false;

  String? _address;
  bool _resolving = false;
  int _request = 0;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initial == null) {
        _goToMyLocation(auto: true);
      } else {
        _resolveAddress();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _map.dispose();
    super.dispose();
  }

  Future<void> _goToMyLocation({bool auto = false}) async {
    if (!auto) _userMoved = false;
    setState(() => _locating = true);
    final pos = await currentPosition(context, silent: auto);
    if (!mounted) return;
    setState(() => _locating = false);
    // Avtomatik aniqlash kechikib kelsa va odam allaqachon xaritani surgan
    // bo'lsa — uning tanlovini buzmaymiz.
    if (pos != null && !(auto && _userMoved)) {
      _map.move(pos, 16);
      _resolveAddress();
    } else if (pos == null && auto) {
      _resolveAddress();
    }
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    if (hasGesture) _userMoved = true;
    if (hasGesture != _moving) setState(() => _moving = hasGesture);
  }

  void _onMapEvent(MapEvent event) {
    if (event is MapEventMoveEnd ||
        event is MapEventFlingAnimationEnd ||
        event is MapEventDoubleTapZoomEnd ||
        event is MapEventScrollWheelZoom) {
      if (_moving) setState(() => _moving = false);
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 400), _resolveAddress);
    }
  }

  Future<void> _resolveAddress() async {
    final point = _map.camera.center;
    final id = ++_request;
    setState(() => _resolving = true);
    final address = await reverseGeocode(
      point,
      Localizations.localeOf(context).languageCode,
    );
    // Eski so'rov kechikib kelsa — yangisini bosib ketmasin.
    if (!mounted || id != _request) return;
    setState(() {
      _address = address;
      _resolving = false;
    });
  }

  void _confirm() {
    HapticFeedback.selectionClick();
    Navigator.of(
      context,
    ).pop(PickedLocation(_map.camera.center, _resolving ? null : _address));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final secondary = theme.brightness == Brightness.dark
        ? AppColors.darkTextSecondary
        : AppColors.textSecondary;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: widget.initial ?? LocationPickerScreen.tashkent,
              initialZoom: widget.initial == null ? 12 : 16,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onPositionChanged: _onPositionChanged,
              onMapEvent: _onMapEvent,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'uz.taqseem.app',
              ),
            ],
          ),

          // Markazdagi belgi — xarita surilganda biroz ko'tariladi.
          IgnorePointer(
            child: Center(
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 150),
                offset: Offset(0, _moving ? -0.62 : -0.5),
                child: const Icon(
                  Icons.location_on_rounded,
                  size: 52,
                  color: AppColors.primary,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _RoundButton(
                icon: Icons.close_rounded,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ),

          // Pastki panel: manzil + tugmalar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                18,
                16,
                MediaQuery.paddingOf(context).bottom + 16,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 16),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.place_rounded,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 150),
                          child: _moving || _resolving
                              ? Padding(
                                  key: const ValueKey('loading'),
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    s.shopAddressLoading,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: secondary,
                                    ),
                                  ),
                                )
                              : Padding(
                                  key: ValueKey(_address),
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    _address ?? s.shopMoveMapHint,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: _address == null
                                        ? theme.textTheme.bodyMedium?.copyWith(
                                            color: secondary,
                                          )
                                        : theme.textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      SizedBox(
                        height: 52,
                        width: 56,
                        child: OutlinedButton(
                          onPressed: _locating ? null : _goToMyLocation,
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.borderRadiusLg,
                              ),
                            ),
                          ),
                          child: _locating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.my_location_rounded),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _moving ? null : _confirm,
                            icon: const Icon(Icons.check_rounded),
                            label: Text(
                              s.shopConfirmLocation,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.borderRadiusLg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Telefonning hozirgi joylashuvi; ruxsat yo'q yoki xatoda `null`
/// (agar [silent] bo'lmasa, sabab pastda qisqa xabar bilan ko'rsatiladi).
Future<LatLng?> currentPosition(
  BuildContext context, {
  bool silent = false,
}) async {
  final s = S.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  void say(String text) {
    if (silent) return;
    messenger?.showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  try {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      say(s.locationPermDenied);
      return null;
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );
    return LatLng(pos.latitude, pos.longitude);
  } catch (_) {
    say(s.locationError);
    return null;
  }
}

final _geocoder = Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 6),
    receiveTimeout: const Duration(seconds: 8),
    headers: {'User-Agent': 'TaqseemApp/1.0 (uz.taqseem.app)'},
  ),
);

/// Nuqtaning qisqa, o'qiladigan manzili: "ko'cha uy, mahalla, shahar".
/// OpenStreetMap (Nominatim) javob bermasa — `null`.
Future<String?> reverseGeocode(LatLng point, String lang) async {
  try {
    final response = await _geocoder.get(
      'https://nominatim.openstreetmap.org/reverse',
      queryParameters: {
        'format': 'jsonv2',
        'lat': point.latitude.toStringAsFixed(6),
        'lon': point.longitude.toStringAsFixed(6),
        'zoom': 18,
        'addressdetails': 1,
        'accept-language': lang,
      },
    );
    return formatNominatimAddress(response.data);
  } catch (_) {
    return null;
  }
}

/// Nominatim javobidan qisqa manzil: "ko'cha uy, mahalla, shahar".
/// Tarkibi bo'lmasa — to'liq `display_name`, u ham bo'lmasa `null`.
String? formatNominatimAddress(Object? data) {
  if (data is! Map) return null;

  final a = data['address'];
  if (a is Map) {
    String? pick(List<String> keys) {
      for (final k in keys) {
        final v = a[k];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
      return null;
    }

    final road = pick(['road', 'pedestrian', 'street']);
    final house = pick(['house_number']);
    final parts = <String>[
      if (road != null) house != null ? '$road $house' : road,
      ?pick([
        'neighbourhood',
        'quarter',
        'suburb',
        'residential',
        'city_district',
        'district',
      ]),
      ?pick(['city', 'town', 'village', 'county', 'state']),
    ];
    if (parts.isNotEmpty) return parts.toSet().join(', ');
  }

  final display = data['display_name'];
  return display is String && display.isNotEmpty ? display : null;
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(10), child: Icon(icon)),
      ),
    );
  }
}
