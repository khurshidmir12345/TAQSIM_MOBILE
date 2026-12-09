import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/domain/models/measurement_unit_model.dart';

/// Partiya birliklari karuseli. Oxirida "+ O'zim" kartasi — foydalanuvchi
/// o'z birligini (nom + stiker) qo'shadi. Maxsus birlikni uzoq bosib
/// o'chirish mumkin.
class BatchUnitCarousel extends StatelessWidget {
  const BatchUnitCarousel({
    super.key,
    required this.async,
    required this.selectedId,
    required this.hiddenCode,
    required this.onSelect,
    required this.onAddCustom,
    required this.onDeleteCustom,
    required this.localizedName,
    required this.addLabel,
    required this.emptyText,
    required this.errorText,
  });

  final AsyncValue<List<MeasurementUnitModel>> async;
  final String? selectedId;

  /// Karuselda ko'rsatilmaydigan kod («Dona» — bir dona rejimi uchun).
  final String hiddenCode;
  final ValueChanged<String> onSelect;
  final VoidCallback onAddCustom;
  final ValueChanged<MeasurementUnitModel> onDeleteCustom;
  final String Function(MeasurementUnitModel unit) localizedName;
  final String addLabel;
  final String emptyText;
  final String errorText;

  static const double _cardWidth = 92;
  static const double _cardHeight = 94;

  @override
  Widget build(BuildContext context) {
    return async.when(
      loading: () => const SizedBox(
        height: _cardHeight,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(errorText, style: const TextStyle(color: AppColors.error)),
      ),
      data: (all) {
        final units = all.where((u) => u.code != hiddenCode).toList();
        if (units.isEmpty) {
          final cs = Theme.of(context).colorScheme;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              emptyText,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurface.withValues(alpha: 0.5)),
            ),
          );
        }
        return SizedBox(
          height: _cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: units.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              if (i == units.length) {
                return _AddUnitCard(
                  label: addLabel,
                  onTap: onAddCustom,
                  width: _cardWidth,
                );
              }
              final u = units[i];
              return _BatchUnitCard(
                icon: u.icon,
                label: localizedName(u),
                isActive: u.id == selectedId,
                isCustom: u.isCustom,
                onTap: () => onSelect(u.id),
                onLongPress: u.isCustom ? () => onDeleteCustom(u) : null,
                width: _cardWidth,
              );
            },
          ),
        );
      },
    );
  }
}

class _BatchUnitCard extends StatelessWidget {
  const _BatchUnitCard({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isCustom,
    required this.onTap,
    required this.onLongPress,
    required this.width,
  });

  final String icon;
  final String label;
  final bool isActive;
  final bool isCustom;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final double width;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.1)
                : cs.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive
                  ? AppColors.primary
                  : cs.outline.withValues(alpha: 0.1),
              width: isActive ? 1.8 : 1,
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      icon,
                      style: const TextStyle(fontSize: 22, height: 1.2),
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isActive ? AppColors.primary : cs.onSurface,
                          fontSize: 11.5,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isCustom)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(
                    Icons.person_rounded,
                    size: 12,
                    color: (isActive ? AppColors.primary : cs.onSurface)
                        .withValues(alpha: 0.45),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Karusel oxiridagi "+ O'zim" — chiziqli chegara, yaratish action'i.
class _AddUnitCard extends StatelessWidget {
  const _AddUnitCard({
    required this.label,
    required this.onTap,
    required this.width,
  });

  final String label;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.4),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
