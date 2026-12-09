import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_colors.dart';
import '../l10n/translations.dart';

/// Galereyadan rasm tanlash — profil rasmidagidek. `image_picker` Android'da
/// tizimning Photo Picker'ini ochadi, shuning uchun media ruxsati so'ralmaydi
/// (Play Market media ruxsatini taqiqlaydi).
Future<String?> pickGalleryImage(BuildContext context) async {
  try {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 82,
    );
    return image?.path;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.of(context).photoUploadFailed),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.error,
        ),
      );
    }
    return null;
  }
}

/// Kichik rasm: tarmoqdagi rasm yoki belgi (rasm bo'lmasa).
class NetThumb extends StatelessWidget {
  const NetThumb({
    super.key,
    required this.imageUrl,
    required this.icon,
    this.size = 44,
    this.radius = 12,
    this.color,
  });

  final String? imageUrl;
  final IconData icon;
  final double size;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = color ?? cs.primary;
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, color: c, size: size * 0.5),
    );
    final url = imageUrl;
    if (url == null || url.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}

/// Formadagi rasm maydoni. Bosilganda galereya ochiladi; rasm bo'lsa —
/// "Almashtirish / O'chirish" tanlovi.
///
/// Holat chaqiruvchida: [pickedPath] — yangi tanlangan fayl, [removed] —
/// mavjud rasm o'chirilsin.
class ImagePickBox extends StatelessWidget {
  const ImagePickBox({
    super.key,
    required this.imageUrl,
    required this.pickedPath,
    required this.removed,
    required this.onPicked,
    required this.onRemove,
    required this.icon,
    this.size = 64,
    this.radius = 16,
    this.enabled = true,
  });

  final String? imageUrl;
  final String? pickedPath;
  final bool removed;
  final ValueChanged<String> onPicked;
  final VoidCallback onRemove;
  final IconData icon;
  final double size;
  final double radius;
  final bool enabled;

  bool get _hasImage =>
      pickedPath != null ||
      (!removed && imageUrl != null && imageUrl!.isNotEmpty);

  Future<void> _tap(BuildContext context) async {
    HapticFeedback.selectionClick();
    if (!_hasImage) {
      final path = await pickGalleryImage(context);
      if (path != null) onPicked(path);
      return;
    }
    final s = S.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(s.imageChange),
              onTap: () => Navigator.pop(ctx, 'pick'),
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
              ),
              title: Text(
                s.imageRemove,
                style: const TextStyle(color: AppColors.error),
              ),
              onTap: () => Navigator.pop(ctx, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'remove') onRemove();
    if (action == 'pick') {
      final path = await pickGalleryImage(context);
      if (path != null) onPicked(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final Widget image;
    if (pickedPath != null) {
      image = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.file(
          File(pickedPath!),
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else if (_hasImage) {
      image = NetThumb(
        imageUrl: imageUrl,
        icon: icon,
        size: size,
        radius: radius,
      );
    } else {
      image = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: cs.outline.withValues(alpha: 0.25)),
        ),
        child: Icon(
          Icons.add_photo_alternate_outlined,
          color: cs.onSurface.withValues(alpha: 0.5),
          size: size * 0.4,
        ),
      );
    }

    return Semantics(
      button: true,
      label: S.of(context).imagePick,
      child: GestureDetector(
        onTap: enabled ? () => _tap(context) : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            image,
            if (_hasImage)
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: cs.surface, width: 2),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 11,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
